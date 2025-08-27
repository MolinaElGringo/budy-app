import '../enums/metric_type.dart';
import '../enums/unit.dart';

/// Dictionnaire des mesures disponibles (ex: température en C°, humidité en %)
class Metric {
  final String id;
  final MetricType type;
  final Unit unit;

  const Metric({
    required this.id,
    required this.type,
    required this.unit,
  });
}
