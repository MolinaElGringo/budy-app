// @author:     Sebastian Diaz
// Purpose:     Implements the GardenPage which displays a list of plants for a user.
// Comments:    Uses AppConfig for baseUrl; injects Bearer token before calling API.
// Date:        31.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/features/garden/presentation/add_plant_page.dart';
import 'package:flutter/material.dart';

import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/auth/token_store.dart';

import 'package:application/src/core/domain/entities/plant_with_snapshot.dart';
import 'package:application/src/features/garden/domain/repository/plant_repository.dart';
import 'package:application/src/features/garden/data/remote/plant_remote_ds.dart';
import 'package:application/src/features/garden/data/plant_repository_impl.dart';
import 'package:application/src/features/garden/widgets/plant_tile.dart';

import 'package:application/src/features/garden/presentation/plant_page.dart';


class GardenPage extends StatefulWidget {
  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  late final ApiClient _api;
  late final PlantRepository _repo;
  late Future<List<PlantWithSnapshot>> _future;

  @override
  void initState() {
    super.initState();

    // ApiClient configured with AppConfig (dart-define friendly)
    _api = ApiClient(baseUrl: AppConfig.i.baseUrl);

    // Data source + repository using the SAME client (so headers apply)
    _repo = PlantRepositoryImpl(PlantRemoteDataSource(_api));

    // First load
    _future = _safeLoad();
  }

  /// Load plants safely:
  /// - inject Bearer token (from prefs or mockToken) unless SKIP_AUTH
  /// - handle errors by returning an empty list
  Future<List<PlantWithSnapshot>> _safeLoad() async {
    try {
      // Inject the bearer token if needed
      if (!AppConfig.i.skipAuth) {
        final store = TokenStorePrefs();
        final saved = await store.read();
        final token = (saved != null && saved.isNotEmpty)
            ? saved
            : AppConfig.i.mockToken; // optional local dev token
        if (token.isNotEmpty) {
          _api.setBearer(token);
        }
      }

      // Fetch user plants (requires bearer on /plants)
      return await _repo.getPlants();
    } catch (_) {
      return <PlantWithSnapshot>[];
    }
  }

  Future<void> _retry() async {
    setState(() {
      _future = _safeLoad();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Plants',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _retry,
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh),
                  ),
                  IconButton(
                    onPressed: () async {
                      // Navigate to AddPlantPage and wait for result
                      final added = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddPlantPage(
                            repo: _repo, // pass the repository
                          ),
                        ),
                      );

                      // If a plant was added, refresh the list
                      if (added == true) {
                        _retry();
                      }
                    },
                    tooltip: 'Add Plant',
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ),

          // Data
          FutureBuilder<List<PlantWithSnapshot>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              final items = snap.data ?? const <PlantWithSnapshot>[];

              if (items.isEmpty) {
                return SliverToBoxAdapter(
                  child: _EmptyState(
                    title: 'No plants yet',
                    message:
                    'Your plants will appear here once the server is ready.',
                    onRetry: _retry,
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    if (index.isOdd) return const SizedBox(height: 16);
                    final i = index ~/ 2;
                    final item = items[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PlantPage(plantId: item.plant.id),
                            ),
                          );
                        },
                        child: PlantTile(item: item),
                      ),
                    );
                  },
                  childCount: items.length * 2 - 1,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- Small empty state widget -----------------------------------

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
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
              label: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
