// @author:     Sebastian Diaz
// Purpose:     DTOs for Community posts list.
// Comments:    Matches Swagger list items; robust to URL/base64/placeholder.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

class PostDto {
  final String id;
  final String? title;

  // Author
  final String userId;
  final String username;
  final String? userPicture;

  // Content
  final String caption;

  // Image payload
  final Uint8List? imageBytes;
  final String? imageUrl;

  // Links / counters
  final String? plantId;
  final int likeCount;
  final int commentCount;

  /// Creation timestamp (nullable – no "now()" fallback)
  final DateTime? createdAt;

  const PostDto({
    required this.id,
    this.title,
    required this.userId,
    required this.username,
    required this.caption,
    this.userPicture,
    this.imageBytes,
    this.imageUrl,
    this.plantId,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
  });

  factory PostDto.fromJson(Map<String, dynamic> json) {
    // --- Author ---
    final user = (json['user'] is Map) ? (json['user'] as Map) : const {};
    final userId = '${user['id'] ?? ''}';
    final username = (user['name'] ?? user['username'] ?? '').toString();

    // profile_picture: can be "placeholder" | empty | null | URL | base64
    final pp = user['profile_picture']?.toString();
    final userPicture = (pp == null || pp.isEmpty || pp == 'placeholder') ? null : pp;

    // --- Title ---
    final rawTitle = json['title']?.toString();
    final title = (rawTitle != null && rawTitle.trim().isNotEmpty) ? rawTitle.trim() : null;

    // --- Caption ---
    final caption = (json['content'] ?? '').toString();

    // --- Timestamp (nullable, no fake "now") ---
    final ts = json['timestamp'];
    DateTime? createdAt;
    if (ts is String) {
      createdAt = DateTime.tryParse(ts);
    } else if (ts is num) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(ts.toInt(), isUtc: false);
    }

    // --- Image: URL OR data/base64 OR placeholder ---
    final rawImg = json['image']?.toString();
    Uint8List? bytes;
    String? url;
    if (rawImg != null && rawImg.isNotEmpty && rawImg != 'placeholder') {
      final s = rawImg.trim();
      if (s.startsWith('http://') || s.startsWith('https://')) {
        url = s;
      } else {
        final comma = s.indexOf(',');
        final hasHeader = comma >= 0 && s.substring(0, comma).contains('base64');
        final b64 = hasHeader ? s.substring(comma + 1) : s;
        try {
          bytes = base64Decode(b64);
        } catch (_) {
          bytes = null;
        }
      }
    }

    return PostDto(
      id: '${json['id']}',
      title: title,
      userId: userId,
      username: username,
      caption: caption,
      userPicture: userPicture,
      imageBytes: bytes,
      imageUrl: url,
      plantId: json['plant_id']?.toString(),
      likeCount: (json['likes'] as num?)?.toInt() ?? 0,
      commentCount: (json['comments'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
    );
  }
}
