// @author:     Sebastian Diaz
// Purpose:     Defines routes for the garden feature module.
// Comments:    Entry point of the app after login or onboarding.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class GardenRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.garden: (_) => const ShellScaffold(useTabs: true),
  };
}


