// @author:     Sebastian Diaz
// Purpose:     represents an alarm with its properties.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../enums/alarm_type.dart';
import '../enums/severity.dart';

const Map<String, String> unitSymbols = {
  'CELSIUS': '°C',
  'FAHRENHEIT': '°F',
  'PERCENT': '%',
  'LITER': 'L',
};

String unitToSymbol(String? unit) {
  if (unit == null) return '';
  return unitSymbols[unit.toUpperCase()] ?? unit; // fallback to original string
}

class Alarm {
  final String id;          // keep as string to match domain
  final String name;
  final String metricId;
  final AlarmType type;
  final double value;
  final Severity severity;
  final String unit;
  String metricType;         // optional for display
  List<DateTime>? history;   // optional

  bool active;

  Alarm({
    required this.id,
    required this.name,
    required this.metricId,
    required this.type,
    required this.value,
    required this.severity,
    this.metricType = '',
    this.history,
    required this.active,
    required this.unit,
  });

  factory Alarm.fromApi(Map<String, dynamic> json) {
    final metric = json['metric'] as Map<String, dynamic>?;

    return Alarm(
      id: json['id'].toString(),
      name: json['name'],
      metricId: metric?['id'].toString() ?? '',
      type: parseAlarmType(json['alarm_type'] ?? ''),
      value: (json['value'] as num).toDouble(),
      severity: parseSeverity(json['severity'] ?? ''),
      metricType: metric?['metric_type'] ?? '',
      active: json['active'] ?? true,
      unit: unitToSymbol(metric?['unit'] as String?),
      history: (json['history'] as List?)
          ?.map((h) => DateTime.parse(h['timestamp']))
          .toList(),
    );
  }






}
