// @author:     Sebastian Diaz
// Purpose:     Association table Variety ↔ Metric with recommended min/max values.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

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
