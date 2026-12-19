import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/cloud/domain/backup_and_account.dart';
import 'package:sari_pos/infrastructure/supabase/supabase_cloud_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('AUD-015 & AUD-018: SupabaseCloudGateway.mapCloudError', () {
    test('passes through BackupConflict unchanged', () {
      for (final c in BackupConflict.values) {
        expect(SupabaseCloudGateway.mapCloudError(c), c);
      }
    });

    test('maps network and timeout errors to offlineUnavailable', () {
      expect(
        SupabaseCloudGateway.mapCloudError(const SocketException('No route')),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(const HttpException('Reset')),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(TimeoutException('25s timeout')),
        BackupConflict.offlineUnavailable,
      );
    });

    test('maps FunctionException status codes accurately', () {
      expect(
        SupabaseCloudGateway.mapCloudError(
          const FunctionException(status: 401),
        ),
        BackupConflict.unauthorizedAccount,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const FunctionException(status: 403),
        ),
        BackupConflict.unauthorizedAccount,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const FunctionException(status: 500),
        ),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const FunctionException(status: 503),
        ),
        BackupConflict.offlineUnavailable,
      );
    });

    test('maps AuthException email confirmation, rate limit, 5xx, and invalid credentials', () {
      expect(
        SupabaseCloudGateway.mapCloudError(
          const AuthException('Email not confirmed', statusCode: '400'),
        ),
        BackupConflict.emailConfirmationRequired,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const AuthException('Too many requests', statusCode: '429'),
        ),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const AuthException('Service unavailable', statusCode: '503'),
        ),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const AuthException('Failed host lookup: supabase.co'),
        ),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const AuthException('Invalid login credentials', statusCode: '400'),
        ),
        BackupConflict.unauthorizedAccount,
      );
    });

    test('maps PostgrestException and StorageException accurately', () {
      expect(
        SupabaseCloudGateway.mapCloudError(
          const PostgrestException(message: 'RLS denied', code: '42501'),
        ),
        BackupConflict.unauthorizedAccount,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const PostgrestException(message: 'Conflict', code: '23505'),
        ),
        BackupConflict.offlineUnavailable,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const StorageException('Forbidden', statusCode: '403'),
        ),
        BackupConflict.unauthorizedAccount,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const StorageException('Not found', statusCode: '404'),
        ),
        BackupConflict.noBackupFound,
      );
      expect(
        SupabaseCloudGateway.mapCloudError(
          const StorageException('Payload too large', statusCode: '413'),
        ),
        BackupConflict.offlineUnavailable,
      );
    });
  });
}
