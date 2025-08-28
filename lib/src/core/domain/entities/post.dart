// @author:     Sebastian Diaz
// Purpose:     represents a post related to a plant and its author.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

class Post {
  final String id;
  final String userId;
  final String plantId;
  final String name;
  final String? imageUrl;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.userId,
    required this.plantId,
    required this.name,
    this.imageUrl,
    required this.createdAt,
  });
}
