// @author:     Sebastian Diaz
// Purpose:     represents a reading session for a plant containing measurements.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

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
