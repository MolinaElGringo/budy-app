// @author:     Sebastian Diaz
// Purpose:     Domain entity representing a plant owned by a user.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'dart:typed_data';

class Plant {
  final String id;
  final String name;
  final String? varietyId;
  final String? varietyName;
  final Uint8List? imageBytes;
  final String? buddyId;

  const Plant({
    required this.id,
    required this.name,
    this.varietyId,
    this.varietyName,
    this.imageBytes,
    this.buddyId,
  });

  Plant copyWith({
    String? id,
    String? name,
    String? varietyId,
    String? varietyName,
    Uint8List? imageBytes,
    String? buddyId,
  }) {
    return Plant(
      id: id ?? this.id,
      name: name ?? this.name,
      varietyId: varietyId ?? this.varietyId,
      varietyName: varietyName ?? this.varietyName,
      imageBytes: imageBytes ?? this.imageBytes,
      buddyId: buddyId ?? this.buddyId,
    );
  }

  @override
  String toString() =>
      'Plant(id: $id, name: $name, varietyId: $varietyId, varietyName: $varietyName, imageBytes: ${imageBytes?.lengthInBytes}, buddyId: $buddyId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Plant &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              name == other.name &&
              varietyId == other.varietyId &&
              varietyName == other.varietyName &&
              _bytesEq(imageBytes, other.imageBytes) &&
              buddyId == other.buddyId;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      (varietyId?.hashCode ?? 0) ^
      (varietyName?.hashCode ?? 0) ^
      (imageBytes == null ? 0 : imageBytes!.length) ^
      buddyId.hashCode;
}

// helper to compare the byte arrays
bool _bytesEq(Uint8List? a, Uint8List? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a.lengthInBytes != b.lengthInBytes) return false;
  for (var i = 0; i < a.lengthInBytes; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}