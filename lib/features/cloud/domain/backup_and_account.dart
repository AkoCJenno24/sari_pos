import 'dart:convert';

import 'package:crypto/crypto.dart';

enum BackupConflict {
  notRegistered,
  offlineUnavailable,
  unauthorizedAccount,
  emailAlreadyRegistered,
  emailConfirmationRequired,
  invalidSnapshotFormat,
  checksumMismatch,
  unsupportedSchema,
  noBackupFound,
}

class AccountBinding {
  const AccountBinding({
    required this.ownerId,
    required this.email,
    required this.storeId,
    required this.storeName,
    required this.registeredAt,
    this.ownerName = '',
    this.setupCompletedAt,
  });

  final String ownerId;
  final String email;
  final String storeId;
  final String storeName;
  final String ownerName;
  final int registeredAt;
  final int? setupCompletedAt;

  bool get isSetupComplete => setupCompletedAt != null;
}

class RecoveryState {
  const RecoveryState({
    this.generation = 1,
    this.acknowledgedSeq = 0,
    this.highestSeq = 0,
    this.lastSuccessAt,
    this.lastVersionId,
  });

  final int generation;
  final int acknowledgedSeq;
  final int highestSeq;
  final int? lastSuccessAt;
  final String? lastVersionId;

  int get pendingCount =>
      highestSeq > acknowledgedSeq ? highestSeq - acknowledgedSeq : 0;
  bool get hasPendingChanges => pendingCount > 0;
  bool get hasBackup => lastVersionId != null && lastSuccessAt != null;
}

class StoreSnapshot {
  const StoreSnapshot({
    required this.versionId,
    required this.ownerId,
    required this.storeId,
    required this.schemaVersion,
    required this.throughSeq,
    required this.createdAt,
    required this.tables,
    required this.manifestHash,
  });

  final String versionId;
  final String ownerId;
  final String storeId;
  final int schemaVersion;
  final int throughSeq;
  final int createdAt;
  final Map<String, List<Map<String, Object?>>> tables;
  final String manifestHash;

  static String computeManifestHash({
    required int schemaVersion,
    required int throughSeq,
    required Map<String, List<Map<String, Object?>>> tables,
  }) => sha256
      .convert(
        utf8.encode(
          jsonEncode({
            'schemaVersion': schemaVersion,
            'throughSeq': throughSeq,
            'tables': tables,
          }),
        ),
      )
      .toString();

  String toJsonString() => jsonEncode({
    'format': 'sari_pos_snapshot_v1',
    'versionId': versionId,
    'ownerId': ownerId,
    'storeId': storeId,
    'schemaVersion': schemaVersion,
    'throughSeq': throughSeq,
    'createdAt': createdAt,
    'manifestHash': manifestHash,
    'tables': tables,
  });

  /// Parses and validates a raw backup payload. Rejects PDF/CSV exports and
  /// tampered checksums with [BackupConflict].
  static StoreSnapshot parseAndVerify(
    String rawPayload, {
    required String expectedOwnerId,
    required int maxSupportedSchema,
  }) {
    final trimmed = rawPayload.trimLeft();
    if (trimmed.startsWith('%PDF-') || !trimmed.startsWith('{')) {
      throw BackupConflict.invalidSnapshotFormat;
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawPayload);
    } catch (_) {
      throw BackupConflict.invalidSnapshotFormat;
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'sari_pos_snapshot_v1') {
      throw BackupConflict.invalidSnapshotFormat;
    }
    final ownerId = decoded['ownerId'];
    final storeId = decoded['storeId'];
    final versionId = decoded['versionId'];
    final schemaVersion = decoded['schemaVersion'];
    final throughSeq = decoded['throughSeq'];
    final createdAt = decoded['createdAt'];
    final manifestHash = decoded['manifestHash'];
    final rawTables = decoded['tables'];
    if (ownerId is! String ||
        storeId is! String ||
        versionId is! String ||
        schemaVersion is! int ||
        throughSeq is! int ||
        createdAt is! int ||
        manifestHash is! String ||
        rawTables is! Map) {
      throw BackupConflict.invalidSnapshotFormat;
    }
    if (ownerId != expectedOwnerId) {
      throw BackupConflict.unauthorizedAccount;
    }
    if (schemaVersion > maxSupportedSchema) {
      throw BackupConflict.unsupportedSchema;
    }
    final tables = <String, List<Map<String, Object?>>>{};
    for (final entry in rawTables.entries) {
      final list = entry.value;
      if (list is! List) throw BackupConflict.invalidSnapshotFormat;
      tables[entry.key.toString()] = [
        for (final row in list) Map<String, Object?>.from(row as Map),
      ];
    }
    final expectedHash = computeManifestHash(
      schemaVersion: schemaVersion,
      throughSeq: throughSeq,
      tables: tables,
    );
    if (expectedHash != manifestHash) {
      throw BackupConflict.checksumMismatch;
    }
    return StoreSnapshot(
      versionId: versionId,
      ownerId: ownerId,
      storeId: storeId,
      schemaVersion: schemaVersion,
      throughSeq: throughSeq,
      createdAt: createdAt,
      tables: tables,
      manifestHash: manifestHash,
    );
  }
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool isValidEmail(String email) => _emailPattern.hasMatch(email.trim());
