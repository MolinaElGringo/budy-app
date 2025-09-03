// @author:     Sebastian Diaz
// Purpose:     represents a post related to a plant and its author.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'dart:ui';

import 'package:application/src/core/domain/entities/comment.dart';
import 'package:application/src/core/domain/entities/user.dart';

class Post {
  final int id;
  final String? title;         // detail has optional "title"
  final String name;           // text content (API: "content"/"caption")
  final String? image;         // http(s) or base64; null if placeholder
  final User user;
  final DateTime? timestamp;   // list response only
  final List<Comment> comments;

  const Post({
    required this.id,
    required this.name,
    required this.user,
    this.title,
    this.image,
    this.timestamp,
    this.comments = const [],
  });

  Post copyWith({
    int? id,
    String? title,
    String? name,
    String? image,
    User? user,
    DateTime? timestamp,
    List<Comment>? comments,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      name: name ?? this.name,
      image: image ?? this.image,
      user: user ?? this.user,
      timestamp: timestamp ?? this.timestamp,
      comments: comments ?? this.comments,
    );
  }
}
