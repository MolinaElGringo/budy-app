// @author:     Sebastian Diaz
// Purpose:     Central runtime config (env, flags, endpoints).
// Comments:    Reads values from --dart-define with safe defaults.
// Date:        30.08.2025
// -----------------------------------------------------------------------------------------

/// Global app configuration (singleton).
class AppConfig {
  AppConfig._();

  /// Singleton instance
  static final AppConfig i = AppConfig._();

  // === Endpoints ===
  /// Backend base URL (no trailing slash).
  /// ex: https://budy-dev.onrender.com  |  http://10.0.2.2:3000
  final String baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000', // Android emulator default
  );

  /// API prefix (leading slash, no trailing).
  /// ex: /api  |  '' (if none)
  final String apiPrefix = const String.fromEnvironment(
    'API_PREFIX',
    defaultValue: '/api',
  );

  // === Flags ===
  /// Bypass auth in dev (no JWT required). Keep false in prod.
  final bool skipAuth = const bool.fromEnvironment('SKIP_AUTH', defaultValue: false);

  // === Optional mock token for local dev ===
  /// If provided, will be used as "Authorization: Bearer <token>".
  /// Leave empty when SKIP_AUTH=true or if your backend doesn't enforce auth locally.
  final String mockToken = const String.fromEnvironment('API_TOKEN', defaultValue: '');

  /// Helper to build a full API path (prefix + path).
  /// Example: build('/plants') -> '/api/plants'
  String build(String path) {
    final p = path.startsWith('/') ? path : '/$path';
    final pref = apiPrefix.isEmpty ? '' : apiPrefix;
    return '$pref$p';
  }
}
