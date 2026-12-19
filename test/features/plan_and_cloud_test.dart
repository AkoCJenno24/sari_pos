import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/cloud/domain/plan_entitlements.dart';

void main() {
  test('POS-028 unfinished setup does not start trial; completing setup starts 60-day trial without resetting', () {
    final day0 = DateTime.utc(2026, 12, 15, 8);
    const unfinished = PlanRecord();
    final e0 = evaluatePlanEntitlement(
      record: unfinished,
      now: day0,
      isOnline: true,
    );
    expect(e0.status, PlanStatus.setupIncomplete);
    expect(e0.effectiveTier, PlanTier.free);
    expect(e0.canAutoBackup, isFalse);

    final started = unfinished.completeSetup(day0);
    expect(started.trialStartsAt, day0.millisecondsSinceEpoch);
    expect(
      started.trialEndsAt,
      day0.add(const Duration(days: 60)).millisecondsSinceEpoch,
    );

    // Calling completeSetup again later never resets trialStartsAt.
    final later = day0.add(const Duration(days: 10));
    final unchanged = started.completeSetup(later);
    expect(unchanged.trialStartsAt, started.trialStartsAt);
    expect(unchanged.trialEndsAt, started.trialEndsAt);

    final eDay59 = evaluatePlanEntitlement(
      record: unchanged,
      now: day0.add(const Duration(days: 59, hours: 23)),
      isOnline: false,
    );
    expect(eDay59.status, PlanStatus.trialActive);
    expect(eDay59.effectiveTier, PlanTier.premium);
  });

  test('POS-028 online expiry downgrades immediately; offline expiry allows 7-day grace without extension', () {
    final day0 = DateTime.utc(2026, 12, 15, 8);
    final trial = const PlanRecord().completeSetup(day0);
    final expiry = day0.add(const Duration(days: 60));

    // Online expiry without renewal -> Free immediately.
    final onlineExpired = evaluatePlanEntitlement(
      record: trial,
      now: expiry,
      isOnline: true,
    );
    expect(onlineExpired.status, PlanStatus.trialExpired);
    expect(onlineExpired.effectiveTier, PlanTier.free);
    expect(onlineExpired.inOfflineGrace, isFalse);

    // Offline just before 7-day grace ends -> Premium.
    final beforeGraceEnd = evaluatePlanEntitlement(
      record: trial,
      now: expiry.add(const Duration(days: 6, hours: 23, minutes: 59)),
      isOnline: false,
    );
    expect(beforeGraceEnd.status, PlanStatus.trialGrace);
    expect(beforeGraceEnd.effectiveTier, PlanTier.premium);
    expect(beforeGraceEnd.inOfflineGrace, isTrue);

    // Offline at/after 7-day grace -> Free.
    final afterGraceEnd = evaluatePlanEntitlement(
      record: trial,
      now: expiry.add(const Duration(days: 7)),
      isOnline: false,
    );
    expect(afterGraceEnd.status, PlanStatus.trialExpired);
    expect(afterGraceEnd.effectiveTier, PlanTier.free);

    // Offline watermark prevents clock rollback / restart from extending grace.
    final watermarked = trial.copyWith(
      offlineClockWatermark: expiry
          .add(const Duration(days: 7, minutes: 1))
          .millisecondsSinceEpoch,
    );
    final rolledBack = evaluatePlanEntitlement(
      record: watermarked,
      now: expiry.add(const Duration(days: 2)),
      isOnline: false,
    );
    expect(rolledBack.effectiveTier, PlanTier.free);
  });

  test('POS-028 paid expiry 30-day recovery version transition is independent of 7-day offline grace', () {
    final day0 = DateTime.utc(2026, 12, 15, 8);
    final paidEnd = day0.add(const Duration(days: 90));
    final paid = const PlanRecord()
        .completeSetup(day0)
        .withPaidExpiry(paidEnd, verifiedAt: day0);

    // Day 29 after paid expiry (online -> Free tier, past 7d grace, inside 30d transition):
    final day29 = evaluatePlanEntitlement(
      record: paid,
      now: paidEnd.add(const Duration(days: 29, hours: 23)),
      isOnline: true,
    );
    expect(day29.effectiveTier, PlanTier.free);
    expect(day29.status, PlanStatus.paidExpired);
    expect(day29.canRestoreOlderBackups, isTrue);

    // Day 30 after paid expiry -> older backup restoration closes.
    final day30 = evaluatePlanEntitlement(
      record: paid,
      now: paidEnd.add(const Duration(days: 30)),
      isOnline: true,
    );
    expect(day30.effectiveTier, PlanTier.free);
    expect(day30.canRestoreOlderBackups, isFalse);
  });

  test(
    'PlanEntitlement countdown helpers and indicative pricing in centavos',
    () {
      expect(kPremiumMonthlyPriceCentavos, 9900);

      final day0 = DateTime.utc(2026, 12, 15, 8);
      final trial = const PlanRecord().completeSetup(day0);

      final atStart = evaluatePlanEntitlement(
        record: trial,
        now: day0,
        isOnline: true,
      );
      expect(atStart.remainingDays(day0), 60);
      expect(atStart.graceRemainingDays(day0), 0);

      // 1 hour before trial ends still rounds up to 1 day left.
      final nearEnd = day0.add(const Duration(days: 59, hours: 23));
      final eNearEnd = evaluatePlanEntitlement(
        record: trial,
        now: nearEnd,
        isOnline: false,
      );
      expect(eNearEnd.remainingDays(nearEnd), 1);

      // Offline grace countdown (day 2 of 7-day grace -> 5 days left).
      final graceDay2 = day0.add(const Duration(days: 62));
      final eGrace = evaluatePlanEntitlement(
        record: trial,
        now: graceDay2,
        isOnline: false,
      );
      expect(eGrace.inOfflineGrace, isTrue);
      expect(eGrace.remainingDays(graceDay2), 0);
      expect(eGrace.graceRemainingDays(graceDay2), 5);

      // Monotonic watermark prevents clock rollback from inflating countdown.
      final watermarked = trial.copyWith(
        offlineClockWatermark: day0
            .add(const Duration(days: 50))
            .millisecondsSinceEpoch,
      );
      final eRolledBack = evaluatePlanEntitlement(
        record: watermarked,
        now: day0.add(const Duration(days: 5)),
        isOnline: false,
      );
      expect(eRolledBack.remainingDays(day0.add(const Duration(days: 5))), 10);

      // Paid expiry 30-day backup transition countdown.
      final paidEnd = day0.add(const Duration(days: 90));
      final paid = trial.withPaidExpiry(paidEnd, verifiedAt: day0);
      final postPaidDay10 = paidEnd.add(const Duration(days: 10));
      final eTransition = evaluatePlanEntitlement(
        record: paid,
        now: postPaidDay10,
        isOnline: true,
      );
      expect(eTransition.canRestoreOlderBackups, isTrue);
      expect(eTransition.backupTransitionRemainingDays(postPaidDay10), 20);
    },
  );

  test(
    'PlanEntitlement countdown helpers and indicative pricing in centavos',
    () {
      expect(kPremiumMonthlyPriceCentavos, 9900);

      final day0 = DateTime.utc(2026, 12, 15, 8);
      final trial = const PlanRecord().completeSetup(day0);

      final atStart = evaluatePlanEntitlement(
        record: trial,
        now: day0,
        isOnline: true,
      );
      expect(atStart.remainingDays(day0), 60);
      expect(atStart.graceRemainingDays(day0), 0);

      // 1 hour before trial ends still rounds up to 1 day left.
      final nearEnd = day0.add(const Duration(days: 59, hours: 23));
      final eNearEnd = evaluatePlanEntitlement(
        record: trial,
        now: nearEnd,
        isOnline: false,
      );
      expect(eNearEnd.remainingDays(nearEnd), 1);

      // Offline grace countdown (day 2 of 7-day grace -> 5 days left).
      final graceDay2 = day0.add(const Duration(days: 62));
      final eGrace = evaluatePlanEntitlement(
        record: trial,
        now: graceDay2,
        isOnline: false,
      );
      expect(eGrace.inOfflineGrace, isTrue);
      expect(eGrace.remainingDays(graceDay2), 0);
      expect(eGrace.graceRemainingDays(graceDay2), 5);

      // Monotonic watermark prevents clock rollback from inflating countdown.
      final watermarked = trial.copyWith(
        offlineClockWatermark: day0
            .add(const Duration(days: 50))
            .millisecondsSinceEpoch,
      );
      final eRolledBack = evaluatePlanEntitlement(
        record: watermarked,
        now: day0.add(const Duration(days: 5)),
        isOnline: false,
      );
      expect(eRolledBack.remainingDays(day0.add(const Duration(days: 5))), 10);

      // Paid expiry 30-day backup transition countdown.
      final paidEnd = day0.add(const Duration(days: 90));
      final paid = trial.withPaidExpiry(paidEnd, verifiedAt: day0);
      final postPaidDay10 = paidEnd.add(const Duration(days: 10));
      final eTransition = evaluatePlanEntitlement(
        record: paid,
        now: postPaidDay10,
        isOnline: true,
      );
      expect(eTransition.canRestoreOlderBackups, isTrue);
      expect(eTransition.backupTransitionRemainingDays(postPaidDay10), 20);
    },
  );
}
