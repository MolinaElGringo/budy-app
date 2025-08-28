// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


import 'package:flutter/material.dart';
import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/messages_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class MessagesRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.messages: (_) => const MessagesPage(),
  };
}