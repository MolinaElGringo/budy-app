import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Onglets principaux du shell (le bouton back n’est pas un onglet).
enum ShellTab { garden, community }

/// Onglet sélectionné (par défaut: garden).
final selectedTabProvider = StateProvider<ShellTab>((ref) => ShellTab.garden);
