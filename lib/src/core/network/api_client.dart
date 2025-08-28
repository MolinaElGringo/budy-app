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
  ApiClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _u(String path, [Map<String, dynamic>? q]) =>
      Uri.parse('$baseUrl$path').replace(
        queryParameters: q?.map((k, v) => MapEntry(k, '$v')),
      );

  Map<String, String> get _headers => const {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Future<List<dynamic>> getJsonList(String path) async {
    final r = await _client.get(_u(path), headers: _headers);
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw ApiException('GET $path failed (${r.statusCode})', body: r.body);
    }
    try {
      return json.decode(r.body) as List<dynamic>;
    } catch (e, s) {
      debugPrint('Decode list error: $e\n$s');
      throw ApiException('Invalid JSON list from $path');
    }
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final r = await _client.get(_u(path), headers: _headers);
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw ApiException('GET $path failed (${r.statusCode})', body: r.body);
    }
    try {
      return json.decode(r.body) as Map<String, dynamic>;
    } catch (e, s) {
      debugPrint('Decode map error: $e\n$s');
      throw ApiException('Invalid JSON object from $path');
    }
  }
}

class ApiException implements Exception {
  ApiException(this.message, {this.body});
  final String message;
  final String? body;
  @override
  String toString() => 'ApiException: $message${body != null ? ' | $body' : ''}';
}
