// @author:     Sebastian Diaz
// Purpose:     Displays the shell with tab-based navigation (Garden/Community).
// Comments:    Manages back behavior and tab switching with IndexedStack.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/app/navigation/navigation_service.dart';
import 'package:application/src/app/navigation/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/top_bar.dart';
import '../widgets/bottom_nav.dart';
import '../shell_nav_provider.dart';
import '../../../features/home/presentation/home_page.dart';
import '../../../features/community/presentation/community_page.dart';

class ShellScaffold extends ConsumerWidget {
  const ShellScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(selectedTabProvider);

    return PopScope(
      canPop: false,
      onPopInvoked: (_) {
        // Back button logic:
        // 1. If not on Garden → switch to Garden
        // 2. Else → exit app
        if (currentTab != ShellTab.garden) {
          ref.read(selectedTabProvider.notifier).state = ShellTab.garden;
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              TopBar(
                onAvatarTap: () {
                  // TODO: add profile logic later
                },
                onNotificationsTap: () {
                  // This is a modal page → allow stack nav
                  NavigationService.navigateTo(AppRoutes.messages);

                },
                onSettingsTap: () {
                  NavigationService.navigateTo(AppRoutes.settings);
                },
              ),
              const Divider(height: 1),
              Expanded(
                child: IndexedStack(
                  index: currentTab.index,
                  children: const [
                    HomePage(),
                    CommunityPage(),
                  ],
                ),
              ),
              const BottomNav(), // Now handles logic internally via provider
            ],
          ),
        ),
      ),
    );
  }
}
