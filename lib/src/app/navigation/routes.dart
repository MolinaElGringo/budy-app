// @author:     Sebastian Diaz
// Purpose:     Centralizes all named routes used across the app.
// Comments:    Used for navigation in route modules and app router.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

/// Named routes used throughout the app.
/// Split into shell (tabs) and standalone pages (login, signup, etc.).
class AppRoutes {
  // --- Shell navigation tabs (managed by ShellScaffold) ---
  static const String garden = '/garden';
  static const String community = '/community';

  // --- Feature pages (navigated via push/pop) ---
  static const String login = '/login';
  static const String signup = '/signup';
  static const String plantState = '/plantState';
  static const String messages = '/messages';
  static const String alerts = '/incident';
  static const String settings = '/settings';

// --- Reserved or future routes ---
// static const String profile = '/profile';
// static const String onboarding = '/onboarding';
// static const String help = '/help';
}
