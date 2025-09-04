// @author:     Sebastian Diaz
// Purpose:     App shell with persistent TopBar/BottomNav and tabbed center.
// Comments:    Navigator keeps overlays; tab body is a Consumer and reacts to tab changes.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shell_nav_provider.dart';
import '../../widgets/top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../../app/navigation/routes.dart'; // AppRoutes
import '../../../features/garden/presentation/garden_page.dart';
import '../../../features/community/presentation/community_page.dart';
import '../../../features/notifications/presentation/notifications_page.dart';
import '../../../features/settings/presentation/settings_page.dart';

class ShellScaffold extends ConsumerStatefulWidget {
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
  ConsumerState<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends ConsumerState<ShellScaffold> {
  final GlobalKey<NavigatorState> _contentNavKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        // 1) Pop overlay inside content navigator if any
        final nav = _contentNavKey.currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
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
                appName: widget.title ?? "Budy",
                onAvatarTap: () {},
                onNotificationsTap: () {
                  _contentNavKey.currentState?.pushNamed(AppRoutes.notifications);
                },
                onSettingsTap: () {
                  _contentNavKey.currentState?.pushNamed(AppRoutes.settings);
                },
              ),
              const Divider(height: 1),
              Expanded(
                child: Navigator(
                  key: _contentNavKey,
                  onGenerateRoute: (settings) {
                    switch (settings.name) {
                    // Root route of the content area
                      case '/':
                      case null:
                        return MaterialPageRoute(
                          settings: const RouteSettings(name: '/'),
                          builder: (_) => _TabBody(
                            useTabs: widget.useTabs,
                            child: widget.child,
                          ),
                        );
                      case AppRoutes.notifications:
                        return MaterialPageRoute(
                          builder: (_) => const NotificationsPage(),
                          settings: settings,
                        );
                      case AppRoutes.settings:
                        return MaterialPageRoute(
                          builder: (_) => const SettingsPage(),
                          settings: settings,
                        );
                      default:
                      // Fallback to tab body
                        return MaterialPageRoute(
                          settings: const RouteSettings(name: '/'),
                          builder: (_) => _TabBody(
                            useTabs: widget.useTabs,
                            child: widget.child,
                          ),
                        );
                    }
                  },
                ),
              ),
              BottomNav(
                // delegate back/exit awareness to content nav
                canPopInside: () => _contentNavKey.currentState?.canPop() ?? false,
                popInside: () async => _contentNavKey.currentState?.maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reactive tab body that rebuilds when selectedTabProvider changes.
/// Placed inside the route builder so the content updates without recreating the route.
class _TabBody extends ConsumerWidget {
  const _TabBody({required this.useTabs, required this.child});

  final bool useTabs;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!useTabs) {
      return child ?? const SizedBox.shrink();
    }

    final currentTab = ref.watch(selectedTabProvider);
    return IndexedStack(
      index: currentTab.index, // 0=garden, 1=community
      children: const [
        GardenPage(),
        CommunityPage(), // real community screen (feed to come)
      ],
    );
  }
}
