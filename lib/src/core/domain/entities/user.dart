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
