// @author:     Sebastian Diaz
// Purpose:     represents an alarm with its properties.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../enums/alarm_type.dart';
import '../enums/severity.dart';

class Alarm {
  final String id;
  final String name;
  final String metricId;
  final AlarmType type;
  final double value;     // threshold value for the alarm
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
