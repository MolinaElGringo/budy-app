// @author:     Sebastian Diaz
// Purpose:     Small helpers to prepend the API prefix from AppConfig.
// Comments:    *P keep legacy behavior; *PQ now build query string manually (no ApiClient.query dep).
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';

extension PrefixedApi on ApiClient {
  // Build a prefixed path using AppConfig (handles String or Uri build()).
  String _p(String path) => AppConfig.i.build(path).toString();

  // Encode a query map into a safe query string and append to path.
  String _pQ(String path, Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return _p(path);
    final base = _p(path);
    final pairs = query.entries.map((e) {
      final k = Uri.encodeQueryComponent(e.key);
      final v = Uri.encodeQueryComponent('${e.value}');
      return '$k=$v';
    }).join('&');
    final sep = base.contains('?') ? '&' : '?';
    return '$base$sep$pairs';
  }

  // ---- Legacy helpers (unchanged) ----
  Future<List<dynamic>> getJsonListP(String path) => getJsonList(_p(path));
  Future<Map<String, dynamic>> getJsonP(String path) => getJson(_p(path));
  Future<Map<String, dynamic>> postJsonP(String path, Object? body) => postJson(_p(path), body);
  Future<Map<String, dynamic>> putJsonP(String path, Object? body) => putJson(_p(path), body);
  Future<void> deleteJsonP(String path) => deleteJson(_p(path));

  // ---- New helpers WITH query (no reliance on ApiClient's named 'query') ----
  Future<List<dynamic>> getJsonListPQ(String path, {Map<String, dynamic>? query}) =>
      getJsonList(_pQ(path, query));

  Future<Map<String, dynamic>> getJsonPQ(String path, {Map<String, dynamic>? query}) =>
      getJson(_pQ(path, query));

  Future<Map<String, dynamic>> postJsonPQ(String path, Object? body, {Map<String, dynamic>? query}) =>
      postJson(_pQ(path, query), body);

  Future<Map<String, dynamic>> putJsonPQ(String path, Object? body, {Map<String, dynamic>? query}) =>
      putJson(_pQ(path, query), body);

  Future<void> deleteJsonPQ(String path, {Map<String, dynamic>? query}) =>
      deleteJson(_pQ(path, query));
}
