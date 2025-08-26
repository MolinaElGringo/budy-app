import 'package:flutter/material.dart';
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/home_page.dart';
import '../../features/shell/presentation/shell_scaffold.dart';

class HomeRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    // On garde /home, on emballe simplement la page avec le shell
    AppRoutes.home: (_) => const ShellScaffold(child: HomePage()),
  };
}
