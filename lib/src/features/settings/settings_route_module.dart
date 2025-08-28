// @author:     Sebastian Diaz
// Purpose:     Defines the route module for the settings feature.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/settings_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class SettingsRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.settings: (_) => ShellScaffold(
      child: const SettingsPage(),
    ),
  };
}
