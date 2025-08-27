import 'package:flutter/material.dart';
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/incidents_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class IncidentsRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.alerts: (_) => const ShellScaffold(),
  };
}
