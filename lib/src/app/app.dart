// @author:     Sebastian Diaz
// Purpose:     Entry point widgets of the Budy app.
// Comments:    Initializes theme, router and initial route with an auth gate.
// Date:        30.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'theme_mode_provider.dart';
import 'navigation/app_router.dart';
import 'navigation/navigation_service.dart';
import 'navigation/routes.dart';
import 'navigation/route_module.dart';

import 'package:application/src/app/app_config.dart';
import 'package:application/src/app/app_providers.dart';
import 'package:application/src/features/auth/auth_route_module.dart';
import 'package:application/src/features/garden/garden_route_module.dart';
import 'package:application/src/features/community/community_route_module.dart';
import 'package:application/src/features/messages/messages_route_module.dart';
import 'package:application/src/features/incident/incidents_route_module.dart';
import 'package:application/src/features/settings/settings_route_module.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

/// Decide initial route:
/// - SKIP_AUTH=true  -> Garden
/// - Token present   -> Garden
/// - Otherwise       -> Login
final initialRouteProvider = FutureProvider<String>((ref) async {
  if (AppConfig.i.skipAuth) return AppRoutes.garden;

  final store = ref.read(tokenStoreProvider);
  final api   = ref.read(apiClientProvider);

  final token = await store.read();
  if (token == null || token.isEmpty) return AppRoutes.login;

  api.setBearer(token);
  try {
    await api.getJsonP('/auth/me');            // valide côté backend
    return AppRoutes.garden;
  } catch (_) {
    await store.clear();                        // token mort → reset propre
    return AppRoutes.login;
  }
});


class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = AppRouter(
      modules: <RouteModule>[
        AuthRoutes(),
        GardenRoutes(),
        CommunityRoutes(),
        MessagesRoutes(),
        IncidentsRoutes(),
        SettingsRoutes(),
      ],
    );

    return MaterialApp(
      title: 'Budy',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      navigatorKey: NavigationService.navigatorKey,
      onGenerateRoute: router.onGenerateRoute,
      home: const _SplashGate(), // single place controlling initial nav
    );
  }
}

/// Splash that waits for initialRouteProvider and then navigates on next frame.
class _SplashGate extends ConsumerWidget {
  const _SplashGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(initialRouteProvider);

    return state.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, st) => const Scaffold(
        body: Center(child: Text('Error while deciding initial route')),
      ),
      data: (route) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NavigationService.clearAndGo(route);
        });
        return const Scaffold(body: SizedBox.shrink());
      },
    );
  }
}
