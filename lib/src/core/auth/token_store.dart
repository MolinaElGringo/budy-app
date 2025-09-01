// @author:     Sebastian Diaz
// Purpose:     Implements a token store using SharedPreferences.
// Comments:
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:shared_preferences/shared_preferences.dart';

abstract class TokenStore {
  Future<void> save(String token);
  Future<String?> read();
  Future<void> clear();
}

class TokenStorePrefs implements TokenStore {
  static const _k = 'auth_token';

  @override
  Future<void> save(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_k, token);
  }

  @override
  Future<String?> read() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_k);
  }

  @override
  Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_k);
  }
}
