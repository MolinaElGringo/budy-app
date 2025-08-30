// @author:     Sebastian Diaz
// Purpose:     implements the PlantRepository interface to manage plant data.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Repository implementation
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/plant.dart';
import 'package:application/src/core/domain/entities/plant_snapshot.dart';
import 'package:application/src/core/domain/entities/plant_with_snapshot.dart';
import 'package:application/src/features/garden/domain/repository/plant_repository.dart';
import 'package:application/src/features/garden/data/remote/dto/plant_dto.dart';
import 'package:application/src/features/garden/data/remote/plant_remote_ds.dart';

class PlantRepositoryImpl implements PlantRepository {
  PlantRepositoryImpl(this._remote);
  final PlantRemoteDataSource _remote;

  Plant _toDomain(PlantListItemDto d) => Plant(
    id: d.id,
    userId: d.userId,
    varietyId: d.type,
    name: d.name,
    imageBytes: d.imageBytes, // <- bytes
    buddyId: d.buddyId,
  );

  PlantWithSnapshot _bundle(PlantListItemDto d) => PlantWithSnapshot(
    plant: _toDomain(d),
    snapshot: (d.humidity == null && d.temperature == null)
        ? null
        : PlantSnapshot(humidity: d.humidity, temperature: d.temperature),
  );

  @override
  Future<List<PlantWithSnapshot>> getPlantsForUser(String userId) async {
    final dtos = await _remote.fetchPlantsForUser(userId);
    return dtos.map(_bundle).toList();
  }

  @override
  Future<PlantWithSnapshot> getPlantDetail(String plantId) async {
    final dto = await _remote.fetchPlantDetail(plantId);
    return _bundle(dto.head);
  }
}
