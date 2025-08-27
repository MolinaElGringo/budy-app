// @author:     Sebastian Diaz
// Purpose:     Centralized navigator service for secondary screens (not the main shell).
// Comments:    To be used only for push/pop outside ShellScaffold.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class NavigationService {
  NavigationService._();

  static final navigatorKey = GlobalKey<NavigatorState>();

  static NavigatorState get _nav => navigatorKey.currentState!;

  /// Whether the navigator can pop a route.
  static bool canPop() => _nav.canPop();

  /// Pop one route if possible. Returns true if a pop happened.
  static Future<bool> maybePop<T extends Object?>([T? result]) {
    return _nav.maybePop<T>(result);
  }

  /// Try to pop; if not possible, exit the app.
  static Future<void> backOrExit() async {
    final didPop = await maybePop();
    if (!didPop) SystemNavigator.pop();
  }

  /// Push a named route (e.g. login, signup). Should not be used inside the shell.
  static Future<T?> navigateTo<T extends Object?>(
      String route, {
        Object? args,
      }) {
    return _nav.pushNamed<T>(route, arguments: args);
  }

  /// Replace current route with a new one (outside shell).
  static Future<T?> replaceWith<T extends Object?, TO extends Object?>(
      String route, {
        Object? args,
        TO? result,
      }) {
    return _nav.pushReplacementNamed<T, TO>(route, arguments: args, result: result);
  }

  /// Clear navigation stack and go to new route (ex: logout).
  static Future<T?> clearAndGo<T extends Object?>(
      String route, {
        Object? args,
      }) {
    return _nav.pushNamedAndRemoveUntil<T>(route, (r) => false, arguments: args);
  }
}
