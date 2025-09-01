// @author:     Sebastian Diaz
// Purpose:     DTOs for Community posts.
// Comments:    Matches Swagger: { posts:[ { id, user:{id,name,profile_picture}, content, image, plant_id, timestamp } ] }.
//              Robust to numeric IDs. Handles image as base64/data URL OR http(s) URL.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

class PostDto {
  final String id;
  final String userId;
  final String username;          // Swagger: user.name
  final String? userPicture;      // Swagger: user.profile_picture (URL or null)
  final String caption;           // Swagger: content
  final Uint8List? imageBytes;    // decoded base64/data:
  final String? imageUrl;         // http(s) URL
  final String? plantId;          // Swagger: plant_id
  final int likeCount;            // not in Swagger (reserved)
  final int commentCount;         // not in Swagger (reserved)
  final DateTime createdAt;       // Swagger: timestamp (ISO-8601)

  const PostDto({
    required this.id,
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
    // --- Author mapping ---
    final user = (json['user'] is Map) ? (json['user'] as Map) : const {};
    final userId = '${user['id'] ?? ''}';
    final username = (user['name'] ?? '').toString();

    // profile_picture can be "placeholder", empty, null, or a URL
    final pp = user['profile_picture']?.toString();
    final userPicture = (pp == null || pp.isEmpty || pp == 'placeholder') ? null : pp;

    // --- Caption ---
    final caption = (json['content'] ?? '').toString();

    // --- Timestamp (ISO string or millis) ---
    final ts = json['timestamp'];
    final createdAt = ts is String
        ? (DateTime.tryParse(ts) ?? DateTime.now())
        : (ts is num
        ? DateTime.fromMillisecondsSinceEpoch(ts.toInt())
        : DateTime.now());

    // --- Image: http(s) URL OR data/base64 OR placeholder ---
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
