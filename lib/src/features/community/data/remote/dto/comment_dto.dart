// @author:     Sebastian Diaz
// Purpose:     Comment DTO for community post details (with reply support).
// Comments:    Accepts both "user/User", content under "content|text|message|body",
//              timestamp under "timestamp|created_at|createdAt|date", and reply as "response_id|response|parent|reply_to".
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'mini_user_dto.dart';

class CommentDto {
  final String id;
  final String content;
  final MiniUserDto user;
  final DateTime? createdAt;
  final String? responseId; // parent comment id (reply threading)

  const CommentDto({
    required this.id,
    required this.content,
    required this.user,
    this.createdAt,
    this.responseId,
  });

  factory CommentDto.fromJson(Map<String, dynamic> json) {
    // ---- User
    final rawUserAny = json['user'] ?? json['User'] ?? const {};
    final rawUser = (rawUserAny is Map)
        ? Map<String, dynamic>.from(rawUserAny)
        : <String, dynamic>{};

    // ---- Content
    final content = (json['content'] ??
        json['text'] ??
        json['message'] ??
        json['body'] ??
        '')
        .toString();

    // ---- Timestamp
    DateTime? ts;
    final t = json['timestamp'] ?? json['created_at'] ?? json['createdAt'] ?? json['date'];
    if (t is String) ts = DateTime.tryParse(t);
    if (t is num) ts = DateTime.fromMillisecondsSinceEpoch(t.toInt());

    // ---- Reply / parent
    final parent = json['response_id'] ?? json['response'] ?? json['parent'] ?? json['reply_to'];
    final responseId = parent?.toString();

    return CommentDto(
      id: '${json['id']}',
      content: content,
      user: MiniUserDto.fromJson(rawUser),
      createdAt: ts,
      responseId: responseId,
    );
  }
}
