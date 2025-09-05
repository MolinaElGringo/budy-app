// @author:     Sebastian Diaz
// Purpose:     represents Plant DTOs for API communication.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: DTOs that match the Swagger responses
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

class PlantListItemDto {
  /// Server ID (normalized to String even if backend returns int)
  final String id;

  /// Plant display name
  final String name;

  /// Related variety ID (normalized to String)
  final String? varietyId;

  /// Related variety name
  final String? varietyName;

  /// Raw image bytes decoded from base64
  final Uint8List? imageBytes;

  /// Latest humidity value (if present in current.values)
  final double? humidity;

  /// Latest temperature value (if present in current.values)
  final double? temperature;

  /// Buddy identifier (normalized to String)
  final String? buddyId;

  /// User ID (normalized to String)
  /// Note: This field is not populated in the current implementation
  final int user_id;

  PlantListItemDto({
    required this.id,
    required this.name,
    this.varietyId,
    this.varietyName,
    this.imageBytes,
    this.humidity,
    this.temperature,
    this.buddyId,
    required this.user_id,
  });

  /// Build from server JSON with robust type conversions.
  factory PlantListItemDto.fromJson(Map<String, dynamic> json) {
    Uint8List? _decodeBytes(Object? v) {
      if (v is! String || v.isEmpty) return null;
      final s = v.trim();

      // Accept both plain base64 and data URLs like "data:image/png;base64,....."
      final commaIdx = s.indexOf(',');
      final hasHeader = commaIdx >= 0 && s.substring(0, commaIdx).contains('base64');
      final b64 = hasHeader ? s.substring(commaIdx + 1) : s;

      try {
        return base64Decode(b64);
      } catch (_) {
        return null; // fail safely if malformed
      }
    }

    double? _extractValue(String metricType) {
      final values = (json['current'] is Map)
          ? (((json['current'] as Map)['values']) as List?) ?? const []
          : const [];

      for (final entry in values) {
        if (entry is! Map) continue;
        final metric = entry['metric'];
        if (metric is Map && metric['metric_type'] == metricType) {
          final n = entry['value'];
          if (n is num) return n.toDouble();
        }
      }
      return null;
    }

    // Normalize IDs to String (API may return int)
    final id = '${json['id']}';

    final varietyMap = json['variety'];
    final varietyId = (varietyMap is Map && varietyMap['id'] != null)
        ? '${varietyMap['id']}'
        : null;
    final varietyName = (varietyMap is Map && varietyMap['name'] != null)
        ? varietyMap['name'].toString()
        : null;

    return PlantListItemDto(
      id: id,
      name: (json['name'] ?? '').toString(),
      varietyId: varietyId,
      varietyName: varietyName,
      imageBytes: _decodeBytes(json['image']),
      humidity: _extractValue('humidity'),
      temperature: _extractValue('temperature'),
      buddyId: json['buddy_id']?.toString(),
      user_id: (json['user_id'] is int) ? json['user_id'] as int : 0,
    );
  }
}

/// Detail DTO (for /plant/{id}); keeps statistics & alarms.
class PlantDetailDto {
  /// Header info (same structure as list item)
  final PlantListItemDto head;

  /// Statistics array as returned by the API (kept raw)
  final List<Map<String, dynamic>> statistics;

  /// Alarms as returned by the API (kept raw)
  final List<Map<String, dynamic>> alarms;

  PlantDetailDto({
    required this.head,
    required this.statistics,
    required this.alarms,
  });

  factory PlantDetailDto.fromJson(Map<String, dynamic> json) {
    final head = PlantListItemDto.fromJson(json);

    final statsRaw = json['statistics'];
    final statistics = (statsRaw is List)
        ? statsRaw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList()
        : <Map<String, dynamic>>[];

    final alarmsRaw = json['alarms'];
    final alarms = (alarmsRaw is List)
        ? alarmsRaw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList()
        : <Map<String, dynamic>>[];

    return PlantDetailDto(
      head: head,
      statistics: statistics,
      alarms: alarms,
    );
  }
}
