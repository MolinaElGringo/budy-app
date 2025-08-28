// @author:     Sebastian Diaz
// Purpose:     Declares the '/garden' route and wraps it with ShellScaffold.
// Comments:    Entry point of the app after login or onboarding.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';

import 'presentation/garden_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class GardenRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.garden: (_) => const ShellScaffold(useTabs: true),
  };
}


