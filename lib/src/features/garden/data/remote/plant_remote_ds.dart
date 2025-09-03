// @author:     Sebastian Diaz
// Purpose:     Implements the remote data source for fetching plant data.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Remote data source
// -----------------------------------------------------------------------------------------


import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';
import 'package:application/src/features/garden/data/remote/dto/plant_dto.dart';

class PlantRemoteDataSource {
  PlantRemoteDataSource(this._api);
  final ApiClient _api;

  Future<List<PlantListItemDto>> fetchPlants() async {
    final list = await _api.getJsonListP('/plants'); // <- prefix + JWT
    return list.map((e) => PlantListItemDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PlantDetailDto> fetchPlantDetail(String plantId) async {
    final obj = await _api.getJsonP('/plant/$plantId');
    return PlantDetailDto.fromJson(obj as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> updateAlarmActivity(int alarmId, bool active) async {
    final res = await _api.postJsonP("alarm/$alarmId/updateActivity", {'active': active});
    return res;

  }

}

