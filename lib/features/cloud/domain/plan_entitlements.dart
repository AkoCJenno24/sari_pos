enum PlanTier { free, premium }

const Duration kTrialDuration = Duration(days: 60);
const Duration kOfflineGraceDuration = Duration(days: 7);
const Duration kBackupTransitionDuration = Duration(days: 30);
const int kMaxDailyRecoveryPoints = 30;

/// Indicative monthly Premium subscription price in integer centavos (₱99.00).
const int kPremiumMonthlyPriceCentavos = 9900;

enum PlanStatus {
  setupIncomplete,
  trialActive,
  trialGrace,
  trialExpired,
  paidActive,
  paidGrace,
  paidExpired,
}

/// Persisted plan timestamps (all UTC epoch milliseconds).
class PlanRecord {
  const PlanRecord({
    this.setupCompletedAt,
    this.trialStartsAt,
    this.trialEndsAt,
    this.paidExpiresAt,
    this.offlineClockWatermark,
    this.confirmedOnlineExpiredAt,
  });

  final int? setupCompletedAt;
  final int? trialStartsAt;
  final int? trialEndsAt;
  final int? paidExpiresAt;
  final int? offlineClockWatermark;
  final int? confirmedOnlineExpiredAt;

  bool get isSetupComplete => setupCompletedAt != null;
  bool get hasTrialStarted => trialStartsAt != null && trialEndsAt != null;

  /// Starts the 60-day trial once setup is completed. Never resets an existing
  /// [trialStartsAt] or [trialEndsAt].
  PlanRecord completeSetup(DateTime now) {
    final nowMs = now.toUtc().millisecondsSinceEpoch;
    if (trialStartsAt != null && trialEndsAt != null) {
      return copyWith(setupCompletedAt: setupCompletedAt ?? nowMs);
    }
    final endMs = now.toUtc().add(kTrialDuration).millisecondsSinceEpoch;
    return PlanRecord(
      setupCompletedAt: setupCompletedAt ?? nowMs,
      trialStartsAt: nowMs,
      trialEndsAt: endMs,
      paidExpiresAt: paidExpiresAt,
      offlineClockWatermark: _maxNullable(offlineClockWatermark, nowMs),
      confirmedOnlineExpiredAt: confirmedOnlineExpiredAt,
    );
  }

  /// Records a renewed paid subscription expiry.
  PlanRecord withPaidExpiry(DateTime expiresAt, {DateTime? verifiedAt}) {
    final expMs = expiresAt.toUtc().millisecondsSinceEpoch;
    final verMs = verifiedAt?.toUtc().millisecondsSinceEpoch;
    return PlanRecord(
      setupCompletedAt: setupCompletedAt,
      trialStartsAt: trialStartsAt,
      trialEndsAt: trialEndsAt,
      paidExpiresAt: expMs,
      offlineClockWatermark: _maxNullable(offlineClockWatermark, verMs),
      confirmedOnlineExpiredAt: null,
    );
  }

  PlanRecord copyWith({
    int? setupCompletedAt,
    int? trialStartsAt,
    int? trialEndsAt,
    int? paidExpiresAt,
    int? offlineClockWatermark,
    int? confirmedOnlineExpiredAt,
    bool clearConfirmedExpired = false,
  }) => PlanRecord(
    setupCompletedAt: setupCompletedAt ?? this.setupCompletedAt,
    trialStartsAt: trialStartsAt ?? this.trialStartsAt,
    trialEndsAt: trialEndsAt ?? this.trialEndsAt,
    paidExpiresAt: paidExpiresAt ?? this.paidExpiresAt,
    offlineClockWatermark: offlineClockWatermark ?? this.offlineClockWatermark,
    confirmedOnlineExpiredAt: clearConfirmedExpired
        ? null
        : (confirmedOnlineExpiredAt ?? this.confirmedOnlineExpiredAt),
  );
}

class PlanEntitlement {
  const PlanEntitlement({
    required this.record,
    required this.effectiveTier,
    required this.status,
    required this.inOfflineGrace,
    required this.canAutoBackup,
    required this.canRestoreOlderBackups,
    this.activeExpiresAt,
    this.graceEndsAt,
    this.backupTransitionEndsAt,
  });

  final PlanRecord record;
  final PlanTier effectiveTier;
  final PlanStatus status;
  final bool inOfflineGrace;
  final bool canAutoBackup;
  final bool canRestoreOlderBackups;
  final int? activeExpiresAt;
  final int? graceEndsAt;
  final int? backupTransitionEndsAt;

  bool get isPremium => effectiveTier == PlanTier.premium;

  int _effectiveNowMs(DateTime now) => _maxNullable(
    record.offlineClockWatermark,
    now.toUtc().millisecondsSinceEpoch,
  )!;

  /// Whole days remaining (rounded up) until [activeExpiresAt], respecting
  /// the monotonic offline clock watermark. Returns 0 when expired or unset.
  int remainingDays(DateTime now) =>
      _ceilDaysRemaining(activeExpiresAt, _effectiveNowMs(now));

  /// Whole days remaining (rounded up) in the 7-day offline grace period.
  int graceRemainingDays(DateTime now) => inOfflineGrace
      ? _ceilDaysRemaining(graceEndsAt, _effectiveNowMs(now))
      : 0;

  /// Whole days remaining (rounded up) in the 30-day post-paid-expiry
  /// backup recovery transition window.
  int backupTransitionRemainingDays(DateTime now) =>
      _ceilDaysRemaining(backupTransitionEndsAt, _effectiveNowMs(now));
}

/// Pure POS-028 plan, trial, 7-day offline grace, and 30-day backup-transition
/// evaluator.
PlanEntitlement evaluatePlanEntitlement({
  required PlanRecord record,
  required DateTime now,
  required bool isOnline,
}) {
  final rawNowMs = now.toUtc().millisecondsSinceEpoch;
  // Monotonic watermark guarantees offline restarts cannot extend grace.
  final effectiveNowMs = _maxNullable(record.offlineClockWatermark, rawNowMs)!;

  if (!record.isSetupComplete || !record.hasTrialStarted) {
    return PlanEntitlement(
      record: record,
      effectiveTier: PlanTier.free,
      status: PlanStatus.setupIncomplete,
      inOfflineGrace: false,
      canAutoBackup: false,
      canRestoreOlderBackups: false,
    );
  }

  final trialEnd = record.trialEndsAt!;
  final paidEnd = record.paidExpiresAt;
  final isPaidGoverning = paidEnd != null && paidEnd >= trialEnd;
  final activeExpiry = isPaidGoverning ? paidEnd : trialEnd;
  final graceEndsAt = activeExpiry + kOfflineGraceDuration.inMilliseconds;

  // 30-day recovery version transition after paid expiry (independent of
  // offline grace).
  final int? backupTransitionEndsAt = paidEnd == null
      ? null
      : paidEnd + kBackupTransitionDuration.inMilliseconds;

  // 1. Active (not yet expired)
  if (effectiveNowMs < activeExpiry) {
    return PlanEntitlement(
      record: record,
      effectiveTier: PlanTier.premium,
      status: isPaidGoverning ? PlanStatus.paidActive : PlanStatus.trialActive,
      inOfflineGrace: false,
      canAutoBackup: true,
      canRestoreOlderBackups: true,
      activeExpiresAt: activeExpiry,
      graceEndsAt: graceEndsAt,
      backupTransitionEndsAt: backupTransitionEndsAt,
    );
  }

  // 2. Expired: check online vs. offline 7-day grace.
  final confirmedExpired =
      isOnline ||
      (record.confirmedOnlineExpiredAt != null &&
          record.confirmedOnlineExpiredAt! >= activeExpiry);

  final inGrace = !confirmedExpired && effectiveNowMs < graceEndsAt;
  final effectiveTier = inGrace ? PlanTier.premium : PlanTier.free;
  final status = inGrace
      ? (isPaidGoverning ? PlanStatus.paidGrace : PlanStatus.trialGrace)
      : (isPaidGoverning ? PlanStatus.paidExpired : PlanStatus.trialExpired);

  // Older backup versions remain restorable while active, in grace, OR inside
  // the 30-day post-paid-expiry transition window.
  final inPaidBackupTransition =
      backupTransitionEndsAt != null && effectiveNowMs < backupTransitionEndsAt;
  final canRestoreOlderBackups = inGrace || inPaidBackupTransition;

  return PlanEntitlement(
    record: record,
    effectiveTier: effectiveTier,
    status: status,
    inOfflineGrace: inGrace,
    canAutoBackup: inGrace,
    canRestoreOlderBackups: canRestoreOlderBackups,
    activeExpiresAt: activeExpiry,
    graceEndsAt: graceEndsAt,
    backupTransitionEndsAt: backupTransitionEndsAt,
  );
}

int? _maxNullable(int? a, int? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a >= b ? a : b;
}

int _ceilDaysRemaining(int? targetMs, int effectiveNowMs) {
  if (targetMs == null || targetMs <= effectiveNowMs) return 0;
  final diffMs = targetMs - effectiveNowMs;
  return (diffMs + Duration.millisecondsPerDay - 1) ~/
      Duration.millisecondsPerDay;
}

String utcDayKey(DateTime dt) {
  final u = dt.toUtc();
  final m = u.month.toString().padLeft(2, '0');
  final d = u.day.toString().padLeft(2, '0');
  return '${u.year}-$m-$d';
}
