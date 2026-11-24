import 'dart:convert';
import 'package:http/http.dart' as http;

class CarApiService {
  static final CarApiService _instance = CarApiService._internal();
  factory CarApiService() => _instance;
  CarApiService._internal();

  static const String _baseUrl = 'https://vpic.nhtsa.dot.gov/api';

  // Get all car makes
  Future<List<CarMake>> getMakes() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/vehicles/getallmakes?format=json'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['Results'] as List;

        return results.map((make) => CarMake.fromJson(make)).toList();
      } else {
        throw Exception('Failed to load makes');
      }
    } catch (e) {
      print('Error fetching makes: $e');
      return [];
    }
  }

  // Get models for a specific make
  Future<List<CarModel>> getModels(String makeId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/vehicles/getmodelsformakeid/$makeId?format=json'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['Results'] as List;

        return results.map((model) => CarModel.fromJson(model)).toList();
      } else {
        throw Exception('Failed to load models');
      }
    } catch (e) {
      print('Error fetching models: $e');
      return [];
    }
  }

  // Get models for a specific make by name
  Future<List<CarModel>> getModelsByMakeName(String makeName) async {
    try {
      // First, find the make ID by name
      final makes = await getMakes();
      final make = makes.firstWhere(
        (m) => m.name.toLowerCase() == makeName.toLowerCase(),
        orElse: () => CarMake(id: '', name: ''),
      );

      if (make.id.isEmpty) {
        throw Exception('Make not found: $makeName');
      }

      // Then get models using the make ID
      return await getModels(make.id);
    } catch (e) {
      print('Error fetching models by make name: $e');
      return [];
    }
  }

  // Search makes by name
  Future<List<CarMake>> searchMakes(String query) async {
    try {
      final makes = await getMakes();
      return makes
          .where(
            (make) => make.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    } catch (e) {
      print('Error searching makes: $e');
      return [];
    }
  }

  // Get vehicle types
  Future<List<String>> getVehicleTypes() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/vehicles/getvehicletypes?format=json'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['Results'] as List;

        return results
            .map((type) => type['VehicleTypeName'] as String)
            .toList();
      } else {
        throw Exception('Failed to load vehicle types');
      }
    } catch (e) {
      print('Error fetching vehicle types: $e');
      return [];
    }
  }

  // Get years (for dropdown)
  List<int> getYears() {
    final currentYear = DateTime.now().year;
    return List.generate(30, (index) => currentYear - index);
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
