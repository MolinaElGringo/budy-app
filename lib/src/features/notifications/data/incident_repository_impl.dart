// @author:     Sebastian Diaz
// Purpose:     Maps IncidentRemoteDs DTOs -> AlertIncidentVm page result.
// Comments:   Exposes markSeen / markUnseen instead of markRead.
// Date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/page_result.dart';
import 'package:application/src/features/notifications/data/remote/incident_remote_ds.dart';
import 'package:application/src/features/notifications/domain/repositories/incident_repository.dart';

class IncidentRepositoryImpl implements IncidentRepository {
  final IncidentRemoteDs _remote;
  const IncidentRepositoryImpl(this._remote);

  @override
  Future<PageResult<AlertIncidentVm>> fetchPage({required int page}) async {
    final dto = await _remote.fetchPage(page: page);

    String _normSeverity(String? s) {
      final v = (s ?? '').toLowerCase();
      if (v == 'low' || v == 'medium' || v == 'high') return v;
      return 'unknown';
    }

    final items = dto.items.map((e) {
      final a = e.alarm;
      final sev = _normSeverity(a.severity);

      return AlertIncidentVm(
        id: e.id,
        seen: e.seen,
        timestamp: e.timestamp,
        alarmId: a.id,
        plantId: a.plantId,
        plantName: a.plantName ?? 'Unknown plant',
        severity: sev,
        title: a.name,
        subtitle: '',
        alarmActive: a.active,
      );
    }).toList(growable: false);

    return PageResult<AlertIncidentVm>(
      items: items,
      page: dto.page,
      pageSize: dto.numberPerPage,
      total: dto.totalIncidents,
    );
  }

  @override
  Future<void> markSeen(int incidentId) => _remote.markSeen(incidentId);

  @override
  Future<void> markUnseen(int incidentId) => _remote.markUnseen(incidentId);

  @override
  Future<void> deleteOne(int incidentId) => _remote.deleteOne(incidentId);

  @override
  Future<int> countAll() => _remote.countAll();

  @override
  Future<int> countUnread() => _remote.countUnread();
}
