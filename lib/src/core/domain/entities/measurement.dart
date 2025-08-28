// @author:     Sebastian Diaz
// Purpose:     represents a measurement linking a reading session to a metric with a recorded value.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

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
