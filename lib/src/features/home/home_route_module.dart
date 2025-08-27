// @author:     Sebastian Diaz
// Purpose:     Declares the '/home' route and wraps it with ShellScaffold.
// Comments:    Entry point of the app after login or onboarding.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';

import 'presentation/home_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class HomeRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    // The /home route starts the ShellScaffold with Garden tab by default
    AppRoutes.home: (_) => const ShellScaffold(),
  };
}
