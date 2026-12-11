/// Supabase project configuration.
///
/// Defaults point to the project provisioned via Supabase MCP, and can be
/// overridden at build time using `--dart-define`.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xlgfudtdmesklnbqkota.supabase.co',
  );
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_BmfnhtTMC2ZUAXSFfCZfNw_C_zjpmF6',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
