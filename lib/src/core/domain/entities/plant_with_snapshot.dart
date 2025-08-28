// @author:     Sebastian Diaz
// Purpose:     Convenience bundle for use cases/UI: plant + optional latest snapshot.
// Comments:    Lives outside of Plant to keep domain pure.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/plant_snapshot.dart';
import 'plant.dart';

class PlantWithSnapshot {
  final Plant plant;
  final PlantSnapshot? snapshot;

  const PlantWithSnapshot({
    required this.plant,
    this.snapshot,
  });

  PlantWithSnapshot copyWith({
    Plant? plant,
    PlantSnapshot? snapshot,
  }) {
    return PlantWithSnapshot(
      plant: plant ?? this.plant,
      snapshot: snapshot ?? this.snapshot,
    );
  }

  @override
  String toString() =>
      'PlantWithSnapshot(plant: ${plant.id}, snapshot: $snapshot)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is PlantWithSnapshot &&
              runtimeType == other.runtimeType &&
              plant == other.plant &&
              snapshot == other.snapshot;

  @override
  int get hashCode => plant.hashCode ^ snapshot.hashCode;
}
