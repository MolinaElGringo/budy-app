// @author:     Sebastian Diaz
// Purpose:     represents the route module for the messages feature.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/messages_page.dart';

class MessagesRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.messages: (_) => const MessagesPage(),
  };
}