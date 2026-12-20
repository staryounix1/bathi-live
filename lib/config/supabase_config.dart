/// إعدادات مشروع Supabase العامة.
///
/// يُمرَّر Publishable Key وقت البناء عبر
/// `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`، ولا يُوضع Secret Key هنا.
class SupabaseConfig {
  SupabaseConfig._();

  static const String projectRef = 'fihhbimvfsgzfxzoifzv';
  static const String url = 'https://$projectRef.supabase.co';

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static const String jwksUrl = '$url/auth/v1/.well-known/jwks.json';
  static const String recordingFunctionUrl = '$url/functions/v1/zego-recording';

  static bool get isConfigured => publishableKey.isNotEmpty;
}
