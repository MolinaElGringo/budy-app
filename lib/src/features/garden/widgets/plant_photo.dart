import 'package:flutter/material.dart';

class PlantPhoto extends StatelessWidget {
  const PlantPhoto({
    super.key,
    required this.image,
    this.borderRadius = 16,
  });

  final String? image;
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
        child: (image == null || image!.isEmpty)
            ? placeholder
            : Image.network(
          image!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}
