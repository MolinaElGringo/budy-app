// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


// shell_scaffold.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shell_nav_provider.dart';
import '../widgets/top_bar.dart';
import '../widgets/bottom_nav.dart';
import '../../../app/navigation/routes.dart'; // pour AppRoutes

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
      // Deux enfants: 0=garden, 1=community
      index: currentTab.index,
      children: const [
        Center(child: Text("Garden Page")),    // remplace par ta vraie page
        Center(child: Text("Community Page")), // remplace par ta vraie page
      ],
    )
        : (child ?? const SizedBox.shrink());

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        // 1) Si une page overlay (incident/settings ou autre) est ouverte, on la pop.
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          rootNav.pop();
          return;
        }

        // 2) Sinon, si on n'est pas sur Home (Garden), on revient à Home.
        final tab = ref.read(selectedTabProvider);
        if (tab != ShellTab.garden) {
          ref.read(selectedTabProvider.notifier).state = ShellTab.garden;
          return;
        }

        // 3) Sinon, on quitte l'app.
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
                  // IMPORTANT: on pousse l'overlay SANS changer de tab.
                  Navigator.of(context, rootNavigator: true)
                      .pushNamed(AppRoutes.alerts);
                },
                onSettingsTap: () {
                  // IMPORTANT: on pousse l'overlay SANS changer de tab.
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
