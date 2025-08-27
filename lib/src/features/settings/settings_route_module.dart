
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/settings_page.dart';

class SettingsRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.settings: (_) => const SettingsPage(),
  };
}

