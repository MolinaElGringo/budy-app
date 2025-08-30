// @author:     Sebastian Diaz
// Purpose:     Implements the GardenPage which displays a list of plants for a user.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:application/src/core/domain/entities/plant_with_snapshot.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/features/garden/data/plant_repository_impl.dart';
import 'package:application/src/features/garden/data/remote/plant_remote_ds.dart';
import 'package:application/src/features/garden/domain/repository/plant_repository.dart';
import 'package:application/src/features/garden/widgets/plant_tile.dart';

class GardenPage extends StatefulWidget {
  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  late final PlantRepository _repo;
  late Future<List<PlantWithSnapshot>> _future;

  @override
  void initState() {
    super.initState();
    final api = ApiClient(baseUrl: 'https://budy-dev.onrender.com');
    _repo = PlantRepositoryImpl(PlantRemoteDataSource(api));
    _future = _repo.getPlantsForUser('user-123'); // TODO: replace with real user id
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
                  IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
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
              if (snap.hasError) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Failed to load plants: ${snap.error}'),
                  ),
                );
              }

              final items = snap.data ?? const <PlantWithSnapshot>[];

              // IMPORTANT: pas de SliverToBoxAdapter dans le builder.
              // On gère le séparateur en doublant le childCount.
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    // indices impairs = séparateurs
                    if (index.isOdd) {
                      return const SizedBox(height: 16);
                    }
                    final i = index ~/ 2;
                    final item = items[i];

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: PlantTile(
                        key: ValueKey(item.plant.id), // clé stable => évite les erreurs d’ordre
                        item: item,
                        tileHeight: 220,
                      ),
                    );
                  },
                  childCount: items.isEmpty ? 0 : (items.length * 2 - 1),
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                  addSemanticIndexes: false,
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}
