// Service contract the UI will depend on (front-facing API for plants).

import '../domain/plant_overview.dart';

abstract class PlantService {
  // Fetch paginated overview of the user's plants.
  Future<PlantOverviewPage> listOverview({
    String? cursor,
    int limit = 20,
    String status = 'all', // healthy|warning|critical|no_data|all
    String? search,
  });
}
