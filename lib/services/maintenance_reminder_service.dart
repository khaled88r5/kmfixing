// ignore_for_file: unused_local_variable

import '../models/maintenance_event.dart';

class MaintenanceReminderService {
  static final MaintenanceReminderService _instance =
      MaintenanceReminderService._internal();
  factory MaintenanceReminderService() => _instance;
  MaintenanceReminderService._internal();

  static const double _kmEpsilon = 1.0; // within 1 km considered "hit"

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // Check for maintenance and send reminders only when due (km target hit or date target hit)
  Future<List<Map<String, dynamic>>> checkMaintenanceReminders(
    List<MaintenanceEvent> events,
    double currentVehicleKm,
  ) async {
    final reminders = <Map<String, dynamic>>[];

    for (final event in events) {
      bool added = false;

      if (event.kmReminderEnabled && event.kmReminderInterval > 0) {
        final targetKm = event.getNextKmMaintenance(currentVehicleKm);
        if (currentVehicleKm >= targetKm &&
            (currentVehicleKm - targetKm).abs() <= _kmEpsilon) {
          // Basic rule: maintenance is due right at target (within epsilon)
          final reminder = await _sendMaintenanceReminder(
            event,
            currentVehicleKm,
            targetKm,
            false,
          );
          if (reminder != null) {
            reminders.add(reminder);
            added = true;
          }
        }
      }

      // Date-based due (only when hitting the target date day)
      if (!added &&
          event.dateReminderEnabled &&
          event.dateReminderInterval > 0) {
        final nextDate = event.getNextDateMaintenance();
        final now = DateTime.now();
        if (_isSameDay(now, nextDate)) {
          final reminder = await _sendMaintenanceReminder(
            event,
            currentVehicleKm,
            event.getNextKmMaintenance(currentVehicleKm),
            false,
          );
          if (reminder != null) {
            reminders.add(reminder);
          }
        }
      }
    }

    return reminders;
  }

  // Check for maintenance specifically after a trip is completed
  // Only send when overdue (km target passed or date target passed)
  Future<List<Map<String, dynamic>>> checkMaintenanceAfterTrip(
    List<MaintenanceEvent> events,
    double currentVehicleKm,
    double tripDistance,
  ) async {
    final reminders = <Map<String, dynamic>>[];
    final handled = <String>{};

    for (final event in events) {
      if (handled.contains(event.id)) continue;

      bool isOverdue = false;
      double targetKm = event.getNextKmMaintenance(currentVehicleKm);

      // KM-based overdue
      if (event.kmReminderEnabled && event.kmReminderInterval > 0) {
        if (currentVehicleKm >= targetKm - _kmEpsilon) {
          isOverdue = true;
          final reminder = await _sendTripMaintenanceReminder(
            event,
            currentVehicleKm,
            targetKm,
            tripDistance,
            true,
          );
          if (reminder != null) {
            reminders.add(reminder);
            handled.add(event.id);
            continue;
          }
        }
      }

      // Date-based overdue
      if (event.dateReminderEnabled && event.dateReminderInterval > 0) {
        final nextDate = event.getNextDateMaintenance();
        final now = DateTime.now();
        if (!now.isBefore(nextDate) || _isSameDay(now, nextDate)) {
          isOverdue = true;
          final reminder = await _sendMaintenanceReminder(
            event,
            currentVehicleKm,
            targetKm,
            true,
          );
          if (reminder != null) {
            reminders.add(reminder);
            handled.add(event.id);
            continue;
          }
        }
      }

      // No 'coming soon' reminders per user request
    }

    return reminders;
  }

  // Send maintenance reminder notification
  Future<Map<String, dynamic>?> _sendMaintenanceReminder(
    MaintenanceEvent event,
    double currentVehicleKm,
    double targetKm,
    bool isOverdue,
  ) async {
    String title;
    String body;

    if (isOverdue) {
      title = '⚠️ URGENT: Maintenance Overdue!';
      body =
          '${event.title} is OVERDUE! Your vehicle is at ${currentVehicleKm.toStringAsFixed(1)} km (Target: ${targetKm.toStringAsFixed(1)} km) or past due date. Please schedule service immediately.';
    } else {
      title = '🔔 Maintenance Due';
      body =
          '${event.title} is due at ${targetKm.toStringAsFixed(1)} km or by date. Your vehicle is currently at ${currentVehicleKm.toStringAsFixed(1)} km.';
    }

    return {
      'title': title,
      'body': body,
      'event': event,
      'currentKm': currentVehicleKm,
      'targetKm': targetKm,
      'isOverdue': isOverdue,
    };
  }

  // Send trip-based maintenance reminder notification (for overdue)
  Future<Map<String, dynamic>?> _sendTripMaintenanceReminder(
    MaintenanceEvent event,
    double currentVehicleKm,
    double targetKm,
    double tripDistance,
    bool isOverdue,
  ) async {
    String title;
    String body;

    if (isOverdue) {
      title = '⚠️ URGENT: Maintenance Overdue!';
      body =
          '${event.title} is OVERDUE! After your ${tripDistance.toStringAsFixed(1)} km trip, you\'re at ${currentVehicleKm.toStringAsFixed(1)} km (Target: ${targetKm.toStringAsFixed(1)} km) or past due date. Please schedule service immediately.';
    } else {
      title = '🔔 Maintenance Due';
      body =
          '${event.title} is due at ${targetKm.toStringAsFixed(1)} km or by date.';
    }

    return {
      'title': title,
      'body': body,
      'event': event,
      'currentKm': currentVehicleKm,
      'targetKm': targetKm,
      'tripDistance': tripDistance,
      'isOverdue': isOverdue,
    };
  }

  // Reset maintenance kilometers for an event
  Future<void> resetMaintenanceKm(
    MaintenanceEvent event,
    double currentVehicleKm,
  ) async {
    try {
      final newTargetKm = currentVehicleKm + event.kmReminderInterval;
    } catch (e) {
      // Error handling
    }
  }

  Map<String, dynamic> getMaintenanceSummary(
    List<MaintenanceEvent> events,
    double currentVehicleKm,
  ) {
    int overdue = 0;
    int dueThisWeek = 0;
    int dueThisMonth = 0;
    double totalEstimatedCost = 0;

    for (final event in events) {
      if (event.kmReminderEnabled && event.kmReminderInterval > 0) {
        final targetKm = event.getNextKmMaintenance(currentVehicleKm);
        if (currentVehicleKm > targetKm + _kmEpsilon) {
          overdue++;
        }
      }

      if (event.dateReminderEnabled && event.dateReminderInterval > 0) {
        final nextDate = event.getNextDateMaintenance();
        final now = DateTime.now();
        if (now.isAfter(nextDate) && !_isSameDay(now, nextDate)) {
          overdue++;
        }
      }

      totalEstimatedCost += event.cost;
    }

    return {
      'overdue': overdue,
      'dueThisWeek': dueThisWeek,
      'dueThisMonth': dueThisMonth,
      'totalEvents': events.length,
      'totalEstimatedCost': totalEstimatedCost,
    };
  }

  List<MaintenanceEvent> getPriorityMaintenance(
    List<MaintenanceEvent> events,
    double currentVehicleKm,
  ) {
    final priorityEvents = <MaintenanceEvent>[];

    for (final event in events) {
      if (event.kmReminderEnabled && event.kmReminderInterval > 0) {
        final targetKm = event.getNextKmMaintenance(currentVehicleKm);
        if (currentVehicleKm > targetKm + _kmEpsilon) {
          priorityEvents.add(event);
        }
      }
      if (event.dateReminderEnabled && event.dateReminderInterval > 0) {
        final nextDate = event.getNextDateMaintenance();
        final now = DateTime.now();
        if (now.isAfter(nextDate) && !_isSameDay(now, nextDate)) {
          priorityEvents.add(event);
        }
      }
    }

    priorityEvents.sort((a, b) {
      final targetKmA = a.getNextKmMaintenance(currentVehicleKm);
      final targetKmB = b.getNextKmMaintenance(currentVehicleKm);

      final now = DateTime.now();
      final overdueA =
          (currentVehicleKm > targetKmA + _kmEpsilon) ||
          (a.dateReminderEnabled &&
              now.isAfter(a.getNextDateMaintenance()) &&
              !_isSameDay(now, a.getNextDateMaintenance()));
      final overdueB =
          (currentVehicleKm > targetKmB + _kmEpsilon) ||
          (b.dateReminderEnabled &&
              now.isAfter(b.getNextDateMaintenance()) &&
              !_isSameDay(now, b.getNextDateMaintenance()));

      if (overdueA != overdueB) {
        return overdueA ? -1 : 1;
      }

      return (targetKmA - currentVehicleKm).compareTo(
        targetKmB - currentVehicleKm,
      );
    });

    return priorityEvents;
  }

  bool isMaintenanceCritical(MaintenanceEvent event, double currentVehicleKm) {
    final now = DateTime.now();
    final kmOverdue = event.kmReminderEnabled && event.kmReminderInterval > 0
        ? currentVehicleKm >
              event.getNextKmMaintenance(currentVehicleKm) + _kmEpsilon
        : false;
    final dateOverdue =
        event.dateReminderEnabled && event.dateReminderInterval > 0
        ? (now.isAfter(event.getNextDateMaintenance()) &&
              !_isSameDay(now, event.getNextDateMaintenance()))
        : false;
    return kmOverdue || dateOverdue;
  }

  int getMaintenanceHealthScore(
    List<MaintenanceEvent> events,
    double currentVehicleKm,
  ) {
    if (events.isEmpty) return 100;

    int totalScore = 0;
    int totalWeight = 0;

    for (final event in events) {
      final overdue = isMaintenanceCritical(event, currentVehicleKm);
      if (overdue) {
        totalScore += 0;
        totalWeight += 3;
      } else {
        totalScore += 100;
        totalWeight += 1;
      }
    }

    return totalWeight > 0 ? (totalScore / totalWeight).round() : 100;
  }
}
