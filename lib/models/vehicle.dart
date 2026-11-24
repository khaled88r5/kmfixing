import 'package:cloud_firestore/cloud_firestore.dart';

class Vehicle {
  final String id;
  final String make;
  final String model;
  final int year;
  final String userId;
  final double currentKilometers;
  final DateTime lastMaintenanceDate;
  final Map<String, int> maintenanceIntervals;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double startKilometers;

  Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.userId,
    required this.currentKilometers,
    required this.lastMaintenanceDate,
    required this.maintenanceIntervals,
    required this.createdAt,
    required this.updatedAt,
    required this.startKilometers,
  });

  factory Vehicle.fromMap(Map<String, dynamic> map, String id) {
    return Vehicle(
      id: id,
      make: map['make'] ?? '',
      model: map['model'] ?? '',
      year: map['year'] ?? 0,
      userId: map['userId'] ?? '',
      currentKilometers: (map['currentKilometers'] ?? 0).toDouble(),
      lastMaintenanceDate: map['lastMaintenanceDate'] != null
          ? (map['lastMaintenanceDate'] as dynamic).toDate()
          : DateTime.now(),
      maintenanceIntervals: Map<String, int>.from(
        map['maintenanceIntervals'] ?? {},
      ),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as dynamic).toDate()
          : DateTime.now(),
      startKilometers: (map['startKilometers'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'make': make,
      'model': model,
      'year': year,
      'userId': userId,
      'currentKilometers': currentKilometers,
      'startKilometers': startKilometers,
      'lastMaintenanceDate': Timestamp.fromDate(lastMaintenanceDate),
      'maintenanceIntervals': maintenanceIntervals,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Vehicle copyWith({
    String? id,
    String? make,
    String? model,
    int? year,
    String? userId,
    double? currentKilometers,
    double? startKilometers,
    DateTime? lastMaintenanceDate,
    Map<String, int>? maintenanceIntervals,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      userId: userId ?? this.userId,
      currentKilometers: currentKilometers ?? this.currentKilometers,
      startKilometers: startKilometers ?? this.startKilometers,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      maintenanceIntervals: maintenanceIntervals ?? this.maintenanceIntervals,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get displayName => '$year $make $model';

  /// Calculate total current kilometers including trips
  double calculateCurrentKilometers(List<dynamic> trips) {
    final totalTripDistance = trips.fold<double>(
      0.0,
      (total, trip) => total + (trip?.distance ?? 0.0),
    );
    return startKilometers + totalTripDistance;
  }
}
