import '../models/maintenance_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MaintenanceEvent {
  final String id;
  final String vehicleId;
  final String userId;
  final MaintenanceType type;
  final String title;
  final String description;
  final double kilometersAtService;
  final DateTime serviceDate;
  final double cost;
  final String serviceProvider;
  final List<String> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  // New fields for maintenance reminders
  final bool kmReminderEnabled;
  final double kmReminderInterval;
  final bool dateReminderEnabled;
  final int dateReminderInterval;
  final String dateReminderUnit; // 'day', 'month', 'year'
  final DateTime? lastKmReset;
  final DateTime? lastDateReset;
  final double? kmAtReset; // Track the km when reset was last done

  MaintenanceEvent({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.type,
    required this.title,
    required this.description,
    required this.kilometersAtService,
    required this.serviceDate,
    required this.cost,
    required this.serviceProvider,
    required this.attachments,
    required this.createdAt,
    required this.updatedAt,
    this.kmReminderEnabled = false,
    this.kmReminderInterval = 0.0,
    this.dateReminderEnabled = false,
    this.dateReminderInterval = 0,
    this.dateReminderUnit = 'month',
    this.lastKmReset,
    this.lastDateReset,
    this.kmAtReset,
  });

  factory MaintenanceEvent.fromMap(Map<String, dynamic> map, String id) {
    return MaintenanceEvent(
      id: id,
      vehicleId: map['vehicleId'] ?? '',
      userId: map['userId'] ?? '',
      type: MaintenanceType.values.firstWhere(
        (e) => e.toString() == 'MaintenanceType.${map['type']}',
        orElse: () => MaintenanceType.custom,
      ),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      kilometersAtService: (map['kilometersAtService'] ?? 0).toDouble(),
      serviceDate: map['serviceDate'] != null
          ? (map['serviceDate'] as dynamic).toDate()
          : DateTime.now(),
      cost: (map['cost'] ?? 0).toDouble(),
      serviceProvider: map['serviceProvider'] ?? '',
      attachments: List<String>.from(map['attachments'] ?? []),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as dynamic).toDate()
          : DateTime.now(),
      kmReminderEnabled: map['kmReminderEnabled'] ?? false,
      kmReminderInterval: (map['kmReminderInterval'] ?? 0).toDouble(),
      dateReminderEnabled: map['dateReminderEnabled'] ?? false,
      dateReminderInterval: map['dateReminderInterval'] ?? 0,
      dateReminderUnit: map['dateReminderUnit'] ?? 'month',
      lastKmReset: map['lastKmReset'] != null
          ? (map['lastKmReset'] as dynamic).toDate()
          : null,
      lastDateReset: map['lastDateReset'] != null
          ? (map['lastDateReset'] as dynamic).toDate()
          : null,
      kmAtReset: map['kmAtReset'] != null
          ? (map['kmAtReset'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'userId': userId,
      'type': type.toString().split('.').last,
      'title': title,
      'description': description,
      'kilometersAtService': kilometersAtService,
      'serviceDate': Timestamp.fromDate(serviceDate),
      'cost': cost,
      'serviceProvider': serviceProvider,
      'attachments': attachments,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'kmReminderEnabled': kmReminderEnabled,
      'kmReminderInterval': kmReminderInterval,
      'dateReminderEnabled': dateReminderEnabled,
      'dateReminderInterval': dateReminderInterval,
      'dateReminderUnit': dateReminderUnit,
      'lastKmReset': lastKmReset != null
          ? Timestamp.fromDate(lastKmReset!)
          : null,
      'lastDateReset': lastDateReset != null
          ? Timestamp.fromDate(lastDateReset!)
          : null,
      'kmAtReset': kmAtReset,
    };
  }

  MaintenanceEvent copyWith({
    String? id,
    String? vehicleId,
    String? userId,
    MaintenanceType? type,
    String? title,
    String? description,
    double? kilometersAtService,
    DateTime? serviceDate,
    double? cost,
    String? serviceProvider,
    List<String>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? kmReminderEnabled,
    double? kmReminderInterval,
    bool? dateReminderEnabled,
    int? dateReminderInterval,
    String? dateReminderUnit,
    DateTime? lastKmReset,
    DateTime? lastDateReset,
    double? kmAtReset,
  }) {
    return MaintenanceEvent(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      kilometersAtService: kilometersAtService ?? this.kilometersAtService,
      serviceDate: serviceDate ?? this.serviceDate,
      cost: cost ?? this.cost,
      serviceProvider: serviceProvider ?? this.serviceProvider,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      kmReminderEnabled: kmReminderEnabled ?? this.kmReminderEnabled,
      kmReminderInterval: kmReminderInterval ?? this.kmReminderInterval,
      dateReminderEnabled: dateReminderEnabled ?? this.dateReminderEnabled,
      dateReminderInterval: dateReminderInterval ?? this.dateReminderInterval,
      dateReminderUnit: dateReminderUnit ?? this.dateReminderUnit,
      lastKmReset: lastKmReset ?? this.lastKmReset,
      lastDateReset: lastDateReset ?? this.lastDateReset,
      kmAtReset: kmAtReset ?? this.kmAtReset,
    );
  }

  // Calculate next maintenance due based on km
  double getNextKmMaintenance(double currentVehicleKm) {
    if (!kmReminderEnabled || kmReminderInterval <= 0) return 0;
    // If there's a reset, use the km at reset time, otherwise use kilometers at service
    final baseKm = kmAtReset ?? kilometersAtService;
    return baseKm + kmReminderInterval;
  }

  // Calculate next maintenance due based on date
  DateTime getNextDateMaintenance() {
    if (!dateReminderEnabled || dateReminderInterval <= 0) {
      return DateTime.now();
    }
    final lastDate = lastDateReset ?? serviceDate;

    switch (dateReminderUnit) {
      case 'day':
        return lastDate.add(Duration(days: dateReminderInterval));
      case 'month':
        final total = lastDate.month - 1 + dateReminderInterval;
        final y = lastDate.year + total ~/ 12;
        final mo = total % 12 + 1;
        final lastDayOfMonth = DateTime(y, mo + 1, 0).day;
        return DateTime(
          y,
          mo,
          lastDate.day > lastDayOfMonth ? lastDayOfMonth : lastDate.day,
        );
      case 'year':
        return DateTime(
          lastDate.year + dateReminderInterval,
          lastDate.month,
          lastDate.day,
        );
      default:
        return lastDate.add(Duration(days: dateReminderInterval));
    }
  }

  // Check if maintenance is due based on km
  bool isKmMaintenanceDue(double currentVehicleKm) {
    if (!kmReminderEnabled || kmReminderInterval <= 0) return false;
    final nextKm = getNextKmMaintenance(currentVehicleKm);
    return currentVehicleKm >= nextKm;
  }

  // Check if maintenance is due based on date
  bool isDateMaintenanceDue() {
    if (!dateReminderEnabled || dateReminderInterval <= 0) return false;
    final nextDate = getNextDateMaintenance();
    return DateTime.now().isAfter(nextDate);
  }

  // Check if maintenance is due (either km or date)
  bool isMaintenanceDue(double currentVehicleKm) {
    return isKmMaintenanceDue(currentVehicleKm) || isDateMaintenanceDue();
  }

  // Get the next due date (whichever comes first)
  DateTime? getNextDueDate(double currentVehicleKm) {
    if (!kmReminderEnabled && !dateReminderEnabled) return null;

    DateTime? nextDate;

    if (dateReminderEnabled) {
      nextDate = getNextDateMaintenance();
    }

    if (kmReminderEnabled) {
      final nextKm = getNextKmMaintenance(currentVehicleKm);
      final kmDifference = nextKm - currentVehicleKm;
      if (kmDifference > 0) {
        // Estimate date based on average daily driving (40 km/day)
        const averageDailyKm = 40;
        final estimatedDays = (kmDifference / averageDailyKm).ceil();
        final estimatedDate = DateTime.now().add(Duration(days: estimatedDays));

        if (nextDate == null || estimatedDate.isBefore(nextDate)) {
          nextDate = estimatedDate;
        }
      }
    }

    return nextDate;
  }
}
