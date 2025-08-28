// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

// Your domain model (unchanged).

class Plant {
  final String id;
  final String userId;     // owner
  final String varietyId;  // from API "type" (string for now)
  final String name;
  final String? imageUrl;
  final String? buddyId;

  const Plant({
    required this.id,
    required this.userId,
    required this.varietyId,
    required this.name,
    this.imageUrl,
    this.buddyId,
  });
}

/// Current readings shown on the list/info card.
class PlantSnapshot {
  final double? humidity;     // %
  final double? temperature;  // °C

  const PlantSnapshot({this.humidity, this.temperature});
}

/// Convenience bundle UI can consume directly.
class PlantWithSnapshot {
  final Plant plant;
  final PlantSnapshot? snapshot;
  const PlantWithSnapshot({required this.plant, this.snapshot});
}

