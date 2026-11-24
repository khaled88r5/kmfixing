import 'package:cloud_firestore/cloud_firestore.dart';

class Trip {
  final String id;
  final String vehicleId;
  final String userId;
  final DateTime startTime;
  final DateTime? endTime;
  final double startLatitude;
  final double startLongitude;
  final double? endLatitude;
  final double? endLongitude;
  final double distance; // in kilometers
  final double averageSpeed; // in km/h
  final double maxSpeed; // in km/h
  final int duration; // in seconds
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Trip({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.startLatitude,
    required this.startLongitude,
    this.endLatitude,
    this.endLongitude,
    required this.distance,
    required this.averageSpeed,
    required this.maxSpeed,
    required this.duration,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Trip.fromMap(Map<String, dynamic> map, String id) {
    return Trip(
      id: id,
      vehicleId: map['vehicleId'] ?? '',
      userId: map['userId'] ?? '',
      startTime: map['startTime'] != null
          ? (map['startTime'] as dynamic).toDate()
          : DateTime.now(),
      endTime: map['endTime'] != null
          ? (map['endTime'] as dynamic).toDate()
          : null,
      startLatitude: (map['startLatitude'] ?? 0).toDouble(),
      startLongitude: (map['startLongitude'] ?? 0).toDouble(),
      endLatitude: map['endLatitude'] != null
          ? (map['endLatitude'] as num).toDouble()
          : null,
      endLongitude: map['endLongitude'] != null
          ? (map['endLongitude'] as num).toDouble()
          : null,
      distance: (map['distance'] ?? 0).toDouble(),
      averageSpeed: (map['averageSpeed'] ?? 0).toDouble(),
      maxSpeed: (map['maxSpeed'] ?? 0).toDouble(),
      duration: map['duration'] ?? 0,
      isActive: map['isActive'] ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'userId': userId,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'startLatitude': startLatitude,
      'startLongitude': startLongitude,
      'endLatitude': endLatitude,
      'endLongitude': endLongitude,
      'distance': distance,
      'averageSpeed': averageSpeed,
      'maxSpeed': maxSpeed,
      'duration': duration,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Trip copyWith({
    String? id,
    String? vehicleId,
    String? userId,
    DateTime? startTime,
    DateTime? endTime,
    double? startLatitude,
    double? startLongitude,
    double? endLatitude,
    double? endLongitude,
    double? distance,
    double? averageSpeed,
    double? maxSpeed,
    int? duration,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      userId: userId ?? this.userId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startLatitude: startLatitude ?? this.startLatitude,
      startLongitude: startLongitude ?? this.startLongitude,
      endLatitude: endLatitude ?? this.endLatitude,
      endLongitude: endLongitude ?? this.endLongitude,
      distance: distance ?? this.distance,
      averageSpeed: averageSpeed ?? this.averageSpeed,
      maxSpeed: maxSpeed ?? this.maxSpeed,
      duration: duration ?? this.duration,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get formattedDuration {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String get formattedDistance {
    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)}m';
    } else {
      return '${distance.toStringAsFixed(1)}km';
    }
  }
}
