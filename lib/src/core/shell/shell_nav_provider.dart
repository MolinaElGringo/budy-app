// @author:     Sebastian Diaz
// Purpose:     Holds the current selected tab in the Shell.
// Comments:    Used by ShellScaffold, BottomNav and related widgets.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Available tabs in the shell navigation.
/// These are displayed in BottomNav and controlled via selectedTabProvider.
enum ShellTab {
  garden,
  community,
}

/// Currently selected tab in the ShellScaffold (default: Garden).
final selectedTabProvider = StateProvider<ShellTab>((ref) => ShellTab.garden);
