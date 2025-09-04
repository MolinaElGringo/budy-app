// @author:     Sebastian Diaz
// Purpose:     Reusable plant tile: photo left + info card right.
// Comments:    Compact, overflow-safe, and SliverList-friendly.
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: Left photo: displays bytes with fallback placeholder
// -----------------------------------------------------------------------------------------

import 'dart:typed_data';
import 'package:flutter/material.dart';

class PlantPhoto extends StatelessWidget {
  const PlantPhoto({
    super.key,
    required this.imageBytes,
    this.borderRadius = 16,
  });

  final Uint8List? imageBytes;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      color: scheme.surfaceVariant,
      child: const Center(child: Icon(Icons.image, size: 36)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: (imageBytes == null || imageBytes!.isEmpty)
            ? placeholder
            : Image.memory(
          imageBytes!,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}
