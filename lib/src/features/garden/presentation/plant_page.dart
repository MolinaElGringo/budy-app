// @author:     Sebastian Diaz
// Purpose:     PlantPage shows plant details (image, stats, graphs) for plant/{id}.
// Comments:    Uses fl_chart for graphs; styled layout.
// Date:        02.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/plant.dart';
import 'package:application/src/core/domain/entities/plant_detail.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/auth/token_store.dart';

import 'package:application/src/core/domain/entities/plant_with_snapshot.dart';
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
        print("TokenStorePrefs.read() -> $saved");
        final token = (saved != null && saved.isNotEmpty) ? saved : AppConfig.i.mockToken;
        print("Using token: $token");
        if (token.isNotEmpty) _api.setBearer(token);
      }
      final detail = await _repo.getPlantDetail(widget.plantId);
      print("Plant detail loaded: $detail");
      return detail;
    } catch (e, st) {
      print("Error loading plant detail: $e\n$st");
      return PlantDetail(
        plant: Plant(id: '', name: '', varietyId: '', varietyName: '', imageBytes: null, buddyId: ''),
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
      appBar: AppBar(title: Text("Plant Details")), // HELP
      body: FutureBuilder<PlantDetail>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return Center(child: CircularProgressIndicator());
          final detail = snap.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Image & Header ---
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundImage:
                        detail.plant.imageBytes != null
                            ? MemoryImage(detail.plant.imageBytes!)
                            : null,
                        child: detail.plant.imageBytes == null
                            ? Icon(Icons.spa, size: 48)
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(detail.plant.name,
                          style: Theme.of(context).textTheme.headlineSmall),
                      Text(detail.plant.varietyName ?? 'Unknown species',
                          style: Theme.of(context).textTheme.bodyMedium),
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
                Text("Temperature Trend", style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SizedBox(height: 200, child: LineChartWidget(points: detail.statistics['temperature'] ?? [])),
                const SizedBox(height: 24),
                Text("Humidity Trend", style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SizedBox(height: 200, child: LineChartWidget(points: detail.statistics['humidity'] ?? [])),

                const SizedBox(height: 24),
                Text("Active Alarms", style: Theme.of(context).textTheme.titleMedium),
                ...detail.activeAlarms.map((a) => ListTile(
                  leading: Icon(Icons.warning, color: Colors.redAccent),
                  title: Text(a.name),
                  subtitle: Text(
                      "${a.alarmType} ${a.value} ${a.metricType.toUpperCase()} - ${a.severity}"),
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildChart(Color color) {
    // NOTE: Replace with real historical snapshots from API when available
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            color: color,
            barWidth: 3,
            dotData: FlDotData(show: false),
            spots: const [
              FlSpot(0, 30),
              FlSpot(1, 45),
              FlSpot(2, 50),
              FlSpot(3, 40),
              FlSpot(4, 55),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Small stat card widget -----------------------------------
class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label,
                style:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(value,
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// --- Empty state widget -----------------------------------
class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.title, required this.message, this.onRetry});

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.spa, size: 48),
            const SizedBox(height: 12),
            Text(title, style: t.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: t.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (onRetry != null)
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
          ],
        ),
      ),
    );
  }
}
