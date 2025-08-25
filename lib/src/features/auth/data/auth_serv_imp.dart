// Default AuthService implementation. Currently unimplemented (to be replaced with real logic).

import 'auth_service.dart';
import '../domain/user.dart';

class AuthServiceImpl implements AuthService {
  User? _current;

  //TODO : implémenter avec Firebase Auth, REST API, etc.
  @override
  Future<User> signIn({required String email, required String password}) =>
      Future.error(UnsupportedError('AuthServiceImpl.signIn not implemented yet'));

  @override
  Future<User> signUp({required String email, required String password, required String username}) =>
      Future.error(UnsupportedError('AuthServiceImpl.signUp not implemented yet'));

  @override
  Future<void> signOut() =>
      Future.error(UnsupportedError('AuthServiceImpl.signOut not implemented yet'));

  @override
  Future<User?> currentUser() =>
      Future.error(UnsupportedError('AuthServiceImpl.currentUser not implemented yet'));
}
