// @author:     Sebastian Diaz
// Purpose:     Small helpers to prepend the API prefix from AppConfig.
// Comments:    Use *P methods to auto-prefix paths.
// Date:        30.08.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';

extension PrefixedApi on ApiClient {
  String _p(String path) => AppConfig.i.build(path);

  Future<List<dynamic>> getJsonListP(String path) => getJsonList(_p(path));
  Future<Map<String, dynamic>> getJsonP(String path) => getJson(_p(path));
  Future<Map<String, dynamic>> postJsonP(String path, Object? body) => postJson(_p(path), body);
  Future<Map<String, dynamic>> putJsonP(String path, Object? body) => putJson(_p(path), body);
  Future<void> deleteJsonP(String path) => deleteJson(_p(path));
}
