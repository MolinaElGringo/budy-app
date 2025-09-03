// @author:     Sebastian Diaz
// Purpose:     represents the route module for the notifications feature.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/notifications_page.dart';

class NotificationsRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.notifications: (_) => const NotificationsPage(),
  };
}