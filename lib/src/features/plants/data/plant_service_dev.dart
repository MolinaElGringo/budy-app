// Dev-only implementation returning sample data (no backend).
// Use this to keep the app operational until the real HTTP impl is ready.

import '../domain/plant_overview.dart';
import 'plant_service.dart';

class PlantServiceDev implements PlantService {
  @override
  Future<PlantOverviewPage> listOverview({
    String? cursor,
    int limit = 20,
    String status = 'all',
    String? search,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200)); // small UX delay
    final now = DateTime.now().toUtc();

    final items = <PlantOverview>[
      PlantOverview(
        id: 'p1',
        name: 'Bougainvillea',
        typeName: 'Bougainvillea',
        photoUrl: null, // placeholder image handled in UI
        latest: LatestReading(at: now, moisturePercent: 45, tempCelsius: 24),
        status: const PlantStatus(code: PlantHealthCode.healthy, label: 'Healthy', severity: Severity.low),
        nextWateringInHours: 48,
      ),
      PlantOverview(
        id: 'p2',
        name: 'Roses & Carnations',
        typeName: 'Mix',
        latest: LatestReading(at: now, moisturePercent: 68, tempCelsius: 21),
        status: const PlantStatus(code: PlantHealthCode.warning, label: 'Slightly overwatered', severity: Severity.medium),
        nextWateringInHours: 120,
      ),
      PlantOverview(
        id: 'p3',
        name: 'Cactus Mix',
        typeName: 'Cacti',
        latest: LatestReading(at: now, moisturePercent: 12, tempCelsius: 26),
        status: const PlantStatus(code: PlantHealthCode.healthy, label: 'Stable', severity: Severity.low),
        nextWateringInHours: 504, // ~3 weeks
      ),
    ];

    return PlantOverviewPage(items: items, nextCursor: null);
  }
}
