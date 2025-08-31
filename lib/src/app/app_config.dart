// author:     Sebastian Diaz
// Purpose:    Central runtime config (reads from --dart-define).
// Comments:   Accepts API_BASE_URL or BASE_URL; supports API_PREFIX, SKIP_AUTH, API_TOKEN.
// Date:       30.08.2025
// -----------------------------------------------------------------------------------------

class AppConfig {
  AppConfig._();

  /// Singleton instance
  static final AppConfig i = AppConfig._();

  // === Endpoints ===

  /// Backend base URL (no trailing slash).
  /// Accepts either API_BASE_URL or BASE_URL (first non-empty wins).
  final String baseUrl = (() {
    const a = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    const b = String.fromEnvironment('BASE_URL', defaultValue: '');
    return a.isNotEmpty
        ? a
        : (b.isNotEmpty ? b : 'http://localhost:3000'); // desktop default
  })();

  /// API prefix (leading slash, no trailing). e.g., '/api' or '' if none.
  final String apiPrefix = const String.fromEnvironment(
    'API_PREFIX',
    defaultValue: '',
  );

  // === Flags ===

  /// Bypass auth in dev (no JWT required). Keep false in prod.
  final bool skipAuth = const bool.fromEnvironment('SKIP_AUTH', defaultValue: false);

  // === Optional mock token for local dev ===

  /// If provided, will be used as "Authorization: Bearer <token>".
  final String mockToken = const String.fromEnvironment('API_TOKEN', defaultValue: '');

  /// Helper to build a full API path (prefix + path).
  /// Example: build('/plants') -> '/api/plants'
  String build(String path) {
    final p = path.startsWith('/') ? path : '/$path';
    final pref = apiPrefix.isEmpty ? '' : apiPrefix;
    return '$pref$p';
  }
}
