// @author:     Sebastian Diaz
// Purpose:     Minimal user DTO (detail/comments).
// Comments:    Accepts both "username|name" and "picture|profile_picture" (also avatar[_url]).
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

class MiniUserDto {
  final String id;
  final String username;
  final String? picture;

  const MiniUserDto({
    required this.id,
    required this.username,
    this.picture,
  });

  factory MiniUserDto.fromJson(Map<String, dynamic> json) {
    // id can be num or string; sometimes "userId"
    final rawId = json['id'] ?? json['userId'] ?? '';
    final id = '$rawId';

    // username may come as "username" or "name" or "display_name"
    final username = (json['username'] ?? json['name'] ?? json['display_name'] ?? '')
        .toString()
        .trim();

    // picture variants: "picture" | "profile_picture" | "avatar" | "avatar_url"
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
}
