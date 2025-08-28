// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


// import '../../../core/domain/user.dart';
// import 'auth_repository.dart';
//
// /// Implémentation dev (mémoire) pour tester Login/Signup sans backend.
// class DevAuthService implements AuthService {
//   User? _current;
//
//   @override
//   Future<User> signIn({required String email, required String password}) async {
//     _current = User(id: 'uid-${email.hashCode}', username: email.split('@').first, email: email);
//     return _current!;
//   }
//
//   @override
//   Future<User> signUp({
//     required String email,
//     required String password,
//     required String username,
//   }) async {
//     _current = User(id: 'uid-${email.hashCode}', username: username, email: email);
//     return _current!;
//   }
//
//   @override
//   Future<void> signOut() async {
//     _current = null;
//   }
//
//   @override
//   Future<User?> currentUser() async => _current;
// }
