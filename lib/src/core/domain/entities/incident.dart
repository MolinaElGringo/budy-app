// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Déclenché par une Alarm pour un User (ex: dépassement de seuil).
class Incident {
  final String id;
  final String userId;
  final String alarmId;
  final DateTime timestamp;
  final bool seen;

  const Incident({
    required this.id,
    required this.userId,
    required this.alarmId,
    required this.timestamp,
    required this.seen,
  });
}
