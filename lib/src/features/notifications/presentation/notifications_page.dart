// @author:     Sebastian Diaz
// Purpose:     Top-level Notifications screen with two tabs: Messages & Incidents.
// Comments:    Displays unread counters in tab headers.
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/messages_tab.dart';
import 'widgets/incidents_tab.dart';
import 'notifications_providers.dart';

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
              Tab(text: 'Notifications ($unreadMessages)'),
              Tab(text: 'Incidents ($unreadAlerts)'),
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
