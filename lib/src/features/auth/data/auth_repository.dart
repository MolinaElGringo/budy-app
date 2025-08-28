// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


// AuthService interface. Defines the authentication contract for the application.

import '../../../core/domain/entities/user.dart';

abstract class AuthService {
  Future<User> signIn({
    required String email,
    required String password,
  });

  Future<User> signUp({
    required String email,
    required String password,
    required String username,
  });

  Future<void> signOut();

  Future<User?> currentUser();
}