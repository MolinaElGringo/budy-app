// @author:     Sebastian Diaz
// Purpose:     Implements the GardenPage which displays a list of plants for a user.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Abstraction the UI depends on. Impl lives in /data.
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/alarm.dart';
import 'package:application/src/core/domain/entities/plant_detail.dart';
import 'package:application/src/core/domain/entities/plant_with_snapshot.dart';

abstract class PlantRepository {
  Future<List<PlantWithSnapshot>> getPlants();
  Future<PlantDetail> getPlantDetail(String plantId);
  Future<Alarm> updateAlarmActivity(int alarmId, bool active);
}
