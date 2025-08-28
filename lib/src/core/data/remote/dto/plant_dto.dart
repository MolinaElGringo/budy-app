// NOTE: Match these field names to your Swagger responses.
// @author:     Sebastian Diaz
// Purpose:     represents Plant DTOs for API communication.
// Comments:    -
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------
// Purpose: DTOs that match the Swagger responses
// -----------------------------------------------------------------------------------------

import '../../../network/json.dart';

class PlantListItemDto {
  final String id;
  final String userId;
  final String name;
  final String type;          // map -> varietyId
  final String? image;     // "image"
  final double? humidity;     // %
  final double? temperature;  // °C
  final String? buddyId;

  PlantListItemDto({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.image,
    this.humidity,
    this.temperature,
    this.buddyId,
  });

  factory PlantListItemDto.fromJson(Map<String, dynamic> json) {
    double? _d(Object? v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    return PlantListItemDto(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      type: (json['type'] ?? '') as String,
      imageUrl: (json['image_url'] ?? json['imageUrl']) as String?,
      humidity: asDouble(json['humidity']),
      temperature: asDouble(json['temperature']),
      buddyId: (json['buddy_id'] ?? json['buddyId']) as String?,
    );
  }
}

/// Detail DTO (for /plant/{plantId}); keeps history as raw arrays.
class PlantDetailDto {
  final PlantListItemDto head;
  final List<Map<String, dynamic>> humiditySeries;
  final List<Map<String, dynamic>> temperatureSeries;

  PlantDetailDto({
    required this.head,
    required this.humiditySeries,
    required this.temperatureSeries,
  });

  factory PlantDetailDto.fromJson(Map<String, dynamic> json) {
    final head = PlantListItemDto.fromJson(json);
    final hum = (json['humidity'] as List<dynamic>? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final tmp = (json['temperature'] as List<dynamic>? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return PlantDetailDto(
      head: head,
      humiditySeries: hum,
      temperatureSeries: tmp,
    );
  }
}
