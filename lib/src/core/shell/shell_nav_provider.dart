// @author:     Sebastian Diaz
// Purpose:     Holds the current selected tab in the Shell.
// Comments:    Only tabs that exist in the IndexedStack should be here.
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Visible tabs in the shell.
enum ShellTab {
  garden,
  community,
}

final selectedTabProvider = StateProvider<ShellTab>((ref) => ShellTab.garden);
