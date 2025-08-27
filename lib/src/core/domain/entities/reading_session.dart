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
