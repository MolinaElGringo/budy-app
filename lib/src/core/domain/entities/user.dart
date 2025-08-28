// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


class User {
  final String id;
  final String email;
  final String passwordHash;
  final String? photoUrl;

  const User({
    required this.id,
    required this.email,
    required this.passwordHash,
    this.photoUrl,
  });
}
