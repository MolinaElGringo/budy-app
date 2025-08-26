import 'package:application/src/features/home/presentation/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'theme_mode_provider.dart';
import 'navigation/app_router.dart';
import 'navigation/navigation_service.dart';
import 'navigation/routes.dart';

import '../features/auth/auth_route_module.dart';
import '../features/home/home_route_module.dart';
import 'navigation/route_module.dart';
import '../features/community/community_route_module.dart';
import '../features/messages/messages_route_module.dart';
import '../features/alerts/alerts_route_module.dart';
import '../features/settings/settings_route_module.dart';

class MyApp extends ConsumerWidget {
  MyApp({super.key})
      : _router = AppRouter(
    modules: <RouteModule>[
      AuthRoutes(),
      HomeRoutes(),
      CommunityRoutes(),
      MessagesRoutes(),
      AlertsRoutes(),
      SettingsRoutes(),
    ],
  );

  final AppRouter _router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Budy',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      initialRoute: AppRoutes.home,
      onGenerateRoute: _router.onGenerateRoute,
      navigatorKey: NavigationService.navigatorKey,
    );
  }
}
