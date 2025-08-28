// @author:     Sebastian Diaz
// Purpose:     Entry point widgets of the Budy app.
// Comments:    Initializes theme, router and navigation for non-shell routes.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/features/incident/incidents_route_module.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'theme_mode_provider.dart';
import 'navigation/app_router.dart';
import 'navigation/navigation_service.dart';
import 'navigation/routes.dart';
import 'navigation/route_module.dart';

import '../features/auth/auth_route_module.dart';
import '../features/garden/garden_route_module.dart';
import '../features/community/community_route_module.dart';
import '../features/messages/messages_route_module.dart';
import '../features/incident/incidents_route_module.dart';
import '../features/settings/settings_route_module.dart';

class MyApp extends ConsumerWidget {
  MyApp({super.key})
      : _router = AppRouter(
    modules: <RouteModule>[
      AuthRoutes(),
      GardenRoutes(),
      CommunityRoutes(),
      MessagesRoutes(),
      IncidentsRoutes(),
      SettingsRoutes(),
    ],
  );

  final AppRouter _router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Budy',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      navigatorKey: NavigationService.navigatorKey,

      // Initial route should be the shell (manages tabs like Garden/Community)
      initialRoute: AppRoutes.garden,

      // All non-shell routes (login, signup, incident…) handled here
      onGenerateRoute: _router.onGenerateRoute,
    );
  }
}
