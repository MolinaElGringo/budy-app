// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


import '../enums/alarm_type.dart';
import '../enums/severity.dart';

/// Règle d’alarme appliquée à un Metric (liée aux plantes via PlantAlarm).
class Alarm {
  final String id;
  final String name;
  final String metricId;
  final AlarmType type;   // > ou <
  final double value;     // seuil
  final bool active;
  final Severity severity;

  const Alarm({
    required this.id,
    required this.name,
    required this.metricId,
    required this.type,
    required this.value,
    required this.active,
    required this.severity,
  });
}
