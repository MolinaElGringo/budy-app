// @author:     Sebastian Diaz
// Purpose:     represents an incident
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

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
