// @author:     Sebastian Diaz
// Purpose:     Generates app routes outside the Shell (login, signup…).
// Comments:    Collects routes from modules and delegates shell to main route.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'route_module.dart';

class AppRouter {
  AppRouter({required List<RouteModule> modules})
      : _routes = Map.unmodifiable({
    for (final m in modules) ...m.routes,
  });

  final RouteBuilderMap _routes;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final builder = _routes[settings.name];

    if (builder != null) {
      return MaterialPageRoute(
        builder: builder,
        settings: settings,
      );
    }

    // 404 fallback
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text('404 - Page not found')),
      ),
      settings: const RouteSettings(name: '/404'),
    );
  }
}
