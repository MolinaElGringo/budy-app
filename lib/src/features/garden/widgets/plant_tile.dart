// @author:     Sebastian Diaz
// Purpose:     Reusable plant tile: photo left + info card right.
// Comments:    Compact, overflow-safe, and SliverList-friendly.
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Reusable plant tile: photo left + info card right (finite height)
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:application/src/features/garden/widgets/plant_photo.dart';
import 'package:application/src/features/garden/widgets/plant_info_card.dart';
import '../../../core/domain/entities/plant_with_snapshot.dart';

class PlantTile extends StatelessWidget {
  const PlantTile({
    super.key,
    required this.item,
    this.tileHeight = 220,
    this.borderRadius = 16,
  });

  final PlantWithSnapshot item;
  final double tileHeight;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScaleFactorOf(context).clamp(1.0, 1.3);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: textScale),
      child: SizedBox(
        height: tileHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: PlantPhoto(
                imageBytes: item.plant.imageBytes,
                borderRadius: borderRadius,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PlantInfoCard(
                name: item.plant.name,
                varietyName: item.plant.varietyName,
                humidity: item.snapshot?.humidity,
                temperature: item.snapshot?.temperature,
                borderRadius: borderRadius,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
