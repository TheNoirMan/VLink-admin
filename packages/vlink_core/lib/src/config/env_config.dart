/// Compile-time configuration injected via `--dart-define`.
///
/// Never store private/secret keys (service-role, Razorpay secret, Mapbox `sk.`)
/// in this class or anywhere in the repository.
class EnvConfig {
  const EnvConfig._();

  static const String env = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static const String mapboxPublicToken = String.fromEnvironment(
    'MAPBOX_PUBLIC_TOKEN',
  );

  static const String mapboxStyleUrl = String.fromEnvironment(
    'MAPBOX_STYLE_URL',
    defaultValue: 'mapbox://styles/mapbox/streets-v12',
  );

  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  static bool get isProd => env == 'prod';
  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasMapboxToken => mapboxPublicToken.isNotEmpty;
  static bool get hasSentryDsn => sentryDsn.isNotEmpty;
}
