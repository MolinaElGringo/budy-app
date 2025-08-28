// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Notification d’un commentaire (ou autre) adressée à un user.
class Notification {
  final String id;
  final String userId;       // destinataire
  final String commentId;    // source de la notif
  final bool seen;

  const Notification({
    required this.id,
    required this.userId,
    required this.commentId,
    required this.seen,
  });
}
