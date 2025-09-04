// @author:     Sebastian Diaz
// Purpose:     represents a notifications for a user about a comment.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

class Notification {
  final String id;
  final String userId;
  final String commentId;
  final bool seen;

  const Notification({
    required this.id,
    required this.userId,
    required this.commentId,
    required this.seen,
  });
}
