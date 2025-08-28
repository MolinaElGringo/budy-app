// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Association many-to-many entre Plant et Alarm.
class PlantAlarm {
  final String plantId;
  final String alarmId;

  const PlantAlarm({
    required this.plantId,
    required this.alarmId,
  });
}
