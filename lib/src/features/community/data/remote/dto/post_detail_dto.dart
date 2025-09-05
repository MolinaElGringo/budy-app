// @author:     Sebastian Diaz
// Purpose:     DTO for one community post with comments.
// Comments:    Normalizes ids to String; supports nullable user; parses images and timestamps.
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

import 'mini_user_dto.dart';
import 'comment_dto.dart';

class PostDetailDto {
  final String id;                // always String
  final String? title;
  final String content;
  final MiniUserDto? user;        // nullable if post author deleted
  final Uint8List? imageBytes;    // decoded base64/data:
  final String? imageUrl;         // http(s) URL
  final List<CommentDto> comments;
  final DateTime? createdAt;
  final String? plantId;     // optional plantId associated with the post

  const PostDetailDto({
    required this.id,
    required this.title,
    required this.content,
    required this.user,
    required this.imageBytes,
    required this.imageUrl,
    required this.comments,
    required this.createdAt,
    required this.plantId,
  });

  factory PostDetailDto.fromJson(Map<String, dynamic> json) {
    // ---- Image parsing: "image" | "image_url" | "imageUrl"
    Uint8List? bytes;
    String? url;
    final rawImg = (json['image'] ?? json['image_url'] ?? json['imageUrl'])?.toString();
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

    // ---- User (nullable)
    final rawUserAny = json['user'] ?? json['User'];
    final MiniUserDto? user = (rawUserAny is Map)
        ? MiniUserDto.fromJson(Map<String, dynamic>.from(rawUserAny))
        : null;

    // ---- Title (normalize blanks to null)
    final rawTitle = json['title']?.toString();
    final plantId = json['plant_id']?.toString();
    final title = (rawTitle != null && rawTitle.trim().isNotEmpty) ? rawTitle.trim() : null;

    // ---- Content
    final content = (json['content'] ??
        json['caption'] ??
        json['text'] ??
        json['message'] ??
        json['body'] ??
        '')
        .toString();

    // ---- Comments: "comments" | "Comments" | "items"
    final listAny = json['comments'] ?? json['Comments'] ?? json['items'];
    final commentsJson = (listAny is List) ? listAny : const <dynamic>[];
    final comments = commentsJson
        .map((e) => CommentDto.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(growable: false);

    // ---- Timestamp
    DateTime? createdAt;
    final t = json['timestamp'] ?? json['created_at'] ?? json['createdAt'] ?? json['date'];
    if (t is String) createdAt = DateTime.tryParse(t);
    if (t is num) createdAt = DateTime.fromMillisecondsSinceEpoch(t.toInt());

    return PostDetailDto(
      id: '${json['id']}',
      title: title,
      content: content,
      user: user,
      imageBytes: bytes,
      imageUrl: url,
      comments: comments,
      createdAt: createdAt,
      plantId: plantId,
    );
  }

  PostDetailDto copyWithComments(List<CommentDto> newComments) => PostDetailDto(
    id: id,
    title: title,
    content: content,
    user: user,
    imageBytes: imageBytes,
    imageUrl: imageUrl,
    comments: newComments,
    createdAt: createdAt,
    plantId: plantId,
  );
}
