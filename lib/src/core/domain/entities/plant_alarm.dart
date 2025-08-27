/// Association many-to-many entre Plant et Alarm.
class PlantAlarm {
  final String plantId;
  final String alarmId;

  const PlantAlarm({
    required this.plantId,
    required this.alarmId,
  });
}
