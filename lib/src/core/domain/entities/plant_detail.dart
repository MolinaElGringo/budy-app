// @author:     Sebastian Diaz
// Purpose:     Full plant detail bundle for UI use (current + stats for graphs).
// Comments:    Used only in detail screens, not in list.
// Date:        02.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/plant.dart';
import 'package:application/src/core/domain/entities/plant_snapshot.dart';

class PlantDetail {
  final Plant plant;
  final PlantSnapshot? current;
  final Map<String, List<TimeSeriesPoint>> statistics; // "temperature" & "humidity"
  final List<Alarm> activeAlarms;

  PlantDetail({
    required this.plant,
    this.current,
    required this.statistics,
    required this.activeAlarms,
  });
}

class TimeSeriesPoint {
  final DateTime timestamp;
  final double value;
  TimeSeriesPoint({required this.timestamp, required this.value});
}

class Alarm {
  final int id;
  final String name;
  final double value;
  final String metricType;
  final String alarmType;
  final String severity;
  final List<DateTime> history;

  Alarm({
    required this.id,
    required this.name,
    required this.value,
    required this.metricType,
    required this.alarmType,
    required this.severity,
    required this.history,
  });
}
