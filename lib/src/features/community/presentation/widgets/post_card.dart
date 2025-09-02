// @author:     Sebastian Diaz
// Purpose:     Post card UI using domain entities.
// Comments:    Shows optional title above the content; opens detail sheet.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../data/mapper/post_mapper.dart';
import 'post_detail_sheet.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.item});
  final PostWithAuthor item;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: () => showPostDetail(context, item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: avatar + username + timestamp
              Row(
                children: [
                  _Avatar(src: item.author.picture),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.author.username.isEmpty ? 'Unknown' : item.author.username,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(_fmt(item.post.timestamp),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),

              const SizedBox(height: 12),

              // Image (URL or bytes) with Hero if present
              if (item.imageBytes != null ||
                  (item.imageUrl != null && item.imageUrl!.isNotEmpty))
                Hero(
                  tag: 'post-image-${item.post.id}',
                  child: _PostImage(bytes: item.imageBytes, url: item.imageUrl),
                ),

              // Espace plus court avant le titre
              const SizedBox(height: 8),

              // Titre si présent
              if ((item.post.title ?? '').isNotEmpty) ...[
                Text(item.post.title!, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
              ],

              // Caption/content
              if (item.post.name.isNotEmpty)
                Text(item.post.name, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime? dt) {
    if (dt == null) return '';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.src});
  final String? src;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      backgroundImage: _providerFromBase64OrUrl(src),
      child: (src == null || src!.isEmpty) ? const Icon(Icons.person, size: 18) : null,
    );
  }
}

ImageProvider? _providerFromBase64OrUrl(String? src) {
  if (src == null || src.isEmpty) return null;
  final s = src.trim();
  if (s.startsWith('http://') || s.startsWith('https://')) {
    return NetworkImage(s);
  }
  try {
    final comma = s.indexOf(',');
    final hasHeader = comma >= 0 && s.substring(0, comma).contains('base64');
    final b64 = hasHeader ? s.substring(comma + 1) : s;
    final bytes = base64Decode(b64);
    return MemoryImage(bytes);
  } catch (_) {
    return null;
  }
}

class _PostImage extends StatelessWidget {
  const _PostImage({this.bytes, this.url});
  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = (bytes != null)
        ? Image.memory(
      bytes!,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const _ImageFallback(),
    )
        : Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const _ImageFallback(),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceVariant,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, size: 28),
    );
  }
}