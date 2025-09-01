

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class AuthRemoteDS {
  AuthRemoteDS(this._api);
  final ApiClient _api;

  /// /auth/login -> { token }
  Future<String> login({required String username, required String password}) async {
    final res = await _api.postJsonP('/auth/login', {
      'username': username, // <- api prefix + JWT
      'password': password,
    });
    return (res['token'] as String);
  }

  /// /auth/register
  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await _api.postJsonP('/auth/register', {
      'username': username,
      'email': email,
      'password': password,
      'profile_picture': null,
    });
  }

  /// /auth/me -> { user: {...} }
  Future<Map<String, dynamic>> me() async {
    final res = await _api.getJsonP('/auth/me');
    return (res['user'] as Map<String, dynamic>);
  }
}