// @author:     Sebastian Diaz
// Purpose:     Concrete AuthRepository wiring TokenStore + ApiClient + remote DS.
// Comments:    Aligns with providers; sets/clears Bearer; supports skipAuth for dev.
// Date:        30.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/auth/token_store.dart';
import 'package:application/src/core/domain/entities/user.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';
import 'package:application/src/features/auth/data/auth_remote_ds.dart';
import 'package:application/src/features/auth/domain/auth_service.dart';

class AuthRepository implements AuthService {
  AuthRepository(this._store, this._api) : _remote = AuthRemoteDS(_api);

  final TokenStore _store;
  final ApiClient _api;    // shared via provider
  final AuthRemoteDS _remote;

  Future<void> _ensureBearer() async {
    if (AppConfig.i.skipAuth) return;
    final t = await _store.read();
    if (t != null && t.isNotEmpty) _api.setBearer(t);
  }

  @override
  Future<User> signIn({required String identifier, required String password}) async {
    // backend expects 'username'
    final token = await _remote.login(username: identifier, password: password);
    await _store.save(token);
    _api.setBearer(token);

    final me = await _api.getJsonP('/auth/me');
    return User.fromJson(me['user'] as Map<String, dynamic>);
  }

  @override
  Future<User> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    await _remote.register(username: username, email: email, password: password);

    // auto-login
    final token = await _remote.login(username: username, password: password);
    await _store.save(token);
    _api.setBearer(token);

    final me = await _api.getJsonP('/auth/me');
    return User.fromJson(me['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> signOut() async {
    await _store.clear();
    _api.clearBearer();
  }

  @override
  Future<User?> currentUser() async {
    if (AppConfig.i.skipAuth) {
      return const User(id: 0, username: 'dev', email: '');
    }
    await _ensureBearer();
    final token = await _store.read();
    if (token == null || token.isEmpty) return null;

    try {
      final me = await _api.getJsonP('/auth/me');
      return User.fromJson(me['user'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
