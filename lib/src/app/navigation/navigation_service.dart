import 'package:flutter/material.dart';

class NavigationService {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static Future<T?> navigateTo<T extends Object?>(
      String routeName, {
        Object? arguments,
      }) {
    return navigatorKey.currentState!.pushNamed<T>(
      routeName,
      arguments: arguments,
    );
  }

  static void goBack<T extends Object?>([T? result]) {
    navigatorKey.currentState!.pop<T>(result);
  }
}
