// @author:     Sebastian Diaz
// Purpose:     Defines the interface for authentication services.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/user.dart';

abstract class AuthService {
  /// classic login, returns user + saves token.
  Future<User> signIn({required String identifier, required String password});

  /// classic sign up, returns user + saves token.
  Future<User> signUp({
    required String username,
    required String email,
    required String password,
  });

  /// Sign out, clears token.
  Future<void> signOut();

  /// Returns the current user if logged in, null otherwise.
  Future<User?> currentUser();
}
