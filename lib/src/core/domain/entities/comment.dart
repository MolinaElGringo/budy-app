// @author:     Sebastian Diaz
// Purpose:     represents a comment made by a user on a post, with optional threading support.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

class Comment {
  final String id;
  final String postId;
  final String userId;
  final String text;
  final String? parentCommentId;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.text,
    this.parentCommentId,
    required this.createdAt,
  });
}
