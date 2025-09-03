// @author:     Sebastian Diaz
// Purpose:     Minimal user DTO (used in posts and comments).
// Comments:    Ensures id is always a String; accepts multiple backend variants.
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

class MiniUserDto {
  final String id;          // always String for consistency
  final String username;
  final String? picture;

  const MiniUserDto({
    required this.id,
    required this.username,
    this.picture,
  });

  factory MiniUserDto.fromJson(Map<String, dynamic> json) {
    // id can be number or string; normalize to String
    final rawId = json['id'] ?? json['userId'] ?? '';
    final id = '$rawId';

    // username variants
    final username = (json['username'] ??
        json['name'] ??
        json['display_name'] ??
        '')
        .toString()
        .trim();

    // picture variants
    final rp = (json['picture'] ??
        json['profile_picture'] ??
        json['avatar'] ??
        json['avatar_url'])
        ?.toString()
        .trim();

    // normalize placeholder/empty to null
    final picture = (rp == null || rp.isEmpty || rp == 'placeholder') ? null : rp;

    return MiniUserDto(id: id, username: username, picture: picture);
  }

  /// A placeholder user when backend returns null
  static const missing = MiniUserDto(id: '-', username: 'Missing user');
}
