/// Supabase project configuration for cloud media storage (avatars bucket).
///
/// Populate [_defaultSupabaseUrl] and [_defaultSupabaseAnonKey] directly
/// (or pass `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// at build/run time) after creating the Supabase project and `avatars` bucket.
abstract final class SupabaseConfig {
  static const String _defaultSupabaseUrl = '';
  static const String _defaultSupabaseAnonKey = '';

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
