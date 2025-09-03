// @author:     Sebastian Diaz
// Purpose:     Card for a comment notification.
// Comments:    Displays post info on top, comment bubble below, and action buttons.
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class MessageTile extends StatelessWidget {
  const MessageTile({
    super.key,
    required this.id,
    required this.seen,
    required this.postTitle,
    required this.postCreator,
    required this.date,
    required this.commenterName,
    required this.commenterPicture,
    required this.commentText,
    this.onSeen,
    this.onDelete,
    this.onOpen,
  });

  final int id;
  final bool seen;
  final String postTitle;
  final String postCreator;
  final DateTime? date;
  final String commenterName;
  final String? commenterPicture;
  final String commentText;
  final VoidCallback? onSeen;
  final VoidCallback? onDelete;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    final dateStr = (date != null)
        ? "${date!.year}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}"
        : '';

    return Card(
      color: seen ? c.surface : c.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Post title: $postTitle", style: t.titleMedium),
            Text("Post made by $postCreator", style: t.bodySmall),
            if (dateStr.isNotEmpty)
              Text("Date: $dateStr", style: t.bodySmall),
            const Divider(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _avatar(commenterName, commenterPicture),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        commenterName.isEmpty ? "Unknown user" : commenterName,
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text("Comment: $commentText", style: t.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onSeen,
                  icon: Icon(
                    seen ? Icons.check_box : Icons.check_box_outline_blank,
                  ),
                  label: Text(seen ? "Unsee" : "Seen"),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete),
                  label: const Text("Delete"),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text("Open"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _avatar(String name, String? picture) {
    Widget initials() => CircleAvatar(child: Text(_initials(name)));

    if (picture == null || picture.trim().isEmpty) return initials();
    final src = picture.trim();

    if (src.toLowerCase() == 'placeholder' || src.toLowerCase() == 'null') {
      return initials();
    }

    if (src.startsWith('http://') || src.startsWith('https://')) {
      return CircleAvatar(backgroundImage: NetworkImage(src));
    }

    if (src.startsWith('data:')) {
      try {
        final comma = src.indexOf(',');
        final b64 = comma >= 0 ? src.substring(comma + 1) : src;
        return CircleAvatar(backgroundImage: MemoryImage(base64Decode(b64)));
      } catch (_) {
        return initials();
      }
    }

    final base64Regex = RegExp(r'^[A-Za-z0-9+/=]+$');
    if (src.length > 100 && src.length % 4 == 0 && base64Regex.hasMatch(src)) {
      try {
        Uint8List bytes = base64Decode(src);
        return CircleAvatar(backgroundImage: MemoryImage(bytes));
      } catch (_) {
        return initials();
      }
    }

    return initials();
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';

    final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final chars = parts.first.characters;
      return chars.isEmpty ? '?' : chars.first.toUpperCase();
    }

    final firstChars = parts.first.characters;
    final lastChars = parts.last.characters;
    final first = firstChars.isEmpty ? '' : firstChars.first;
    final last = lastChars.isEmpty ? '' : lastChars.first;
    final combined = (first + last).isEmpty ? '?' : (first + last).toUpperCase();
    return combined;
  }
}
