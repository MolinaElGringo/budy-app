// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Commentaire d’un post. Peut être une réponse (parentCommentId nullable).
class Comment {
  final String id;
  final String postId;
  final String userId;             // auteur
  final String text;
  final String? parentCommentId;   // 0..1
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
