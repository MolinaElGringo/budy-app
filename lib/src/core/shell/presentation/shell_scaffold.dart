// lib/features/shell/presentation/shell_scaffold.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/top_bar.dart';
import '../widgets/bottom_nav.dart';
import '../../../app/navigation/navigation_service.dart';
import '../../../app/navigation/routes.dart';

class ShellScaffold extends ConsumerWidget {
  const ShellScaffold({
    super.key,
    required this.child,
    this.communityBuilder,
  });

  final Widget child;
  final WidgetBuilder? communityBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      // don't let the system pop implicitly; we handle it ourselves
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        // Unified back: Home -> exit; else -> go Home
        NavigationService.backUnified();
      },
      child: Scaffold(
        body: Column(
          children: [
            TopBar(
              onAvatarTap: () {},
              onNotificationsTap: () => NavigationService.goSingleTop(AppRoutes.messages),
              onSettingsTap: () => NavigationService.goSingleTop(AppRoutes.settings),
            ),
            const Divider(height: 1),
            Expanded(child: child),
            BottomNav(
              onGotoGarden: () => NavigationService.goTab(AppRoutes.home),
              onGotoCommunity: () => NavigationService.goTab(AppRoutes.community),
            ),
          ],
        ),
      ),
    );
  }
}
