// @author:     Sebastian Diaz
// Purpose:     Represents a user with id, email, password hash, and optional photo URL.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

class User {
  final int id;
  final String username;
  final String email;
  final String? picture;

  const User({
    required this.id,
    required this.username,
    required this.email,
    this.picture,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: (json['id'] as num).toInt(),
    username: json['username'] as String,
    email: (json['email'] as String?) ?? '',
    picture: json['picture'] as String?,
  );
}
