// ---- Temporary sample data model (UI-only placeholder) ---------------------

class _PlantVM {
  final String name;
  final String status;
  final double soilMoisture;
  final double temperature;
  final String nextWatering;
  final String imageUrl;
  const _PlantVM({
    required this.name,
    required this.status,
    required this.soilMoisture,
    required this.temperature,
    required this.nextWatering,
    required this.imageUrl,
  });
}

const _samplePlants = <_PlantVM>[
  _PlantVM(
    name: 'Bougainvillea',
    status: 'Healthy',
    soilMoisture: 45,
    temperature: 24,
    nextWatering: '~in 2 days',
    imageUrl:
    'https://images.unsplash.com/photo-1501004318641-b39e6451bec6?q=80&w=800&auto=format&fit=crop',
  ),
  _PlantVM(
    name: 'Roses & Carnations',
    status: 'Slightly overwatered',
    soilMoisture: 68,
    temperature: 21,
    nextWatering: '~in 5 days',
    imageUrl:
    'https://images.unsplash.com/photo-1519681393784-d120267933ba?q=80&w=800&auto=format&fit=crop',
  ),
  _PlantVM(
    name: 'Cactus Mix',
    status: 'Stable',
    soilMoisture: 12,
    temperature: 26,
    nextWatering: '~in 3 weeks',
    imageUrl:
    'https://images.unsplash.com/photo-1463592177119-bab2a00f3ccb?q=80&w=800&auto=format&fit=crop',
  ),
];