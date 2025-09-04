// @author:     Sebastian Diaz
// Purpose:     Bottom navigation bar with tab switching and back/exit button.
// Comments:    Back -> pop root overlay or switch to Garden; else Exit app.
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shell/shell_nav_provider.dart';

class BottomNav extends ConsumerWidget {
  const BottomNav({
    super.key,
    this.canPopInside,
    this.popInside,
  });

  /// Provided by ShellScaffold to check/popup overlays inside content navigator.
  final bool Function()? canPopInside;
  final Future<bool?> Function()? popInside;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(selectedTabProvider);
    final isGarden = tab == ShellTab.garden;

    final showBack = (canPopInside?.call() ?? false) || !isGarden;
    final icon = showBack ? Icons.arrow_back : Icons.exit_to_app;
    final tooltip = showBack ? 'Back' : 'Exit';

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
            IconButton(
              tooltip: tooltip,
              onPressed: () async {
                if (canPopInside?.call() ?? false) {
                  await popInside?.call();
                  return;
                }
                if (!isGarden) {
                  ref.read(selectedTabProvider.notifier).state = ShellTab.garden;
                  return;
                }
                await SystemNavigator.pop(); // Exit app
              },
              icon: Icon(icon),
            ),
            const Spacer(),
            _NavButton(
              label: 'Garden',
              icon: Icons.spa_outlined,
              selected: isGarden,
              onTap: () {
                ref.read(selectedTabProvider.notifier).state = ShellTab.garden;
              },
            ),
            const SizedBox(width: 24),
            _NavButton(
              label: 'Community',
              icon: Icons.groups_outlined,
              selected: !isGarden,
              onTap: () {
                ref.read(selectedTabProvider.notifier).state = ShellTab.community;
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
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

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
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
