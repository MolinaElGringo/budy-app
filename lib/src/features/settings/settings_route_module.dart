import 'package:flutter/material.dart';
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/settings_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class SettingsRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.settings: (_) => const ShellScaffold(child: SettingsPage()),
  };
}
