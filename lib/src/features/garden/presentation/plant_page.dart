// @author:     Sebastian Diaz
// Purpose:     PlantPage shows plant details (image, stats, graphs) for plant/{id}.
// Comments:    Uses fl_chart for graphs; styled layout.
// Date:        02.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/plant.dart';
import 'package:application/src/core/domain/entities/plant_detail.dart';
import 'package:application/src/core/domain/enums/alarm_type.dart';
import 'package:application/src/core/network/api_client_extensions.dart';
import 'package:application/src/features/garden/widgets/plant_photo.dart';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/auth/token_store.dart';

import 'package:application/src/features/garden/domain/repository/plant_repository.dart';
import 'package:application/src/features/garden/data/remote/plant_remote_ds.dart';
import 'package:application/src/features/garden/data/plant_repository_impl.dart';

import 'package:application/src/features/garden/widgets/metric_card.dart';
import 'package:application/src/features/garden/widgets/line_chart.dart';

class PlantPage extends StatefulWidget {
  const PlantPage({super.key, required this.plantId});
  final String plantId;

  @override
  State<PlantPage> createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {
  late final ApiClient _api;
  late final PlantRepository _repo;
  late Future<PlantDetail> _future;

  int? _currentUserId; // NEW - to store logged-in user ID

  @override
  void initState() {
    super.initState();
    _api = ApiClient(baseUrl: AppConfig.i.baseUrl);
    _repo = PlantRepositoryImpl(PlantRemoteDataSource(_api));
    _future = _safeLoad();
  }

  Future<PlantDetail> _safeLoad() async {
    try {
      if (!AppConfig.i.skipAuth) {
        final store = TokenStorePrefs();
        final saved = await store.read();

        final token = (saved != null && saved.isNotEmpty) ? saved : AppConfig.i.mockToken;

        if (token.isNotEmpty) _api.setBearer(token);

        // Fetch current user info
        final result = await _api.getJsonP('/auth/me');
        _currentUserId = result['user']['id'] as int?;
      }

      final detail = await _repo.getPlantDetail(widget.plantId);
      return detail;
    } catch (e, st) {
      return PlantDetail(
        plant: Plant(
          id: '',
          name: '',
          varietyId: '',
          varietyName: '',
          imageBytes: null,
          buddyId: '',
          user_id: 0,
        ),
        current: null,
        statistics: {},
        activeAlarms: [],
      );
    }
  }

  Future<void> _retry() async {
    setState(() => _future = _safeLoad());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Plant Details")),
      body: FutureBuilder<PlantDetail>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final detail = snap.data!;

          // Determine if current user owns this plant
          final isOwner = detail.plant.user_id == _currentUserId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Image & Header ---
                Center(
                  child: Column(
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.4,
                        child: PlantPhoto(
                          imageBytes: detail.plant.imageBytes,
                          borderRadius: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        detail.plant.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        detail.plant.varietyName ?? 'Unknown species',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // --- Latest readings ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    MetricCard(
                      icon: Icons.thermostat,
                      label: "Temperature",
                      value: detail.current?.temperature?.toStringAsFixed(1) ?? "-",
                      unit: "°C",
                    ),
                    MetricCard(
                      icon: Icons.water_drop,
                      label: "Humidity",
                      value: detail.current?.humidity?.toStringAsFixed(0) ?? "-",
                      unit: "%",
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // --- Charts ---
                if ((detail.statistics['temperature'] ?? []).isNotEmpty) ...[
                  Text("Temperature Trend", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: LineChartWidget(points: detail.statistics['temperature']!),
                  ),
                  const SizedBox(height: 24),
                ],

                if ((detail.statistics['humidity'] ?? []).isNotEmpty) ...[
                  Text("Humidity Trend", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: LineChartWidget(points: detail.statistics['humidity']!),
                  ),
                ],

                const SizedBox(height: 24),

                // --- Alarms ---
                Text("Alarms", style: Theme.of(context).textTheme.titleMedium),

                ...detail.activeAlarms.map((alarm) => Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: SwitchListTile(
                        value: alarm.active,
                        title: Text(alarm.name),
                        subtitle: Text(
                          "${alarm.type.symbol} ${alarm.value} ${alarm.unit} - ${alarm.severity.name}",
                        ),
                        secondary: const Icon(Icons.warning, color: Colors.redAccent),
                        onChanged: isOwner
                            ? (val) async {
                          setState(() {
                            alarm.active = val; // optimistic UI update
                          });

                          try {
                            final updated = await _repo.updateAlarmActivity(int.parse(alarm.id), val);
                            setState(() {
                              alarm.active = updated.active;
                            });
                          } catch (e) {
                            // Rollback on failure
                            setState(() => alarm.active = !val);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Failed to update alarm: $e")),
                            );
                          }
                        }
                            : null, // Disabled if not owner
                      ),
                    ),

                    // Show delete button only if owner
                    if (isOwner)
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        tooltip: "Delete Alarm",
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Delete Alarm"),
                              content: Text("Are you sure you want to delete '${alarm.name}'?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text("Delete"),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            try {
                              await _repo.deleteAlarm(int.parse(alarm.id));

                              setState(() {
                                detail.activeAlarms.removeWhere((a) => a.id == alarm.id);
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Alarm '${alarm.name}' deleted successfully")),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Failed to delete alarm: $e")),
                              );
                            }
                          }
                        },
                      ),
                  ],
                )),
              ],
            ),
          );
        },
      ),
    );
  }
}
