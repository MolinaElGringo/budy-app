// @author:     Sebastian Diaz
// Purpose:     Repository contract + VM for Alerts (alarm incidents).
// Comments:   Includes markSeen/markUnseen.
// Date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/page_result.dart';

/// VM for one alert row in the Alerts tab.
class AlertIncidentVm {
  final int id;
  final bool seen;
  final DateTime? timestamp;

  // Alarm context:
  final int alarmId;
  final String? plantId;
  final String? plantName;
  final String severity;
  final String title;
  final String subtitle;
  final bool alarmActive;

  const AlertIncidentVm({
    required this.id,
    required this.seen,
    required this.timestamp,
    required this.alarmId,
    required this.plantId,
    required this.plantName,
    required this.severity,
    required this.title,
    required this.subtitle,
    required this.alarmActive,
  });
}

abstract class IncidentRepository {
  Future<PageResult<AlertIncidentVm>> fetchPage({required int page});
  Future<void> markSeen(int incidentId);
  Future<void> markUnseen(int incidentId);
  Future<void> deleteOne(int incidentId);
  Future<int> countAll();
  Future<int> countUnread();
}
