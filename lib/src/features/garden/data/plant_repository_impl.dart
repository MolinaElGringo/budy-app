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
import 'package:application/src/core/domain/entities/plant_detail.dart';

import 'package:application/src/features/garden/domain/repository/plant_repository.dart';
import 'package:application/src/features/garden/data/remote/dto/plant_dto.dart';
import 'package:application/src/features/garden/data/remote/plant_remote_ds.dart';


class PlantRepositoryImpl implements PlantRepository {
  PlantRepositoryImpl(this._remote);
  final PlantRemoteDataSource _remote;

  Plant _toDomain(PlantListItemDto d) => Plant(
    id: d.id,
    name: d.name,
    varietyId: d.varietyId,
    varietyName: d.varietyName,
    imageBytes: d.imageBytes,
    buddyId: d.buddyId,
  );

  PlantWithSnapshot _bundle(PlantListItemDto d) => PlantWithSnapshot(
    plant: _toDomain(d),
    snapshot: (d.humidity == null && d.temperature == null)
        ? null
        : PlantSnapshot(humidity: d.humidity, temperature: d.temperature),
  );

  @override
  Future<List<PlantWithSnapshot>> getPlants() async {
    final dtos = await _remote.fetchPlants();
    return dtos.map(_bundle).toList();
  }

  @override
  Future<PlantDetail> getPlantDetail(String plantId) async {
    final dto = await _remote.fetchPlantDetail(plantId);

    // Map statistics to domain model
    final stats = <String, List<TimeSeriesPoint>>{};
    for (final stat in dto.statistics) {
      final metricType = stat['metric']?['metric_type']?.toString() ?? '';
      final graph = stat['graph'] as List? ?? [];

      stats[metricType] = graph
          .map((g) => TimeSeriesPoint(
        timestamp: DateTime.parse(g['timestamp']),
        value: (g['value'] as num).toDouble(),
      ))
          .toList();
    }

// Map alarms
    final alarms = dto.activeAlarms.map((a) {
      final history = (a['history'] as List?)
          ?.map((h) => DateTime.parse(h['timestamp']))
          .toList() ??
          [];
      return Alarm(
        id: a['id'],
        name: a['name'],
        value: (a['value'] as num).toDouble(),
        metricType: a['metric']?['metric_type'] ?? '',
        alarmType: a['alarm_type'] ?? '',
        severity: a['severity'] ?? '',
        history: history,
      );
    }).toList();

// Build detail entity
    return PlantDetail(
      plant: _toDomain(dto.head),
      current: (dto.head.humidity == null && dto.head.temperature == null)
          ? null
          : PlantSnapshot(
        humidity: dto.head.humidity,
        temperature: dto.head.temperature,
      ),
      statistics: stats,
      activeAlarms: alarms,
    );
  }
}
