// @author:     Sebastian Diaz
// Purpose:     Implements the remote data source for fetching plant data.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Remote data source
// -----------------------------------------------------------------------------------------


import 'dart:convert';
import 'dart:typed_data';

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

  /// Add new plant
  Future<PlantListItemDto> addPlant({
    required String name,
    String? varietyId,
    String? buddyId,
    Uint8List? imageBytes,
  }) async {
    final body = {
      'name': name,
      'variety_id': varietyId != null ? int.parse(varietyId) : null,
      'budy_id': buddyId != null ? int.parse(buddyId) : null,
      'image': imageBytes != null ? base64Encode(imageBytes) : null,
    };

    final obj = await _api.postJsonP("/plant", body);
    return PlantListItemDto.fromJson(obj as Map<String, dynamic>);
  }

  // Fetch varieties
  Future<List<Map<String, dynamic>>> fetchVarieties() async {
    final list = await _api.getJsonListP("/plant");
    return list.map((v) => {'id': v['id'], 'name': v['name']}).toList();
  }

  Future<void> deleteAlarm(int alarmId) async {
    await _api.deleteJsonP("/alarm/$alarmId");
  }
}

