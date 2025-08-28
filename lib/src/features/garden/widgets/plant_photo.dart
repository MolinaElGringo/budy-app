// Purpose: Left column photo with graceful fallback
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';

class PlantPhoto extends StatelessWidget {
  const PlantPhoto({
    super.key,
    required this.imageUrl,
    this.borderRadius = 16,
  });

  final String? imageUrl;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget child;
    if (imageUrl == null || imageUrl!.isEmpty) {
      child = Container(color: scheme.surfaceVariant);
    } else {
      child = Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        // Placeholders si ça échoue
        loadingBuilder: (c, w, progress) {
          if (progress == null) return w;
          return Container(
            color: scheme.surfaceVariant,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(strokeWidth: 2),
          );
        },
        errorBuilder: (c, e, s) =>
            Container(color: scheme.surfaceVariant, alignment: Alignment.center,
                child: const Icon(Icons.image_not_supported_outlined)),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AspectRatio(aspectRatio: 4 / 5, child: child),
    );
  }
}
