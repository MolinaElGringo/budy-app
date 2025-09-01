// @author:     Sebastian Diaz
// Purpose:     Post card UI using domain entities.
// Comments:    Shows author.username, post.name as content, exact timestamp; only "info" icon.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:typed_data';
import 'package:flutter/material.dart';

import 'package:application/src/features/community/data/mapper/post_mapper.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.item});
  final PostWithAuthor item; // domain Post + domain User (+ image payload)

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Avatar(url: item.author.picture),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.author.username.isEmpty ? 'Unknown' : item.author.username,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(_fmt(item.post.createdAt),
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),

            if (item.imageBytes != null || (item.imageUrl != null && item.imageUrl!.isNotEmpty))
              _PostImage(bytes: item.imageBytes, url: item.imageUrl),

            const SizedBox(height: 8),

            Row(children: const [Spacer(), Icon(Icons.info_outline, size: 22)]),

            const SizedBox(height: 8),

            if (item.post.name.isNotEmpty)
              Text(item.post.name, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  // Format "YYYY-MM-DD HH:mm" (no intl dependency).
  String _fmt(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.url});
  final String? url;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 18,
      backgroundImage: (url != null && url!.isNotEmpty) ? NetworkImage(url!) : null,
      child: (url == null || url!.isEmpty) ? const Icon(Icons.person, size: 18) : null,
    );
  }
}

class _PostImage extends StatelessWidget {
  const _PostImage({this.bytes, this.url});
  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget =
    (bytes != null) ? Image.memory(bytes!, fit: BoxFit.cover) : Image.network(url!, fit: BoxFit.cover);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
    );
  }
}
