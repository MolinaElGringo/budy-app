// @author:     Sebastian Diaz
// Purpose:     DTO for one community post with comments.
// Comments:    Matches Swagger; image can be URL, base64, or "placeholder".
//              Adds createdAt (timestamp) for detail header.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

import 'mini_user_dto.dart';
import 'comment_dto.dart';

class PostDetailDto {
  final String id;
  final String? title;
  final String content;
  final MiniUserDto user;
  final Uint8List? imageBytes;  // decoded base64/data:
  final String? imageUrl;       // http(s) URL
  final List<CommentDto> comments;
  final DateTime? createdAt;    // <-- added

  const PostDetailDto({
    required this.id,
    required this.title,
    required this.content,
    required this.user,
    required this.imageBytes,
    required this.imageUrl,
    required this.comments,
    required this.createdAt,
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
        // accept "data:image/png;base64,...." or plain base64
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

    // ---- User: "user" | "User"
    final rawUserAny = json['user'] ?? json['User'] ?? const {};
    final rawUser = (rawUserAny is Map)
        ? Map<String, dynamic>.from(rawUserAny as Map)
        : <String, dynamic>{};

    // ---- Title (normalize blanks to null)
    final rawTitle = json['title']?.toString();
    final title = (rawTitle != null && rawTitle.trim().isNotEmpty) ? rawTitle.trim() : null;

    // ---- Content: prefer "content", fallback to "caption" | "text" | "message" | "body"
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

    // ---- Timestamp (createdAt) for detail header
    DateTime? createdAt;
    final t = json['timestamp'] ?? json['created_at'] ?? json['createdAt'] ?? json['date'];
    if (t is String) createdAt = DateTime.tryParse(t);
    if (t is num) createdAt = DateTime.fromMillisecondsSinceEpoch(t.toInt());

    return PostDetailDto(
      id: '${json['id']}',
      title: title,
      content: content,
      user: MiniUserDto.fromJson(rawUser),
      imageBytes: bytes,
      imageUrl: url,
      comments: comments,
      createdAt: createdAt,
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
  );
}
