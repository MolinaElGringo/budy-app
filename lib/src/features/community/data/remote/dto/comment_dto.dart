// @author:     Sebastian Diaz
// Purpose:     Comment DTO for community post details.
// Comments:    Accepts both "user/User" and content under "content|text|message|body".
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'mini_user_dto.dart';

class CommentDto {
  final String id;
  final String content;
  final MiniUserDto user;
  final DateTime? createdAt;

  const CommentDto({
    required this.id,
    required this.content,
    required this.user,
    this.createdAt,
  });

  factory CommentDto.fromJson(Map<String, dynamic> json) {
    final rawUserAny = json['user'] ?? json['User'] ?? const {};
    final rawUser = (rawUserAny is Map)
        ? Map<String, dynamic>.from(rawUserAny)
        : <String, dynamic>{};

    final content = (json['content'] ??
        json['text'] ??
        json['message'] ??
        json['body'] ??
        '')
        .toString();

    DateTime? ts;
    final t = json['timestamp'] ?? json['created_at'] ?? json['createdAt'] ?? json['date'];
    if (t is String) ts = DateTime.tryParse(t);
    if (t is num) ts = DateTime.fromMillisecondsSinceEpoch(t.toInt());

    return CommentDto(
      id: '${json['id']}',
      content: content,
      user: MiniUserDto.fromJson(rawUser),
      createdAt: ts,
    );
  }
}