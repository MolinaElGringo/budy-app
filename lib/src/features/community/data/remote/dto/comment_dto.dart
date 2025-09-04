// @author:     Sebastian Diaz
// Purpose:     Comment DTO for community post details.
// Comments:    Supports deleted flag, nullable user, and reply threading.
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'mini_user_dto.dart';

class CommentDto {
  final String id;              // always string (safe for UI)
  final String content;
  final MiniUserDto? user;      // nullable if author deleted
  final DateTime? createdAt;    // timestamp
  final String? responseId;     // parent comment id (if reply)
  final bool deleted;           // true if comment is soft-deleted

  const CommentDto({
    required this.id,
    required this.content,
    required this.user,
    this.createdAt,
    this.responseId,
    this.deleted = false,
  });

  factory CommentDto.fromJson(Map<String, dynamic> json) {
    // ---- user (nullable)
    final rawUserAny = json['user'] ?? json['User'];
    final MiniUserDto? user = (rawUserAny is Map)
        ? MiniUserDto.fromJson(Map<String, dynamic>.from(rawUserAny))
        : null;

    // ---- content
    final content = (json['content'] ??
        json['text'] ??
        json['message'] ??
        json['body'] ??
        '')
        .toString();

    // ---- timestamp
    DateTime? ts;
    final t = json['timestamp'] ?? json['created_at'] ?? json['createdAt'] ?? json['date'];
    if (t is String) ts = DateTime.tryParse(t);
    if (t is num) ts = DateTime.fromMillisecondsSinceEpoch(t.toInt());

    // ---- parent (reply target)
    final parent = json['response_id'] ??
        json['response'] ??
        json['parent'] ??
        json['reply_to'];

    return CommentDto(
      id: '${json['id']}',
      content: content,
      user: user,
      createdAt: ts,
      responseId: parent?.toString(),
      deleted: json['deleted'] == true,
    );
  }
}
