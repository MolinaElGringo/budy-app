// Purpose: Right column info card (overflow-safe)
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';

class PlantInfoCard extends StatelessWidget {
  const PlantInfoCard({
    super.key,
    required this.name,
    required this.varietyName,
    required this.humidity,
    required this.temperature,
    this.borderRadius = 16,
  });

  final String name;
  final String? varietyName;
  final double? humidity;
  final double? temperature;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    String statusText;
    IconData statusIcon;
    Color statusColor;

    // TODO : small status logic example, to be replaced with new one
    if (humidity != null && humidity! > 80) {
      statusText = 'Overwatered?';
      statusIcon = Icons.warning_amber_rounded;
      statusColor = Colors.orange;
    } else {
      statusText = 'Stable';
      statusIcon = Icons.check_circle;
      statusColor = Colors.green;
    }

    // Display variety or fallback if null/empty
    final String displayVariety =
    (varietyName != null && varietyName!.isNotEmpty)
        ? varietyName!
        : 'Unknown variety';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            spreadRadius: -4,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(0.08),
          ),
        ],
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header line
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: scheme.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.spa, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      displayVariety,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          _line(
            context,
            'Status',
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 16, color: statusColor),
                const SizedBox(width: 6),
                Flexible(child: Text(statusText, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
          _line(context, 'Soil moisture',
              Text(humidity == null ? '–' : '~${humidity!.toStringAsFixed(0)}%')),
          _line(context, 'Temp',
              Text(temperature == null ? '–' : '~${temperature!.toStringAsFixed(0)} °C')),
          _line(
            context,
            'Next watering',
            const Icon(Icons.calendar_today, size: 16),
            trailingText: '—', // TODO: calculate next watering date
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String label, Widget leading, {String? trailingText}) {
    final labelStyle = const TextStyle(fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: labelStyle, overflow: TextOverflow.ellipsis, softWrap: false),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                leading,
                if (trailingText != null)
                  Text(trailingText, overflow: TextOverflow.ellipsis, softWrap: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
