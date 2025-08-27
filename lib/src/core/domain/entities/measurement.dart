/// Table d’association ReadingSession ↔ Metric avec une valeur lue.
class Measurement {
  final String id;
  final String readingSessionId;
  final String metricId;
  final double value;

  const Measurement({
    required this.id,
    required this.readingSessionId,
    required this.metricId,
    required this.value,
  });
}
