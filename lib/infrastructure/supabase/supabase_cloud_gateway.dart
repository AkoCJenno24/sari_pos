import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../features/cloud/application/cloud_gateway.dart';
import '../../features/cloud/domain/backup_and_account.dart';
import '../../features/cloud/domain/plan_entitlements.dart';
import 'supabase_config.dart';

/// Live Supabase-backed [CloudGateway] using Supabase Auth, PostgREST
/// (`public.stores`, `public.store_backups`), and private Storage bucket
/// (`sari-pos-backups`) protected by row-level security.
class SupabaseCloudGateway implements CloudGateway {
  SupabaseCloudGateway(this._client);

  final SupabaseClient _client;

  static const Duration _requestTimeout = Duration(seconds: 25);

  @visibleForTesting
  static BackupConflict mapCloudError(Object error) {
    if (error is BackupConflict) return error;
    if (error is SocketException ||
        error is HttpException ||
        error is TimeoutException) {
      return BackupConflict.offlineUnavailable;
    }
    if (error is FunctionException) {
      if (error.status == 401 || error.status == 403) {
        return BackupConflict.unauthorizedAccount;
      }
      return BackupConflict.offlineUnavailable;
    }
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      final status = int.tryParse(error.statusCode ?? '');
      if (msg.contains('email not confirmed') ||
          msg.contains('email_not_confirmed')) {
        return BackupConflict.emailConfirmationRequired;
      }
      if (status != null && (status == 429 || status >= 500)) {
        return BackupConflict.offlineUnavailable;
      }
      if (msg.contains('socket') ||
          msg.contains('network') ||
          msg.contains('timeout') ||
          msg.contains('failed host lookup') ||
          msg.contains('connection')) {
        return BackupConflict.offlineUnavailable;
      }
      return BackupConflict.unauthorizedAccount;
    }
    if (error is PostgrestException) {
      if (error.code == '42501') return BackupConflict.unauthorizedAccount;
      return BackupConflict.offlineUnavailable;
    }
    if (error is StorageException) {
      if (error.statusCode == '403' || error.statusCode == '401') {
        return BackupConflict.unauthorizedAccount;
      }
      if (error.statusCode == '404') return BackupConflict.noBackupFound;
      return BackupConflict.offlineUnavailable;
    }
    return BackupConflict.offlineUnavailable;
  }

  Never _rethrowCloudError(Object error) => throw mapCloudError(error);

  String _requirePassword(String? password) {
    final clean = password?.trim() ?? '';
    if (clean.length < 6) {
      throw ArgumentError('Password must be at least 6 characters');
    }
    return clean;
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
    final cleanEmail = email.trim().toLowerCase();
    final cleanStore = storeName.trim();
    if (!isValidEmail(cleanEmail) || (completeSetup && cleanStore.isEmpty)) {
      throw ArgumentError('Valid email and store name are required');
    }
    final secret = _requirePassword(password);
    try {
      AuthResponse auth;
      try {
        auth = await _client.auth.signUp(email: cleanEmail, password: secret);
      } on AuthException catch (e) {
        if (e.message.toLowerCase().contains('already registered')) {
          if (rejectExisting) throw BackupConflict.emailAlreadyRegistered;
          auth = await _client.auth.signInWithPassword(
            email: cleanEmail,
            password: secret,
          );
        } else {
          rethrow;
        }
      }
      final user = auth.user ?? _client.auth.currentUser;
      if (user == null) throw BackupConflict.unauthorizedAccount;
      // Supabase returns an empty identities list when signUp is called with
      // an email that already exists and email confirmation is enabled.
      if (rejectExisting &&
          user.identities != null &&
          user.identities!.isEmpty) {
        throw BackupConflict.emailAlreadyRegistered;
      }
      final session = auth.session ?? _client.auth.currentSession;
      if (session == null) throw BackupConflict.emailConfirmationRequired;

      final clock = (now ?? DateTime.now()).toUtc();
      final plan = completeSetup
          ? const PlanRecord().completeSetup(clock)
          : const PlanRecord();

      final row = await _client
          .from('stores')
          .upsert({
            'id': localStoreId,
            'owner_id': user.id,
            'store_name': cleanStore.isEmpty ? 'My Store' : cleanStore,
            if (ownerName.trim().isNotEmpty) 'owner_name': ownerName.trim(),
            'registered_at': clock.toIso8601String(),
            if (plan.setupCompletedAt != null)
              'setup_completed_at': _isoFromMs(plan.setupCompletedAt!),
            if (plan.trialStartsAt != null)
              'trial_starts_at': _isoFromMs(plan.trialStartsAt!),
            if (plan.trialEndsAt != null)
              'trial_ends_at': _isoFromMs(plan.trialEndsAt!),
          }, onConflict: 'id')
          .select()
          .single();

      return _bindingFromRow(row, email: cleanEmail);
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<AccountBinding> signInOnline({
    required String email,
    String? password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final hasPassword = password != null && password.trim().isNotEmpty;
    try {
      User? user;
      Session? session;
      if (!hasPassword) {
        final existingUser = _client.auth.currentUser;
        final existingSession = _client.auth.currentSession;
        if (existingUser != null &&
            existingSession != null &&
            (existingUser.email?.trim().toLowerCase() ?? '') == cleanEmail) {
          user = existingUser;
          session = existingSession;
        } else {
          throw BackupConflict.unauthorizedAccount;
        }
      } else {
        final auth = await _client.auth.signInWithPassword(
          email: cleanEmail,
          password: password,
        );
        user = auth.user ?? _client.auth.currentUser;
        session = auth.session ?? _client.auth.currentSession;
      }
      if (user == null) throw BackupConflict.unauthorizedAccount;
      if (session == null) throw BackupConflict.emailConfirmationRequired;

      final rows = await _client
          .from('stores')
          .select()
          .eq('owner_id', user.id)
          .order('registered_at', ascending: true)
          .limit(1);
      if (rows.isNotEmpty) {
        return _bindingFromRow(rows.first, email: cleanEmail);
      }
      // Confirmed user signing in for the first time before store row exists:
      // create a pending store record so they proceed to New User Onboarding.
      final now = DateTime.now().toUtc();
      final inserted = await _client
          .from('stores')
          .insert({
            'id': const Uuid().v4(),
            'owner_id': user.id,
            'store_name': 'My Store',
            'registered_at': now.toIso8601String(),
          })
          .select()
          .single();
      return _bindingFromRow(inserted, email: cleanEmail);
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<void> signOutOnline() async {
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Allow local sign-out even when offline.
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!isValidEmail(cleanEmail)) {
      throw ArgumentError('Enter a valid email address.');
    }
    try {
      await _client.auth.resetPasswordForEmail(cleanEmail);
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<void> deleteAccountOnline({
    required String ownerId,
    required String storeId,
  }) async {
    try {
      var session = _client.auth.currentSession;
      if (session == null) throw BackupConflict.unauthorizedAccount;
      if (session.isExpired) {
        final refreshed = await _client.auth.refreshSession().timeout(
          _requestTimeout,
        );
        session = refreshed.session;
        if (session == null) throw BackupConflict.unauthorizedAccount;
      }
      final res = await _client.functions
          .invoke('delete-account')
          .timeout(_requestTimeout);
      if (res.status < 200 || res.status >= 300) {
        if (res.status == 401 || res.status == 403) {
          throw BackupConflict.unauthorizedAccount;
        }
        throw BackupConflict.offlineUnavailable;
      }
      try {
        await _client.auth.signOut().timeout(_requestTimeout);
      } catch (_) {}
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<CloudBackupMeta> uploadFreeBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
  }) async {
    final payload = _verifySnapshot(ownerId, storeId, snapshot);
    final storagePath = '$ownerId/$storeId/${snapshot.versionId}.json';
    try {
      // 1. Upload payload first so any interruption leaves prior backup intact.
      await _client.storage
          .from(SupabaseConfig.backupBucket)
          .uploadBinary(
            storagePath,
            Uint8List.fromList(utf8.encode(payload)),
            fileOptions: const FileOptions(
              contentType: 'application/json',
              upsert: true,
            ),
          );

      // 2. Publish metadata row.
      await _client.from('store_backups').insert({
        'version_id': snapshot.versionId,
        'owner_id': ownerId,
        'store_id': storeId,
        'backup_kind': BackupKind.freeLatest.dbValue,
        'day_key': null,
        'through_seq': snapshot.throughSeq,
        'schema_version': snapshot.schemaVersion,
        'manifest_hash': snapshot.manifestHash,
        'storage_path': storagePath,
        'published_at': _isoFromMs(snapshot.createdAt),
      });

      // 3. Remove previous backups for this store (free plan keeps latest only).
      final stale = await _client
          .from('store_backups')
          .select('version_id, storage_path')
          .eq('store_id', storeId)
          .neq('version_id', snapshot.versionId);
      if (stale.isNotEmpty) {
        final stalePaths = [for (final r in stale) r['storage_path'] as String];
        final staleIds = [for (final r in stale) r['version_id'] as String];
        await _client
            .from('store_backups')
            .delete()
            .inFilter('version_id', staleIds);
        await _client.storage
            .from(SupabaseConfig.backupBucket)
            .remove(stalePaths);
      }

      return CloudBackupMeta(
        versionId: snapshot.versionId,
        ownerId: ownerId,
        storeId: storeId,
        throughSeq: snapshot.throughSeq,
        publishedAt: snapshot.createdAt,
        manifestHash: snapshot.manifestHash,
        backupKind: BackupKind.freeLatest,
      );
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<CloudBackupMeta> uploadPremiumBackup({
    required String ownerId,
    required String storeId,
    required StoreSnapshot snapshot,
    required bool recordDailyPoint,
    String? dayKey,
  }) async {
    final payload = _verifySnapshot(ownerId, storeId, snapshot);
    final storagePath = '$ownerId/$storeId/${snapshot.versionId}.json';
    try {
      await _client.storage
          .from(SupabaseConfig.backupBucket)
          .uploadBinary(
            storagePath,
            Uint8List.fromList(utf8.encode(payload)),
            fileOptions: const FileOptions(
              contentType: 'application/json',
              upsert: true,
            ),
          );

      // Publish new auto_latest row first, then remove previous auto_latest/free_latest.
      await _client.from('store_backups').insert({
        'version_id': snapshot.versionId,
        'owner_id': ownerId,
        'store_id': storeId,
        'backup_kind': BackupKind.autoLatest.dbValue,
        'day_key': null,
        'through_seq': snapshot.throughSeq,
        'schema_version': snapshot.schemaVersion,
        'manifest_hash': snapshot.manifestHash,
        'storage_path': storagePath,
        'published_at': _isoFromMs(snapshot.createdAt),
      });

      final oldLatest = await _client
          .from('store_backups')
          .select('version_id, storage_path')
          .eq('store_id', storeId)
          .inFilter('backup_kind', [
            BackupKind.autoLatest.dbValue,
            BackupKind.freeLatest.dbValue,
          ])
          .neq('version_id', snapshot.versionId);
      if (oldLatest.isNotEmpty) {
        await _client.from('store_backups').delete().inFilter('version_id', [
          for (final r in oldLatest) r['version_id'] as String,
        ]);
        await _client.storage.from(SupabaseConfig.backupBucket).remove([
          for (final r in oldLatest) r['storage_path'] as String,
        ]);
      }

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
        final dailyPath = '$ownerId/$storeId/$dailyVersionId.json';
        await _client.storage
            .from(SupabaseConfig.backupBucket)
            .uploadBinary(
              dailyPath,
              Uint8List.fromList(utf8.encode(payload)),
              fileOptions: const FileOptions(
                contentType: 'application/json',
                upsert: true,
              ),
            );
        // Replace any existing daily_point for the same day_key.
        final sameDay = await _client
            .from('store_backups')
            .select('version_id, storage_path')
            .eq('store_id', storeId)
            .eq('backup_kind', BackupKind.dailyPoint.dbValue)
            .eq('day_key', key);
        await _client.from('store_backups').insert({
          'version_id': dailyVersionId,
          'owner_id': ownerId,
          'store_id': storeId,
          'backup_kind': BackupKind.dailyPoint.dbValue,
          'day_key': key,
          'through_seq': snapshot.throughSeq,
          'schema_version': snapshot.schemaVersion,
          'manifest_hash': snapshot.manifestHash,
          'storage_path': dailyPath,
          'published_at': _isoFromMs(snapshot.createdAt),
        });
        if (sameDay.isNotEmpty) {
          await _client.from('store_backups').delete().inFilter('version_id', [
            for (final r in sameDay) r['version_id'] as String,
          ]);
          await _client.storage.from(SupabaseConfig.backupBucket).remove([
            for (final r in sameDay) r['storage_path'] as String,
          ]);
        }

        // Enforce 30-daily-point rolling window.
        final allDaily = await _client
            .from('store_backups')
            .select('version_id, storage_path, day_key')
            .eq('store_id', storeId)
            .eq('backup_kind', BackupKind.dailyPoint.dbValue)
            .order('day_key', ascending: true);
        if (allDaily.length > kMaxDailyRecoveryPoints) {
          final overflow = allDaily.sublist(
            0,
            allDaily.length - kMaxDailyRecoveryPoints,
          );
          await _client.from('store_backups').delete().inFilter('version_id', [
            for (final r in overflow) r['version_id'] as String,
          ]);
          await _client.storage.from(SupabaseConfig.backupBucket).remove([
            for (final r in overflow) r['storage_path'] as String,
          ]);
        }
      }

      return CloudBackupMeta(
        versionId: snapshot.versionId,
        ownerId: ownerId,
        storeId: storeId,
        throughSeq: snapshot.throughSeq,
        publishedAt: snapshot.createdAt,
        manifestHash: snapshot.manifestHash,
        backupKind: BackupKind.autoLatest,
      );
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<List<CloudBackupMeta>> listBackups({
    required String ownerId,
    required String storeId,
  }) async {
    try {
      final rows = await _client
          .from('store_backups')
          .select()
          .eq('owner_id', ownerId)
          .eq('store_id', storeId)
          .order('published_at', ascending: false);
      return [
        for (final r in rows)
          CloudBackupMeta(
            versionId: r['version_id'] as String,
            ownerId: r['owner_id'] as String,
            storeId: r['store_id'] as String,
            throughSeq: (r['through_seq'] as num).toInt(),
            publishedAt: DateTime.parse(r['published_at'] as String)
                .toUtc()
                .millisecondsSinceEpoch,
            manifestHash: r['manifest_hash'] as String,
            backupKind: BackupKind.fromDbValue(r['backup_kind'] as String),
            dayKey: r['day_key'] as String?,
          ),
      ];
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<String> downloadBackupPayload({
    required String ownerId,
    required String storeId,
    required String versionId,
  }) async {
    try {
      final rows = await _client
          .from('store_backups')
          .select('storage_path')
          .eq('owner_id', ownerId)
          .eq('store_id', storeId)
          .eq('version_id', versionId)
          .limit(1);
      if (rows.isEmpty) throw BackupConflict.noBackupFound;
      final path = rows.first['storage_path'] as String;
      final bytes = await _client.storage
          .from(SupabaseConfig.backupBucket)
          .download(path);
      return utf8.decode(bytes);
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<void> pruneExpiredPaidBackups({
    required String ownerId,
    required String storeId,
  }) async {
    try {
      final daily = await _client
          .from('store_backups')
          .select('version_id, storage_path')
          .eq('owner_id', ownerId)
          .eq('store_id', storeId)
          .eq('backup_kind', BackupKind.dailyPoint.dbValue);
      if (daily.isEmpty) return;
      await _client.from('store_backups').delete().inFilter('version_id', [
        for (final r in daily) r['version_id'] as String,
      ]);
      await _client.storage.from(SupabaseConfig.backupBucket).remove([
        for (final r in daily) r['storage_path'] as String,
      ]);
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<PlanRecord?> fetchPlanRecord({
    required String ownerId,
    required String storeId,
  }) async {
    try {
      final rows = await _client
          .from('stores')
          .select(
            'setup_completed_at, trial_starts_at, trial_ends_at, paid_expires_at',
          )
          .eq('owner_id', ownerId)
          .eq('id', storeId)
          .limit(1);
      if (rows.isEmpty) return null;
      final r = rows.first;
      return PlanRecord(
        setupCompletedAt: _msFromIso(r['setup_completed_at'] as String?),
        trialStartsAt: _msFromIso(r['trial_starts_at'] as String?),
        trialEndsAt: _msFromIso(r['trial_ends_at'] as String?),
        paidExpiresAt: _msFromIso(r['paid_expires_at'] as String?),
      );
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<void> savePlanRecord({
    required String ownerId,
    required String storeId,
    required String storeName,
    String? ownerName,
    required PlanRecord record,
  }) async {
    try {
      // Note: paid_expires_at is intentionally never written from the client;
      // server-side billing webhooks / service_role exclusively manage it.
      await _client
          .from('stores')
          .update({
            'store_name': storeName,
            'owner_name': ?ownerName,
            if (record.setupCompletedAt != null)
              'setup_completed_at': _isoFromMs(record.setupCompletedAt!),
          })
          .eq('owner_id', ownerId)
          .eq('id', storeId);
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  @override
  Future<PlanRecord> verifyPlayPurchase({
    required String ownerId,
    required String storeId,
    required String productId,
    required String purchaseToken,
  }) async {
    try {
      var session = _client.auth.currentSession;
      if (session == null) throw BackupConflict.unauthorizedAccount;
      if (session.isExpired) {
        final refreshed = await _client.auth.refreshSession().timeout(
          _requestTimeout,
        );
        session = refreshed.session;
        if (session == null) throw BackupConflict.unauthorizedAccount;
      }
      final res = await _client.functions
          .invoke(
            'verify-play-purchase',
            body: {
              'storeId': storeId,
              'productId': productId,
              'purchaseToken': purchaseToken,
            },
          )
          .timeout(_requestTimeout);
      if (res.status < 200 || res.status >= 300) {
        if (res.status == 401 || res.status == 403) {
          throw BackupConflict.unauthorizedAccount;
        }
        throw BackupConflict.offlineUnavailable;
      }
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      return PlanRecord(
        trialStartsAt: _msFromIso(data['trial_starts_at'] as String?),
        trialEndsAt: _msFromIso(data['trial_ends_at'] as String?),
        paidExpiresAt: _msFromIso(data['paid_expires_at'] as String?),
      );
    } catch (e) {
      _rethrowCloudError(e);
    }
  }

  String _verifySnapshot(
    String ownerId,
    String storeId,
    StoreSnapshot snapshot,
  ) {
    if (snapshot.ownerId != ownerId || snapshot.storeId != storeId) {
      throw BackupConflict.unauthorizedAccount;
    }
    final payload = snapshot.toJsonString();
    StoreSnapshot.parseAndVerify(
      payload,
      expectedOwnerId: ownerId,
      maxSupportedSchema: snapshot.schemaVersion,
    );
    return payload;
  }

  AccountBinding _bindingFromRow(
    Map<String, dynamic> row, {
    required String email,
  }) => AccountBinding(
    ownerId: row['owner_id'] as String,
    email: email,
    storeId: row['id'] as String,
    storeName: row['store_name'] as String,
    ownerName: (row['owner_name'] as String?) ?? '',
    registeredAt: _msFromIso(row['registered_at'] as String?) ?? 0,
    setupCompletedAt: _msFromIso(row['setup_completed_at'] as String?),
  );

  static String _isoFromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();

  static int? _msFromIso(String? iso) =>
      iso == null ? null : DateTime.parse(iso).toUtc().millisecondsSinceEpoch;
}
