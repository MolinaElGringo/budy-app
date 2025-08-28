// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Un instant de lecture pour une plante (contient des Measurements).
class ReadingSession {
  final String id;
  final String plantId;
  final DateTime timestamp;

  const ReadingSession({
    required this.id,
    required this.plantId,
    required this.timestamp,
  });
}
