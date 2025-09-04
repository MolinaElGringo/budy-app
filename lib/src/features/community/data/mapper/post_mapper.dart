// @author:     Sebastian Diaz
// Purpose:     Map Community DTOs to Domain entities.
// Comments:    Produces a PostWithAuthor VM (domain Post+User + image payload).
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:typed_data';

import 'package:application/src/core/domain/entities/post.dart' as dom_p;
import 'package:application/src/core/domain/entities/user.dart' as dom_u;
import 'package:application/src/features/community/data/remote/dto/post_dto.dart';

/// Lightweight view model for the UI: domain entities + image payload.
class PostWithAuthor {
  final dom_p.Post post;
  final dom_u.User author;
  final Uint8List? imageBytes;
  final String? imageUrl;

  const PostWithAuthor({
    required this.post,
    required this.author,
    this.imageBytes,
    this.imageUrl,
  });
}

extension PostDtoToDomain on PostDto {
  PostWithAuthor toDomain() {
    final author = dom_u.User(
      id: _asInt(userId),
      username: username,
      email: '',
      picture: userPicture,
    );

    final post = dom_p.Post(
      id: _asInt(id),
      // Take the DTO title if present, normalize blanks to null
      title: (title != null && title!.trim().isNotEmpty) ? title!.trim() : null,
      name: caption,                   // API "content" -> domain "name"
      user: author,
      image: null,                     // UI reads imageBytes/imageUrl from the VM
      timestamp: createdAt,
      comments: const [],
    );

    return PostWithAuthor(
      post: post,
      author: author,
      imageBytes: imageBytes,
      imageUrl: imageUrl,
    );
  }
}

// Defensive int parser (accepts int/num/string)
int _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}
