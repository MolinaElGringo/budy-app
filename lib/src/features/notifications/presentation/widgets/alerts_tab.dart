// @author:     Sebastian Diaz
// Purpose:     Alerts tab (alarm incidents) with paging + actions.
// Comments:    Each card shows alarm info, plant name, and action buttons.
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifications_providers.dart';
import 'package:application/src/features/notifications/domain/repositories/incident_repository.dart';
import 'alert_tile.dart';

class AlertsTab extends ConsumerStatefulWidget {
  const AlertsTab({super.key});
  @override
  ConsumerState<AlertsTab> createState() => _AlertsTabState();
}

class _AlertsTabState extends ConsumerState<AlertsTab> {
  int _page = 1;

  Future<void> _refresh() async {
    setState(() => _page = 1);
    ref.invalidate(alertsPageProvider(_page));
    ref.invalidate(unreadAlertsCountProvider);
  }

  Future<void> _toggleSeen(int id, bool currentlySeen) async {
    final repo = ref.read(incidentRepositoryProvider);
    if (currentlySeen) {
      await repo.markUnseen(id);
    } else {
      await repo.markSeen(id);
    }
    ref.invalidate(alertsPageProvider(_page));
    ref.invalidate(unreadAlertsCountProvider);
  }

  Future<void> _delete(int id) async {
    final repo = ref.read(incidentRepositoryProvider);
    await repo.deleteOne(id);
    ref.invalidate(alertsPageProvider(_page));
    ref.invalidate(unreadAlertsCountProvider);
  }

  void _openPlant(String? plantId) {
    if (plantId == null) return;
    // 🔜 TODO: connect to PlantDetail navigation when module is ready
    debugPrint('TODO: Navigate to PlantDetail for plantId=$plantId');
  }

  @override
  Widget build(BuildContext context) {
    final asyncPage = ref.watch(alertsPageProvider(_page));

    return RefreshIndicator(
      onRefresh: _refresh,
      child: asyncPage.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => _ErrorState(onRetry: _refresh),
        data: (page) {
          if (page.items.isEmpty) {
            return _EmptyState(
              title: 'No alerts',
              message: 'Alarm incidents will appear here.',
              onRetry: _refresh,
            );
          }

          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            itemBuilder: (context, i) {
              final a = page.items[i];
              return AlertTile(
                id: a.id,
                seen: a.seen,
                alarmName: a.title,
                severity: a.severity,
                date: a.timestamp,
                plantName: a.plantName ?? 'Unknown plant',
                onSeen: () => _toggleSeen(a.id, a.seen),
                onDelete: () => _delete(a.id),
                onOpen: () => _openPlant(a.plantId),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemCount: page.items.length,
          );
        },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
        const SizedBox(height: 8),
        const Text('Failed to load alerts.'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message, this.onRetry});
  final String title, message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.notifications_active_outlined, size: 48),
          const SizedBox(height: 12),
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: t.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          if (onRetry != null)
            OutlinedButton.icon(
              onPressed: onRetry!,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
        ],
      ),
    );
  }
}
