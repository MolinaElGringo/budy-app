/// Table d’association Variety ↔ Metric avec min/max recommandés.
class Recommendation {
  final String id;
  final String varietyId;
  final String metricId;
  final double min;
  final double max;

  const Recommendation({
    required this.id,
    required this.varietyId,
    required this.metricId,
    required this.min,
    required this.max,
  });
}
