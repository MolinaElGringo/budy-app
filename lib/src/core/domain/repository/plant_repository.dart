import '../entities/plant.dart';

/// Abstraction the UI depends on. Impl lives in /data.
abstract class PlantRepository {
  Future<List<PlantWithSnapshot>> getPlantsForUser(String userId);
  Future<PlantWithSnapshot> getPlantDetail(String plantId);
}
