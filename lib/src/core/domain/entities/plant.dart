// @author:     Sebastian Diaz
// Purpose:     Domain entity representing a plant owned by a user.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'dart:typed_data';

class Plant {
  final String id;
  final String userId;     // owner
  final String varietyId;  // from API "type" (string for now)
  final String name;
  final Uint8List? imageBytes; // <- bytes instead of URL/Image
  final String? buddyId;

  const Plant({
    required this.id,
    required this.userId,
    required this.varietyId,
    required this.name,
    this.imageBytes,
    this.buddyId,
  });

  Plant copyWith({
    String? id,
    String? userId,
    String? varietyId,
    String? name,
    Uint8List? imageBytes,
    String? buddyId,
  }) {
    return Plant(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      varietyId: varietyId ?? this.varietyId,
      name: name ?? this.name,
      imageBytes: imageBytes ?? this.imageBytes,
      buddyId: buddyId ?? this.buddyId,
    );
  }

  @override
  String toString() =>
      'Plant(id: $id, userId: $userId, varietyId: $varietyId, name: $name, imageBytes: ${imageBytes?.lengthInBytes}, buddyId: $buddyId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Plant &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              userId == other.userId &&
              varietyId == other.varietyId &&
              name == other.name &&
              _bytesEq(imageBytes, other.imageBytes) &&
              buddyId == other.buddyId;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      varietyId.hashCode ^
      name.hashCode ^
      (imageBytes == null ? 0 : imageBytes!.length) ^
      buddyId.hashCode;
}

// petite aide pour comparer les bytes sans casser l'égalité
bool _bytesEq(Uint8List? a, Uint8List? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a.lengthInBytes != b.lengthInBytes) return false;
  for (var i = 0; i < a.lengthInBytes; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
