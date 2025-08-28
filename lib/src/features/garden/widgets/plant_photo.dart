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
    Widget placeholder = Container(
      color: scheme.surfaceVariant,
      child: const Center(child: Icon(Icons.image, size: 36)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: (imageUrl == null || imageUrl!.isEmpty)
            ? placeholder
            : Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}
