/// Configuration for the live Sari POS Supabase project (`sari-pos`).
///
/// Uses the modern Supabase publishable key (`sb_publishable_...`), never a
/// `service_role` secret. Both values can be overridden at build time via
/// `--dart-define=SUPABASE_URL=...` and
/// `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xjckrrmncwqsmlxcjodm.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_Dk_bWoKQzaOcGO9_ZuZzMQ_O5AFKn2F',
  );

  static const String backupBucket = 'sari-pos-backups';

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
