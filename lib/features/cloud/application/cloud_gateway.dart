import 'package:uuid/uuid.dart';

import '../domain/backup_and_account.dart';
import '../domain/plan_entitlements.dart';

enum BackupKind {
  freeLatest('free_latest'),
  autoLatest('auto_latest'),
  dailyPoint('daily_point');

  const BackupKind(this.dbValue);
  final String dbValue;

  static BackupKind fromDbValue(String value) => switch (value) {
    'auto_latest' => BackupKind.autoLatest,
    'daily_point' => BackupKind.dailyPoint,
    _ => BackupKind.freeLatest,
  };
}

class CloudBackupMeta {
  const CloudBackupMeta({
    required this.versionId,
    required this.ownerId,
    required this.storeId,
    required this.throughSeq,
    required this.publishedAt,
    required this.manifestHash,
    this.backupKind = BackupKind.freeLatest,
    this.dayKey,
  });

  final String versionId;
  final String ownerId;
  final String storeId;
  final int throughSeq;
  final int publishedAt;
  final String manifestHash;
  final BackupKind backupKind;
  final String? dayKey;
}

abstract interface class CloudGateway {
  Future<AccountBinding> registerOnline({
    required String email,
    required String storeName,
    required String localStoreId,
    String ownerName = '',
    String? password,
    bool completeSetup = true,
    bool rejectExisting = false,
    DateTime? now,
  });

  Future<AccountBinding> signInOnline({
    required String email,
    String? password,
  });

  Future<void> signOutOnline();

  Future<void> requestPasswordReset({required String email});

  Future<void> deleteAccountOnline({
    required String ownerId,
    required String storeId,
  });

  Future<CloudBackupMeta> uploadFreeBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
  });

  /// Uploads a premium snapshot: updates the store's `auto_latest` backup
  /// atomically, and when [recordDailyPoint] is true, stores a daily recovery
  /// point for [dayKey] while retaining the 30 most recent daily points.
  Future<CloudBackupMeta> uploadPremiumBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
    required bool recordDailyPoint,
    String? dayKey,
  });

  Future<List<CloudBackupMeta>> listBackups({
    required String ownerId,
    required String storeId,
  });

  Future<String> downloadBackupPayload({
    required String ownerId,
    required String storeId,
    required String versionId,
  });

  /// Removes older daily recovery points once the 30-day paid-expiry
  /// transition window closes, leaving only the latest successful backup.
  Future<void> pruneExpiredPaidBackups({
    required String ownerId,
    required String storeId,
  });

  Future<PlanRecord?> fetchPlanRecord({
    required String ownerId,
    required String storeId,
  });

  Future<void> savePlanRecord({
    required String ownerId,
    required String storeId,
    required String storeName,
    String? ownerName,
    required PlanRecord record,
  });

  /// Verifies a Google Play subscription purchase token on the server and
  /// returns the updated [PlanRecord] with server-verified `paidExpiresAt`.
  Future<PlanRecord> verifyPlayPurchase({
    required String ownerId,
    required String storeId,
    required String productId,
    required String purchaseToken,
  });
}

/// Fail-closed cloud gateway used in production if Supabase initialization
/// fails (e.g. cold-start offline), preventing silent fallback to in-memory
/// mock accounts or fake backups.
class UnavailableCloudGateway implements CloudGateway {
  const UnavailableCloudGateway();

  @override
  Future<AccountBinding> registerOnline({
    required String email,
    required String storeName,
    required String localStoreId,
    String ownerName = '',
    String? password,
    bool completeSetup = true,
    bool rejectExisting = false,
    DateTime? now,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<AccountBinding> signInOnline({
    required String email,
    String? password,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<void> signOutOnline() async {}

  @override
  Future<void> requestPasswordReset({required String email}) async =>
      throw BackupConflict.offlineUnavailable;

  @override
  Future<void> deleteAccountOnline({
    required String ownerId,
    required String storeId,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<CloudBackupMeta> uploadFreeBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<CloudBackupMeta> uploadPremiumBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
    required bool recordDailyPoint,
    String? dayKey,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<List<CloudBackupMeta>> listBackups({
    required String ownerId,
    required String storeId,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<String> downloadBackupPayload({
    required String ownerId,
    required String storeId,
    required String versionId,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<void> pruneExpiredPaidBackups({
    required String ownerId,
    required String storeId,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<PlanRecord?> fetchPlanRecord({
    required String ownerId,
    required String storeId,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<void> savePlanRecord({
    required String ownerId,
    required String storeId,
    required String storeName,
    String? ownerName,
    required PlanRecord record,
  }) async => throw BackupConflict.offlineUnavailable;

  @override
  Future<PlanRecord> verifyPlayPurchase({
    required String ownerId,
    required String storeId,
    required String productId,
    required String purchaseToken,
  }) async => throw BackupConflict.offlineUnavailable;
}

/// Offline-testable in-memory cloud gateway that enforces owner isolation,
/// connectivity checks, interrupted-upload safety, free-plan latest-only
/// retention, and premium 30-daily-point + auto-latest retention.
class SimulatedCloudGateway implements CloudGateway {
  SimulatedCloudGateway({this.online = true});

  bool online;
  bool failNextUpload = false;

  final Map<String, AccountBinding> _accountsByEmail = {};
  final Map<String, PlanRecord> _plansByStore = {};
  final Map<String, _StoreCloudBucket> _bucketsByStore = {};

  void _requireOnline() {
    if (!online) throw BackupConflict.offlineUnavailable;
  }

  _StoreCloudBucket _bucketFor(String ownerId, String storeId) {
    final existing = _bucketsByStore[storeId];
    if (existing != null) {
      if (existing.ownerId != ownerId) {
        throw BackupConflict.unauthorizedAccount;
      }
      return existing;
    }
    final created = _StoreCloudBucket(ownerId: ownerId);
    _bucketsByStore[storeId] = created;
    return created;
  }

  String _verifyAndSerialize(
    String ownerId,
    String storeId,
    StoreSnapshot snapshot,
  ) {
    _requireOnline();
    if (snapshot.ownerId != ownerId || snapshot.storeId != storeId) {
      throw BackupConflict.unauthorizedAccount;
    }
    if (failNextUpload) {
      failNextUpload = false;
      throw BackupConflict.offlineUnavailable;
    }
    final payload = snapshot.toJsonString();
    StoreSnapshot.parseAndVerify(
      payload,
      expectedOwnerId: ownerId,
      maxSupportedSchema: snapshot.schemaVersion,
    );
    return payload;
  }

  @override
  Future<AccountBinding> registerOnline({
    required String email,
    required String storeName,
    required String localStoreId,
    String ownerName = '',
    String? password,
    bool completeSetup = true,
    bool rejectExisting = false,
    DateTime? now,
  }) async {
    _requireOnline();
    final cleanEmail = email.trim().toLowerCase();
    final cleanStore = storeName.trim();
    if (!isValidEmail(cleanEmail) || (completeSetup && cleanStore.isEmpty)) {
      throw ArgumentError('Valid email and store name are required');
    }
    final existing = _accountsByEmail[cleanEmail];
    if (existing != null) {
      if (rejectExisting) throw BackupConflict.emailAlreadyRegistered;
      return existing;
    }
    final clock = (now ?? DateTime.now()).toUtc();
    final ts = clock.millisecondsSinceEpoch;
    final binding = AccountBinding(
      ownerId: const Uuid().v5(
        Namespace.url.value,
        'sari-pos/owner/$cleanEmail',
      ),
      email: cleanEmail,
      storeId: localStoreId,
      storeName: cleanStore.isEmpty ? 'My Store' : cleanStore,
      ownerName: ownerName.trim(),
      registeredAt: ts,
      setupCompletedAt: completeSetup ? ts : null,
    );
    _accountsByEmail[cleanEmail] = binding;
    _plansByStore[localStoreId] = completeSetup
        ? const PlanRecord().completeSetup(clock)
        : const PlanRecord();
    return binding;
  }

  @override
  Future<AccountBinding> signInOnline({
    required String email,
    String? password,
  }) async {
    _requireOnline();
    final cleanEmail = email.trim().toLowerCase();
    final existing = _accountsByEmail[cleanEmail];
    if (existing == null) throw BackupConflict.unauthorizedAccount;
    return existing;
  }

  @override
  Future<void> signOutOnline() async {}

  @override
  Future<void> requestPasswordReset({required String email}) async {
    _requireOnline();
    final cleanEmail = email.trim().toLowerCase();
    if (!isValidEmail(cleanEmail)) {
      throw ArgumentError('Enter a valid email address.');
    }
  }

  @override
  Future<void> deleteAccountOnline({
    required String ownerId,
    required String storeId,
  }) async {
    _requireOnline();
    final bucket = _bucketsByStore[storeId];
    if (bucket != null && bucket.ownerId != ownerId) {
      throw BackupConflict.unauthorizedAccount;
    }
    _bucketsByStore.remove(storeId);
    _plansByStore.remove(storeId);
    _accountsByEmail.removeWhere((_, acct) => acct.ownerId == ownerId);
  }

  @override
  Future<CloudBackupMeta> uploadFreeBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
  }) async {
    final payload = _verifyAndSerialize(ownerId, storeId, snapshot);
    final bucket = _bucketFor(ownerId, storeId);
    final meta = CloudBackupMeta(
      versionId: snapshot.versionId,
      ownerId: ownerId,
      storeId: storeId,
      throughSeq: snapshot.throughSeq,
      publishedAt: snapshot.createdAt,
      manifestHash: snapshot.manifestHash,
      backupKind: BackupKind.freeLatest,
    );
    // Free plan retains only the latest successful backup atomically.
    bucket.latest = (meta: meta, payload: payload);
    bucket.dailyPoints.clear();
    return meta;
  }

  @override
  Future<CloudBackupMeta> uploadPremiumBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
    required bool recordDailyPoint,
    String? dayKey,
  }) async {
    final payload = _verifyAndSerialize(ownerId, storeId, snapshot);
    final bucket = _bucketFor(ownerId, storeId);
    final latestMeta = CloudBackupMeta(
      versionId: snapshot.versionId,
      ownerId: ownerId,
      storeId: storeId,
      throughSeq: snapshot.throughSeq,
      publishedAt: snapshot.createdAt,
      manifestHash: snapshot.manifestHash,
      backupKind: BackupKind.autoLatest,
    );
    bucket.latest = (meta: latestMeta, payload: payload);

    if (recordDailyPoint) {
      final key =
          dayKey ??
          utcDayKey(
            DateTime.fromMillisecondsSinceEpoch(
              snapshot.createdAt,
              isUtc: true,
            ),
          );
      final dailyVersionId = const Uuid().v5(
        Namespace.url.value,
        'sari-pos/daily/$storeId/$key/${snapshot.versionId}',
      );
      final dailyMeta = CloudBackupMeta(
        versionId: dailyVersionId,
        ownerId: ownerId,
        storeId: storeId,
        throughSeq: snapshot.throughSeq,
        publishedAt: snapshot.createdAt,
        manifestHash: snapshot.manifestHash,
        backupKind: BackupKind.dailyPoint,
        dayKey: key,
      );
      bucket.dailyPoints[key] = (meta: dailyMeta, payload: payload);
      if (bucket.dailyPoints.length > kMaxDailyRecoveryPoints) {
        final sortedKeys = bucket.dailyPoints.keys.toList()..sort();
        final overflow = sortedKeys.length - kMaxDailyRecoveryPoints;
        for (var i = 0; i < overflow; i++) {
          bucket.dailyPoints.remove(sortedKeys[i]);
        }
      }
    }
    return latestMeta;
  }

  @override
  Future<List<CloudBackupMeta>> listBackups({
    required String ownerId,
    required String storeId,
  }) async {
    _requireOnline();
    final bucket = _bucketsByStore[storeId];
    if (bucket == null) return const [];
    if (bucket.ownerId != ownerId) {
      throw BackupConflict.unauthorizedAccount;
    }
    final list = <CloudBackupMeta>[
      if (bucket.latest != null) bucket.latest!.meta,
      ...bucket.dailyPoints.values.map((e) => e.meta),
    ];
    list.sort((a, b) {
      final byTime = b.publishedAt.compareTo(a.publishedAt);
      if (byTime != 0) return byTime;
      // Prefer auto_latest / free_latest over daily_point at same timestamp.
      return a.backupKind.index.compareTo(b.backupKind.index);
    });
    return list;
  }

  @override
  Future<String> downloadBackupPayload({
    required String ownerId,
    required String storeId,
    required String versionId,
  }) async {
    _requireOnline();
    final bucket = _bucketsByStore[storeId];
    if (bucket == null) throw BackupConflict.noBackupFound;
    if (bucket.ownerId != ownerId) {
      throw BackupConflict.unauthorizedAccount;
    }
    if (bucket.latest?.meta.versionId == versionId) {
      return bucket.latest!.payload;
    }
    for (final entry in bucket.dailyPoints.values) {
      if (entry.meta.versionId == versionId) return entry.payload;
    }
    throw BackupConflict.noBackupFound;
  }

  @override
  Future<void> pruneExpiredPaidBackups({
    required String ownerId,
    required String storeId,
  }) async {
    _requireOnline();
    final bucket = _bucketsByStore[storeId];
    if (bucket == null) return;
    if (bucket.ownerId != ownerId) {
      throw BackupConflict.unauthorizedAccount;
    }
    if (bucket.latest == null && bucket.dailyPoints.isNotEmpty) {
      final sorted = bucket.dailyPoints.values.toList()
        ..sort((a, b) => b.meta.publishedAt.compareTo(a.meta.publishedAt));
      bucket.latest = sorted.first;
    }
    bucket.dailyPoints.clear();
  }

  @override
  Future<PlanRecord?> fetchPlanRecord({
    required String ownerId,
    required String storeId,
  }) async {
    _requireOnline();
    return _plansByStore[storeId];
  }

  @override
  Future<void> savePlanRecord({
    required String ownerId,
    required String storeId,
    required String storeName,
    String? ownerName,
    required PlanRecord record,
  }) async {
    _requireOnline();
    final existing = _plansByStore[storeId];
    // Preserve immutable trial start/end dates once set.
    final preserved = existing != null && existing.hasTrialStarted
        ? record.copyWith(
            trialStartsAt: existing.trialStartsAt,
            trialEndsAt: existing.trialEndsAt,
          )
        : record;
    _plansByStore[storeId] = preserved;
    for (final entry in _accountsByEmail.entries) {
      if (entry.value.storeId == storeId) {
        _accountsByEmail[entry.key] = AccountBinding(
          ownerId: entry.value.ownerId,
          email: entry.value.email,
          storeId: entry.value.storeId,
          storeName: storeName,
          ownerName: ownerName ?? entry.value.ownerName,
          registeredAt: entry.value.registeredAt,
          setupCompletedAt:
              record.setupCompletedAt ?? entry.value.setupCompletedAt,
        );
        break;
      }
    }
  }

  @override
  Future<PlanRecord> verifyPlayPurchase({
    required String ownerId,
    required String storeId,
    required String productId,
    required String purchaseToken,
  }) async {
    _requireOnline();
    if (purchaseToken.trim().isEmpty) {
      throw BackupConflict.unauthorizedAccount;
    }
    final existing = _plansByStore[storeId] ?? const PlanRecord();
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final baseMs = existing.trialEndsAt != null && existing.trialEndsAt! > nowMs
        ? existing.trialEndsAt!
        : nowMs;
    final paidEnd = baseMs + const Duration(days: 30).inMilliseconds;
    final updated = existing.copyWith(paidExpiresAt: paidEnd);
    _plansByStore[storeId] = updated;
    return updated;
  }
}

class _StoreCloudBucket {
  _StoreCloudBucket({required this.ownerId});

  final String ownerId;
  ({CloudBackupMeta meta, String payload})? latest;
  final Map<String, ({CloudBackupMeta meta, String payload})> dailyPoints = {};
}
