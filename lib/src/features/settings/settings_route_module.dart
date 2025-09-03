import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/settings_page.dart';
import 'presentation/post_edit_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';
import 'package:flutter/material.dart';

class SettingsRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    // Settings page
    AppRoutes.settings: (_) => ShellScaffold(
      child: const SettingsPage(),
    ),

    // Post edit page
    AppRoutes.postEdit: (ctx) {
      final args = ModalRoute.of(ctx)!.settings.arguments;
      if (args is Map<String, dynamic>) {
        return PostEditPage(post: args);
      }
      return const Scaffold(
        body: Center(child: Text("Invalid arguments for PostEditPage")),
      );
    },
  };
}
