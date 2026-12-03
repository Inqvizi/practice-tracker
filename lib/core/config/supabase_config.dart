/// Supabase project configuration for cloud media storage (avatars bucket).
///
/// Defaults connect to the configured Supabase project and `avatars` bucket.
/// Override them with `--dart-define=SUPABASE_URL=...` and
/// `--dart-define=SUPABASE_ANON_KEY=...` at build/run time.
abstract final class SupabaseConfig {
  static const String _defaultSupabaseUrl =
      'https://wcsrwrpffzwdcvatvxev.supabase.co';
  static const String _defaultSupabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Indjc3J3cnBmZnp3ZGN2YXR2eGV2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTQ4NTU4OTAsImV4cCI6MjExMDQzMTg5MH0.z4hVD0MnjC6crCYSCnxFH0kDXMexM5ChfMEaT04Eq5o';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _defaultSupabaseUrl,
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: _defaultSupabaseAnonKey,
  );

  /// Name of the public Supabase Storage bucket storing profile avatars.
  static const String avatarsBucket = 'avatars';

  /// Returns `true` when both the Supabase project URL and anon key are present.
  static bool get isConfigured =>
      supabaseUrl.startsWith('https://') && supabaseAnonKey.trim().isNotEmpty;
}
