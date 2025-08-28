// Remote data-source: knows the concrete API paths.

import '../../../core/network/api_client.dart';
import 'dto/plant_dto.dart';

class PlantRemoteDataSource {
  PlantRemoteDataSource(this._api);
  final ApiClient _api;

  Future<List<PlantListItemDto>> fetchPlantsForUser(String userId) async {
    final list = await _api.getJsonList('/plants/$userId');
    return list
        .map((e) => PlantListItemDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PlantDetailDto> fetchPlantDetail(String plantId) async {
    final obj = await _api.getJson('/plant/$plantId');
    return PlantDetailDto.fromJson(obj);
  }
}
