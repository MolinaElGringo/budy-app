// @author:     Sebastian Diaz
// Purpose:     Implements the remote data source for fetching plant data.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Remote data source
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/features/garden/data/remote/dto/plant_dto.dart';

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
    return PlantDetailDto.fromJson(obj as Map<String, dynamic>);
  }
}
