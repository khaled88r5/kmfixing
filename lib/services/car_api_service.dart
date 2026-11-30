/// Car catalog for the Egyptian market.
///
/// This replaces the old NHTSA (US) web API. The data is bundled in the app,
/// so the vehicle forms load instantly, work offline and only list makes and
/// models that are actually sold in Egypt (new, imported and common used cars).
class CarApiService {
  static final CarApiService _instance = CarApiService._internal();
  factory CarApiService() => _instance;
  CarApiService._internal();

  /// Make name -> models sold in Egypt.
  static const Map<String, List<String>> _catalog = {
    'Toyota': [
      'Corolla', 'Yaris', 'Camry', 'Land Cruiser', 'Fortuner', 'Hilux',
      'RAV4', 'Corolla Cross', 'Rush', 'Avanza', 'Raize', 'Innova',
    ],
    'Hyundai': [
      'Elantra', 'Accent', 'Verna', 'Tucson', 'Creta', 'Santa Fe',
      'i10', 'i20', 'Sonata', 'Kona', 'Matrix', 'Excel',
    ],
    'Kia': [
      'Cerato', 'Sportage', 'Picanto', 'Rio', 'Sorento', 'Sonet',
      'Seltos', 'Pegas', 'Carens', 'Soul',
    ],
    'Nissan': [
      'Sunny', 'Sentra', 'Qashqai', 'Juke', 'X-Trail', 'Kicks',
      'Micra', 'Patrol', 'Tiida', 'Navara', 'Almera',
    ],
    'Chevrolet': [
      'Lanos', 'Aveo', 'Optra', 'Cruze', 'Captiva', 'Spark',
      'Malibu', 'Epica', 'Tahoe',
    ],
    'Opel': [
      'Astra', 'Corsa', 'Vectra', 'Mokka', 'Insignia', 'Zafira', 'Omega',
    ],
    'Renault': [
      'Logan', 'Sandero', 'Duster', 'Megane', 'Fluence', 'Symbol',
      'Captur', 'Kadjar', 'Clio', 'Talisman', 'Koleos',
    ],
    'Skoda': [
      'Octavia', 'Fabia', 'Rapid', 'Superb', 'Kodiaq', 'Karoq', 'Kamiq',
    ],
    'Volkswagen': [
      'Jetta', 'Golf', 'Passat', 'Tiguan', 'Polo', 'Touareg',
    ],
    'Peugeot': [
      '301', '206', '207', '208', '308', '408', '508', '2008', '3008',
    ],
    'Citroen': ['C-Elysee', 'C3', 'C4', 'C5 Aircross', 'Berlingo'],
    'Fiat': [
      'Tipo', 'Shahin', '128', 'Uno', 'Punto', 'Linea', 'Doblo', '500',
    ],
    'Suzuki': [
      'Swift', 'Dzire', 'Vitara', 'Ertiga', 'Baleno', 'Celerio',
      'Jimny', 'Alto', 'Maruti 800', 'Grand Vitara',
    ],
    'Mitsubishi': [
      'Lancer', 'Attrage', 'Outlander', 'Eclipse Cross', 'Pajero',
      'L200', 'ASX', 'Xpander',
    ],
    'Mazda': ['Mazda 3', 'Mazda 6', 'CX-3', 'CX-5', 'CX-30', 'CX-9'],
    'Honda': ['Civic', 'Accord', 'City', 'CR-V', 'HR-V', 'Jazz'],
    'BMW': ['316i', '320i', '520i', 'X1', 'X3', 'X5', 'X6'],
    'Mercedes-Benz': ['C-Class', 'E-Class', 'A-Class', 'CLA', 'GLA', 'GLC'],
    'Audi': ['A3', 'A4', 'A6', 'Q3', 'Q5', 'Q7'],
    'MG': ['MG5', 'MG6', 'ZS', 'HS', 'RX5', 'MG3', 'GT', 'MG4'],
    'Chery': [
      'Tiggo 3', 'Tiggo 4 Pro', 'Tiggo 7 Pro', 'Tiggo 8 Pro', 'Arrizo 5',
      'Arrizo 6 Pro', 'Envy', 'Tiggo 2', 'Tiggo 5',
    ],
    'BYD': ['F3', 'F0', 'Song Plus', 'Atto 3', 'Seal', 'Dolphin', 'Han', 'Tang'],
    'Geely': ['Emgrand', 'Emgrand 7', 'Coolray', 'Azkarra', 'Okavango'],
    'Haval': ['H6', 'Jolion', 'Dargo', 'H9'],
    'Jetour': ['X70', 'X70 Plus', 'X90 Plus', 'Dashing'],
    'Changan': ['CS35 Plus', 'CS75', 'Alsvin', 'Eado', 'UNI-T', 'CS95'],
    'DFSK': ['Glory 580', 'Glory 560', 'Glory 330', 'C37'],
    'JAC': ['J7', 'S3', 'S2', 'T6', 'JS4'],
    'Lada': ['Samara', '2107', 'Niva', 'Granta', 'Vesta', '2110'],
    'Daewoo': ['Lanos', 'Nubira', 'Leganza', 'Matiz', 'Cielo'],
    'Speranza': ['A113', 'A516', 'M11', 'M12'],
    'Seat': ['Ibiza', 'Leon', 'Toledo', 'Ateca', 'Arona'],
    'Ford': ['Focus', 'Fiesta', 'Fusion', 'Kuga', 'Escape', 'Ranger'],
    'Jeep': ['Compass', 'Cherokee', 'Wrangler', 'Renegade', 'Grand Cherokee'],
    'Land Rover': ['Range Rover', 'Evoque', 'Discovery', 'Defender'],
    'Subaru': ['Impreza', 'XV', 'Forester', 'Outback'],
    'Proton': ['Saga', 'Persona', 'Gen-2', 'X70'],
    'Brilliance': ['H230', 'H330', 'V5', 'H530'],
    'Baic': ['X35', 'X55', 'X7', 'U5 Plus', 'BJ40'],
    'Other': ['Other'],
  };

  /// Makes that are most common on Egyptian roads, shown first in the list.
  static const List<String> _popular = [
    'Toyota', 'Hyundai', 'Kia', 'Nissan', 'Chevrolet', 'Renault', 'Skoda',
    'MG', 'Chery', 'Fiat', 'Suzuki', 'Opel', 'Peugeot', 'Mitsubishi',
  ];

  List<CarMake> _sortedMakes() {
    final names = _catalog.keys.where((k) => k != 'Other').toList();
    names.sort((a, b) {
      final ia = _popular.indexOf(a);
      final ib = _popular.indexOf(b);
      if (ia != -1 && ib != -1) return ia.compareTo(ib);
      if (ia != -1) return -1;
      if (ib != -1) return 1;
      return a.compareTo(b);
    });
    names.add('Other');
    return [for (final n in names) CarMake(id: n, name: n)];
  }

  // All makes sold in Egypt, popular ones first.
  Future<List<CarMake>> getMakes() async => _sortedMakes();

  // Models for a make id (the id is the make name).
  Future<List<CarModel>> getModels(String makeId) async {
    final models = _catalog[makeId] ?? const <String>[];
    return [
      for (final m in models)
        CarModel(id: '$makeId-$m', name: m, makeId: makeId, makeName: makeId),
    ];
  }

  // Models for a make by (case-insensitive) name.
  Future<List<CarModel>> getModelsByMakeName(String makeName) async {
    final key = _catalog.keys.firstWhere(
      (k) => k.toLowerCase() == makeName.toLowerCase(),
      orElse: () => '',
    );
    if (key.isEmpty) return [];
    return getModels(key);
  }

  // Search makes by name.
  Future<List<CarMake>> searchMakes(String query) async {
    final q = query.trim().toLowerCase();
    return _sortedMakes()
        .where((make) => make.name.toLowerCase().contains(q))
        .toList();
  }

  // Vehicle types used in the app.
  Future<List<String>> getVehicleTypes() async =>
      const ['Sedan', 'Hatchback', 'SUV', 'Crossover', 'Pickup', 'Van'];

  // Model years (the Egyptian used market goes back about 30 years).
  List<int> getYears() {
    final currentYear = DateTime.now().year;
    return List.generate(31, (index) => currentYear + 1 - index);
  }
}

class CarMake {
  final String id;
  final String name;

  CarMake({required this.id, required this.name});

  factory CarMake.fromJson(Map<String, dynamic> json) {
    return CarMake(
      id: json['Make_ID']?.toString() ?? '',
      name: json['Make_Name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'Make_ID': id, 'Make_Name': name};
  }
}

class CarModel {
  final String id;
  final String name;
  final String makeId;
  final String makeName;

  CarModel({
    required this.id,
    required this.name,
    required this.makeId,
    required this.makeName,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['Model_ID']?.toString() ?? '',
      name: json['Model_Name'] ?? '',
      makeId: json['Make_ID']?.toString() ?? '',
      makeName: json['Make_Name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Model_ID': id,
      'Model_Name': name,
      'Make_ID': makeId,
      'Make_Name': makeName,
    };
  }
}
