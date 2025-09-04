// @author:     Sebastian Diaz
// Purpose:     represents a metric with its type and unit.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../enums/metric_type.dart';
import '../enums/unit.dart';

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
