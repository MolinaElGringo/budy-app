import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/top_bar.dart';
import '../widgets/bottom_nav.dart';
import '../../../app/navigation/routes.dart';

/// Scaffold “shell” réutilisable : top bar + bottom nav persistants.
/// Il enveloppe ton contenu de page (ex: HomePage).
class ShellScaffold extends ConsumerWidget {
  const ShellScaffold({
    super.key,
    required this.child,
    this.communityBuilder, // optionnel : contenu Community si tu veux switcher sans route
  });

  final Widget child;
  final WidgetBuilder? communityBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        children: [
          TopBar(
            onAvatarTap: () {
              // TODO: profil
            },
            onNotificationsTap: () {
              Navigator.of(context).pushNamed(AppRoutes.messages);
            },
            onSettingsTap: () {
              Navigator.of(context).pushNamed(AppRoutes.settings);
            },
          ),
          const Divider(height: 1),
          // Contenu
          Expanded(child: child),
          // Bottom nav
          BottomNav(
            onGotoGarden: () {
              // Option simple : naviguer si tu as une route garden
              if (ModalRoute.of(context)?.settings.name != AppRoutes.home) {
                Navigator.of(context).pushNamed(AppRoutes.home);
              }
            },
            onGotoCommunity: () {
              // Pour l’instant route placeholder ; tu pourras la créer plus tard
              Navigator.of(context).pushNamed(AppRoutes.community);
            },
          ),
        ],
      ),
    );
  }
}
