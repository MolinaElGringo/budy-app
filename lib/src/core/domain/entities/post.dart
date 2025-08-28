// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Post lié à une plante et à son auteur.
class Post {
  final String id;
  final String userId;     // auteur
  final String plantId;    // la plante concernée (doit appartenir à userId)
  final String name;
  final String? image;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.userId,
    required this.plantId,
    required this.name,
    this.image,
    required this.createdAt,
  });
}
