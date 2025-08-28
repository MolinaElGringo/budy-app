import '../domain/entities/plant.dart';
import '../domain/repository/plant_repository.dart';
import 'remote/dto/plant_dto.dart';
import 'remote/plant_remote_ds.dart';

class PlantRepositoryImpl implements PlantRepository {
  PlantRepositoryImpl(this._remote);
  final PlantRemoteDataSource _remote;

  Plant _toDomain(PlantListItemDto d) => Plant(
    id: d.id,
    userId: d.userId,
    varietyId: d.type,     // map "type" -> varietyId (string for now)
    name: d.name,
    imageUrl: d.imageUrl,
    buddyId: d.buddyId,
  );

  PlantWithSnapshot _bundle(PlantListItemDto d) => PlantWithSnapshot(
    plant: _toDomain(d),
    snapshot: PlantSnapshot(humidity: d.humidity, temperature: d.temperature),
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