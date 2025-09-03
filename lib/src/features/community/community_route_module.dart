// @author:     Sebastian Diaz
// Purpose:     Defines routes for the Community feature.
// Comments:    Route selects the Community tab on the tabbed Shell.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/features/community/presentation/community_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import '../../core/shell/presentation/shell_scaffold.dart';
import '../../core/shell/shell_nav_provider.dart';

class CommunityRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.community: (_) => const _CommunityShellEntry(),
  };
}

/// Enters the main Shell with tabs, then selects the Community tab.
/// This keeps a single source of truth for tab navigation.
class _CommunityShellEntry extends ConsumerStatefulWidget {
  const _CommunityShellEntry({super.key});

  @override
  ConsumerState<_CommunityShellEntry> createState() => _CommunityShellEntryState();
}

class _CommunityShellEntryState extends ConsumerState<_CommunityShellEntry> {
  @override
  void initState() {
    super.initState();
    // Post-frame to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedTabProvider.notifier).state = ShellTab.community;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Always show the tabbed shell here (no child override).
    return const ShellScaffold(useTabs: true);
  }
}
