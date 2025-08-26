enum PlantHealth { healthy, overwatered, dry, stable }

class BudySummary {
  final String id;
  final String name;
  final String imageUrl; // peut être un asset ou network
  final PlantHealth health;
  final int moisturePercent; // 0..100
  final int tempC; // en °C
  final String nextWatering; // ex: "~ in 2 days"

  const BudySummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.health,
    required this.moisturePercent,
    required this.tempC,
    required this.nextWatering,
  });
}
