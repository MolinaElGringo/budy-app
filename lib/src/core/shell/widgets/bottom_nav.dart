import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shell_nav_provider.dart'; // keep your current location for the provider
import '../../../app/navigation/navigation_service.dart';
import '../../../app/navigation/routes.dart';

class BottomNav extends ConsumerWidget {
  const BottomNav({
    super.key,
    this.onBack,
    this.onGotoGarden,
    this.onGotoCommunity,
  });

  final VoidCallback? onBack;
  final VoidCallback? onGotoGarden;
  final VoidCallback? onGotoCommunity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTabProvider);

    // Decide icon/tooltip based on current route
    final isHome = NavigationService.currentRouteName == AppRoutes.home;
    final backIcon = isHome ? Icons.exit_to_app : Icons.arrow_back;
    final backTooltip = isHome ? 'Exit' : 'Back';

    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: const [
            BoxShadow(blurRadius: 6, spreadRadius: -2, offset: Offset(0, -2)),
          ],
        ),
        child: Row(
          children: [
            // Unified back: Home -> exit app; else -> go Home (clear stack)
            IconButton(
              tooltip: backTooltip,
              onPressed: () => NavigationService.backUnified(),
              icon: Icon(backIcon),
            ),
            const Spacer(),
            _NavButton(
              label: 'Garden',
              icon: Icons.spa_outlined,
              selected: selected == ShellTab.garden,
              onTap: () {
                ref.read(selectedTabProvider.notifier).state = ShellTab.garden;
                onGotoGarden?.call();
              },
            ),
            const SizedBox(width: 24),
            _NavButton(
              label: 'Community',
              icon: Icons.groups_outlined,
              selected: selected == ShellTab.community,
              onTap: () {
                ref.read(selectedTabProvider.notifier).state = ShellTab.community;
                onGotoCommunity?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurface.withOpacity(0.7);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
