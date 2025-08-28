// @author:     Sebastian Diaz
// Purpose:     Domain entity representing a plant owned by a user.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

class Plant {
  final String id;
  final String userId;    // owner
  final String varietyId; // e.g. "aloe-vera" (maps from API "type")
  final String name;
  final String? imageUrl; // may be null => UI shows placeholder
  final String? buddyId;  // optional link to another Plant

  const Plant({
    required this.id,
    required this.userId,
    required this.varietyId,
    required this.name,
    this.imageUrl,
    this.buddyId,
  });

  Plant copyWith({
    String? id,
    String? userId,
    String? varietyId,
    String? name,
    String? imageUrl,
    String? buddyId,
  }) {
    return Plant(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      varietyId: varietyId ?? this.varietyId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      buddyId: buddyId ?? this.buddyId,
    );
  }

  @override
  String toString() =>
      'Plant(id: $id, userId: $userId, varietyId: $varietyId, name: $name, imageUrl: $imageUrl, buddyId: $buddyId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Plant &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              userId == other.userId &&
              varietyId == other.varietyId &&
              name == other.name &&
              imageUrl == other.imageUrl &&
              buddyId == other.buddyId;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      varietyId.hashCode ^
      name.hashCode ^
      imageUrl.hashCode ^
      buddyId.hashCode;
}
