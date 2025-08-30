// @author:     Sebastian Diaz
// Purpose:     Tiny HTTP client wrapper (no codegen). Centralizes base URL, headers, errors.
// Comments:
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Tiny HTTP wrapper.
// Base URL for Render: https://budy-dev.onrender.com

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({required String baseUrl, http.Client? client})
      : baseUrl = _normalizeBaseUrl(baseUrl),
        _client = client ?? http.Client(),
        _headers = {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        };

  final String baseUrl;                 // no trailing slash
  final http.Client _client;
  final Map<String, String> _headers;   // mutable headers

  // ---------- headers / auth ----------
  void setHeader(String key, String value) => _headers[key] = value;
  void removeHeader(String key) => _headers.remove(key);
  void setBearer(String token) => setHeader('Authorization', 'Bearer $token');
  void clearBearer() => _headers.remove('Authorization');

  // ---------- HTTP helpers ----------
  Future<List<dynamic>> getJsonList(String path, {Map<String, dynamic>? query}) async {
    final r = await _client.get(_u(path, query), headers: _headers);
    _ensureOk('GET', path, r);
    return _decodeList(path, r.body);
  }

  Future<Map<String, dynamic>> getJson(String path, {Map<String, dynamic>? query}) async {
    final r = await _client.get(_u(path, query), headers: _headers);
    _ensureOk('GET', path, r);
    return _decodeMap(path, r.body);
  }

  Future<Map<String, dynamic>> postJson(String path, Object? body) async {
    final r = await _client.post(_u(path), headers: _headers, body: json.encode(body));
    _ensureOk('POST', path, r);
    return _decodeMap(path, r.body);
  }

  Future<Map<String, dynamic>> putJson(String path, Object? body) async {
    final r = await _client.put(_u(path), headers: _headers, body: json.encode(body));
    _ensureOk('PUT', path, r);
    return _decodeMap(path, r.body);
  }

  Future<void> deleteJson(String path) async {
    final r = await _client.delete(_u(path), headers: _headers);
    _ensureOk('DELETE', path, r);
  }

  // ---------- internals ----------
  static String _normalizeBaseUrl(String u) {
    if (u.endsWith('/')) return u.substring(0, u.length - 1);
    return u;
  }

  Uri _u(String path, [Map<String, dynamic>? q]) {
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$p').replace(
      queryParameters: q?.map((k, v) => MapEntry(k, '$v')),
    );
  }

  void _ensureOk(String method, String path, http.Response r) {
    if (r.statusCode >= 200 && r.statusCode < 300) return;
    throw ApiException('$method $path failed (${r.statusCode})', body: r.body, status: r.statusCode);
  }

  List<dynamic> _decodeList(String path, String body) {
    try {
      final d = json.decode(body);
      if (d is List) return d;
      throw const FormatException('not a JSON list');
    } catch (e, s) {
      debugPrint('Decode list error from $path: $e\n$s');
      throw ApiException('Invalid JSON list from $path', body: body);
    }
  }

  Map<String, dynamic> _decodeMap(String path, String body) {
    if (body.isEmpty) return <String, dynamic>{};
    try {
      final d = json.decode(body);
      if (d is Map<String, dynamic>) return d;
      throw const FormatException('not a JSON object');
    } catch (e, s) {
      debugPrint('Decode map error from $path: $e\n$s');
      throw ApiException('Invalid JSON object from $path', body: body);
    }
  }
}

class ApiException implements Exception {
  ApiException(this.message, {this.body, this.status});
  final String message;
  final String? body;
  final int? status;

  @override
  String toString() => 'ApiException: $message${status != null ? ' [$status]' : ''}'
      '${body != null ? ' | $body' : ''}';
}