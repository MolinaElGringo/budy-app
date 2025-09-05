// @author:     Sebastian Diaz
// Purpose:     Card for an alert incident.
// Comments:    Card background color depends on severity (red/orange/green).
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';

class IncidentTile extends StatelessWidget {
  const IncidentTile({
    super.key,
    required this.id,
    required this.seen,
    required this.alarmName,
    required this.severity,
    required this.date,
    required this.plantName,
    this.onSeen,
    this.onDelete,
    this.onOpen,
  });

  final int id;
  final bool seen;
  final String alarmName;
  final String severity;
  final DateTime? date;
  final String plantName;
  final VoidCallback? onSeen;
  final VoidCallback? onDelete;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final colors = _severityColors(severity);

    final dateStr = (date != null)
        ? "${date!.year}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}"
        : '';

    return Card(
      color: colors.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Alarm name: $alarmName",
                style: t.titleMedium?.copyWith(color: colors.fg)),
            Text("Severity: ${severity.toUpperCase()}",
                style: t.bodySmall?.copyWith(color: colors.fg)),
            if (dateStr.isNotEmpty)
              Text("Date: $dateStr", style: t.bodySmall?.copyWith(color: colors.fg)),
            const Divider(),
            Text("Plant name: $plantName",
                style: t.bodyMedium?.copyWith(color: colors.fg)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onSeen,
                  icon: Icon(
                    seen
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    color: colors.fg,
                  ),
                  label: Text(seen ? "Unsee" : "Seen"),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete, color: colors.fg),
                  label: const Text("Delete"),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onOpen,
                  icon: Icon(Icons.open_in_new, color: colors.fg),
                  label: const Text("Open"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _Colors _severityColors(String sev) {
    switch (sev.toLowerCase()) {
      case 'high':
        return _Colors(
          bg: Colors.red.shade100,
          border: Colors.red,
          fg: Colors.red.shade900,
        );
      case 'medium':
        return _Colors(
          bg: Colors.orange.shade100,
          border: Colors.orange,
          fg: Colors.orange.shade900,
        );
      case 'low':
        return _Colors(
          bg: Colors.green.shade100,
          border: Colors.green,
          fg: Colors.green.shade900,
        );
      default:
        return _Colors(
          bg: Colors.grey.shade200,
          border: Colors.grey,
          fg: Colors.black87,
        );
    }
  }
}

class _Colors {
  final Color bg, border, fg;
  const _Colors({required this.bg, required this.border, required this.fg});
}
