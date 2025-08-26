// Domain models for the Plants overview list (what the card needs).

enum PlantHealthCode { healthy, warning, critical, noData }
enum Severity { low, medium, high }

// Latest telemetry snapshot used for the card.
class LatestReading {
  final DateTime at;
  final double? moisturePercent; // null if missing
  final double? tempCelsius;     // null if missing

  const LatestReading({required this.at, this.moisturePercent, this.tempCelsius});

  factory LatestReading.fromMap(Map<String, dynamic> m) => LatestReading(
    at: DateTime.parse(m['at'] as String),
    moisturePercent: (m['moisturePercent'] as num?)?.toDouble(),
    tempCelsius: (m['tempC'] as num?)?.toDouble(),
  );
}

// Backend-computed status for the plant card.
class PlantStatus {
  final PlantHealthCode code;
  final String label;
  final Severity? severity;

  const PlantStatus({required this.code, required this.label, this.severity});

  factory PlantStatus.fromMap(Map<String, dynamic> m) => PlantStatus(
    code: PlantHealthCode.values.firstWhere(
          (e) => e.name == (m['code'] as String),
      orElse: () => PlantHealthCode.noData,
    ),
    label: m['label'] as String,
    severity: (m['severity'] == null)
        ? null
        : Severity.values.firstWhere((e) => e.name == (m['severity'] as String)),
  );
}

// Aggregated item used by the overview list (one card).
class PlantOverview {
  final String id;
  final String name;
  final String? photoUrl;
  final String? typeName;
  final LatestReading? latest;
  final PlantStatus status;
  final int? nextWateringInHours;

  const PlantOverview({
    required this.id,
    required this.name,
    this.photoUrl,
    this.typeName,
    this.latest,
    required this.status,
    this.nextWateringInHours,
  });

  factory PlantOverview.fromMap(Map<String, dynamic> m) => PlantOverview(
    id: m['id'] as String,
    name: m['name'] as String,
    photoUrl: m['photoUrl'] as String?,
    typeName: m['typeName'] as String?,
    latest: m['latest'] == null ? null : LatestReading.fromMap(m['latest'] as Map<String, dynamic>),
    status: PlantStatus.fromMap(m['status'] as Map<String, dynamic>),
    nextWateringInHours: m['nextWateringInHours'] as int?,
  );
}

// Simple pagination container returned by the service.
class PlantOverviewPage {
  final List<PlantOverview> items;
  final String? nextCursor;

  const PlantOverviewPage({required this.items, this.nextCursor});

  factory PlantOverviewPage.fromMap(Map<String, dynamic> m) => PlantOverviewPage(
    items: (m['items'] as List<dynamic>)
        .map((e) => PlantOverview.fromMap(e as Map<String, dynamic>))
        .toList(),
    nextCursor: m['nextCursor'] as String?,
  );
}
