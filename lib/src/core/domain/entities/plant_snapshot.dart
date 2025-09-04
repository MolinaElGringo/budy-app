// @author:     Sebastian Diaz
// Purpose:     Lightweight current readings associated to a plant.
// Comments:    Separate from Plant to keep the domain entity stable.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

class PlantSnapshot {
  final double? humidity;     // %
  final double? temperature;  // °C

  const PlantSnapshot({this.humidity, this.temperature});

  PlantSnapshot copyWith({
    double? humidity,
    double? temperature,
  }) {
    return PlantSnapshot(
      humidity: humidity ?? this.humidity,
      temperature: temperature ?? this.temperature,
    );
  }

  @override
  String toString() =>
      'PlantSnapshot(humidity: $humidity, temperature: $temperature)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is PlantSnapshot &&
              runtimeType == other.runtimeType &&
              humidity == other.humidity &&
              temperature == other.temperature;

  @override
  int get hashCode => humidity.hashCode ^ temperature.hashCode;
}
