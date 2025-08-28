import 'package:flutter/material.dart';
import 'shared/info_row.dart';

class PlantInfoCard extends StatelessWidget {
  const PlantInfoCard({
    super.key,
    required this.name,
    this.humidity,
    this.temperature,
    this.borderRadius = 16,
  });

  final String name;
  final double? humidity;
  final double? temperature;
  final double borderRadius;

  // Simple derived status from readings (tweak thresholds later).
  (IconData, Color, String) _status(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    if (humidity == null || temperature == null) {
      return (Icons.info_outline, c.primary, 'Unknown');
    }
    if (humidity! >= 30 && humidity! <= 70 && temperature! >= 15 && temperature! <= 28) {
      return (Icons.check_circle, Colors.green, 'Healthy');
    }
    if (humidity! > 70) {
      return (Icons.warning_amber_rounded, Colors.orange, 'Slightly overwatered');
    }
    return (Icons.info_outline, c.primary, 'Needs attention');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final (icon, iconColor, statusText) = _status(context);

    return LayoutBuilder(
      builder: (context, c) {
        final maxLabelW = (c.maxWidth * 0.4).clamp(84.0, 104.0);
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: colors.outlineVariant),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                spreadRadius: -4,
                offset: const Offset(0, 4),
                color: Colors.black.withOpacity(0.08),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.info_outline, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              InfoRow(
                label: 'Status',
                maxLabelWidth: maxLabelW,
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: iconColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(statusText, overflow: TextOverflow.ellipsis, softWrap: false),
                    ),
                  ],
                ),
              ),
              if (humidity != null)
                InfoRow(
                  label: 'Soil moisture',
                  maxLabelWidth: maxLabelW,
                  leading: Text('~${humidity!.toStringAsFixed(0)}%'),
                ),
              if (temperature != null)
                InfoRow(
                  label: 'Temp',
                  maxLabelWidth: maxLabelW,
                  leading: Text('~${temperature!.toStringAsFixed(0)} °C'),
                ),
            ],
          ),
        );
      },
    );
  }
}
