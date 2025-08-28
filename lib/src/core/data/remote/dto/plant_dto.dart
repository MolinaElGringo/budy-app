// NOTE: Match these field names to your Swagger responses.
// Adjust keys if your API differs.

// DTOs that match the Swagger fields you shared.

class PlantListItemDto {
  final String id;
  final String userId;
  final String name;
  final String type;          // map -> varietyId
  final String? imageUrl;     // "image_url"
  final double? humidity;     // %
  final double? temperature;  // °C
  final String? buddyId;

  PlantListItemDto({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.imageUrl,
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
      humidity: _d(json['humidity']),
      temperature: _d(json['temperature']),
      buddyId: json['buddy_id'] as String?,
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
        .cast<Map<String, dynamic>>();
    final tmp = (json['temperature'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return PlantDetailDto(
      head: head,
      humiditySeries: hum,
      temperatureSeries: tmp,
    );
  }
}
