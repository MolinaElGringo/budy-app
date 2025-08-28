// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Une plante appartient à un user, a une variété, et peut avoir un "buddy".
class Plant {
  final String id;
  final String userId;     // owner
  final String varietyId;
  final String name;
  final String? imageUrl;
  final String? buddyId;   // autre Plant optionnelle

  const Plant({
    required this.id,
    required this.userId,
    required this.varietyId,
    required this.name,
    this.imageUrl,
    this.buddyId,
  });
}
