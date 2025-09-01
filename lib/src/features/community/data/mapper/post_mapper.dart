// @author:     Sebastian Diaz
// Purpose:     Map Community DTOs to Domain entities.
// Comments:    Produces a PostWithAuthor view model that holds domain Post+User
//              plus optional image data for the UI. Domain remains clean.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:typed_data';

import 'package:application/src/features/community/data/remote/dto/post_dto.dart';
import 'package:application/src/core/domain/entities/post.dart' as dom;
import 'package:application/src/core/domain/entities/user.dart' as dom_u;

/// Lightweight view model for the UI: domain entities + image payload.
class PostWithAuthor {
  final dom.Post post;        // domain Post
  final dom_u.User author;    // domain User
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
  /// Convert transport DTO to domain entities.
  PostWithAuthor toDomain() {
    final author = dom_u.User(
      id: int.tryParse(userId) ?? 0,
      username: username,
      email: '',                 // not provided by /community/posts
      picture: userPicture,
    );

    // Your domain Post has "name" (we map content -> name)
    final post = dom.Post(
      id: id,
      userId: userId,
      plantId: plantId ?? '',
      name: caption,
      image: null,               // UI uses imageBytes/imageUrl from this VM
      createdAt: createdAt,
    );

    return PostWithAuthor(
      post: post,
      author: author,
      imageBytes: imageBytes,
      imageUrl: imageUrl,
    );
  }
}
