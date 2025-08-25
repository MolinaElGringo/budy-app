// Simple global service provider using InheritedWidget.
// This lets any widget access shared services (e.g., AuthService) without recreating them.

import 'package:flutter/widgets.dart';
import '../features/auth/data/auth_service.dart';

class AppServices extends InheritedWidget {
  // Expose any shared services here:
  final AuthService auth;

  const AppServices({
    super.key,
    required this.auth,
    required super.child,
  });

  // Helper to read the nearest AppServices from the widget tree.
  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppServices>();
    assert(scope != null, 'AppServices not found in the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppServices oldWidget) {
    // Notify dependents if any provided service instance changes.
    return auth != oldWidget.auth;
  }
}
