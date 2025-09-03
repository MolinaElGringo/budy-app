// @author:     Sebastian Diaz
// Purpose:     Top-level Notifications screen with two tabs: Messages & Alerts.
// Comments:    Uses DefaultTabController; each tab has its own provider-backed list.
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/messages_tab.dart';
import 'widgets/alerts_tab.dart';
import 'providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadMessages = ref.watch(unreadMessagesCountProvider).maybeWhen(
      data: (n) => n,
      orElse: () => 0,
    );
    final unreadAlerts = ref.watch(unreadAlertsCountProvider).maybeWhen(
      data: (n) => n,
      orElse: () => 0,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          bottom: TabBar(
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Messages'),
                    if (unreadMessages > 0) ...[
                      const SizedBox(width: 6),
                      _Badge(count: unreadMessages),
                    ],
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Alerts'),
                    if (unreadAlerts > 0) ...[
                      const SizedBox(width: 6),
                      _Badge(count: unreadAlerts),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            MessagesTab(),
            AlertsTab(),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('$count', style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
