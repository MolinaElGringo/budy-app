// @author:     Sebastian Diaz
// Purpose:     App shell with persistent TopBar/BottomNav and tabbed center.
// Comments:    Uses IndexedStack for tabs; pushes overlays on root navigator.
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shell_nav_provider.dart';
import '../../widgets/top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../../app/navigation/routes.dart'; // AppRoutes
import '../../../features/garden/presentation/garden_page.dart';

class ShellScaffold extends ConsumerWidget {
  const ShellScaffold({
    super.key,
    this.title,
    this.useTabs = false,
    this.child,
  });

  final String? title;
  final bool useTabs;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(selectedTabProvider);

    final Widget bodyContent = useTabs
        ? IndexedStack(
      index: currentTab.index, // 0=garden, 1=community
      children: const [
        GardenPage(),
        _CommunityPlaceholder(),
      ],
    )
        : (child ?? const SizedBox.shrink());

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        // 1) Pop an overlay page first (incident/settings/etc.)
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          rootNav.pop();
          return;
        }

        // 2) If not on Home (Garden), go back to Home
        final tab = ref.read(selectedTabProvider);
        if (tab != ShellTab.garden) {
          ref.read(selectedTabProvider.notifier).state = ShellTab.garden;
          return;
        }

        // 3) Exit app from Home
        await SystemNavigator.pop();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              TopBar(
                appName: title ?? "Budy",
                onAvatarTap: () {},
                onNotificationsTap: () {
                  // Push overlay WITHOUT touching the tab
                  Navigator.of(context, rootNavigator: true)
                      .pushNamed(AppRoutes.alerts);
                },
                onSettingsTap: () {
                  // Push overlay WITHOUT touching the tab
                  Navigator.of(context, rootNavigator: true)
                      .pushNamed(AppRoutes.settings);
                },
              ),
              const Divider(height: 1),
              Expanded(child: bodyContent),
              const BottomNav(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommunityPlaceholder extends StatelessWidget {
  const _CommunityPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Community — TODO'));
  }
}
