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
  final String id;
  final String name;
  final String? varietyId;
  final String? varietyName;
  final Uint8List? imageBytes;
  final double? humidity;
  final double? temperature;
  final String? buddyId;

  PlantListItemDto({
    required this.id,
    required this.name,
    this.varietyId,
    this.varietyName,
    this.imageBytes,
    this.humidity,
    this.temperature,
    this.buddyId,
  });

  factory PlantListItemDto.fromJson(Map<String, dynamic> json) {
    Uint8List? _bytes(Object? v) {
      if (v is String) {
        try {
          return base64Decode(v);
        } catch (_) {}
      }
      return null;
    }

    double? _extractValue(String type) {
      final values = (json['current']?['values'] as List?) ?? [];
      for (final v in values) {
        final metric = v['metric'] as Map?;
        if (metric?['metric_type'] == type) {
          return (v['value'] as num?)?.toDouble();
        }
      }
      return null;
    }

    return PlantListItemDto(
      id: json['id'] as String,
      name: json['name'] as String,
      varietyId: json['variety']?['id'] as String?,
      varietyName: json['variety']?['name'] as String?,
      imageBytes: _bytes(json['image']),
      humidity: _extractValue('humidity'),
      temperature: _extractValue('temperature'),
      buddyId: json['buddy_id'] as String?,
    );
  }
}

/// Detail DTO (for /plant/{id}); keeps statistics & alarms.
class PlantDetailDto {
  final PlantListItemDto head;
  final List<Map<String, dynamic>> statistics;
  final List<Map<String, dynamic>> activeAlarms;

  PlantDetailDto({
    required this.head,
    required this.statistics,
    required this.activeAlarms,
  });

  factory PlantDetailDto.fromJson(Map<String, dynamic> json) {
    final head = PlantListItemDto.fromJson(json);
    final stats = (json['statistics'] as List<dynamic>? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final alarms = (json['active_alarms'] as List<dynamic>? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return PlantDetailDto(
      head: head,
      statistics: stats,
      activeAlarms: alarms,
    );
  }
}
