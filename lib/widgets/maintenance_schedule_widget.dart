import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import '../models/maintenance_event.dart';
import '../services/maintenance_service.dart';

class MaintenanceScheduleWidget extends StatelessWidget {
  final List<MaintenanceEvent> maintenanceEvents;
  final VoidCallback? onTap;

  const MaintenanceScheduleWidget({
    super.key,
    required this.maintenanceEvents,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (maintenanceEvents.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text(
              t('No maintenance scheduled'),
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    // Sort events by priority and due date
    final sortedEvents = List<MaintenanceEvent>.from(maintenanceEvents)
      ..sort((a, b) {
        final priorityA = _getPriority(a.title);
        final priorityB = _getPriority(b.title);
        if (priorityA != priorityB) {
          return priorityA.compareTo(priorityB);
        }
        return a.serviceDate.compareTo(b.serviceDate);
      });

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.schedule, color: const Color(0xFFFF7A00)),
                  const SizedBox(width: 8),
                  Text(
                    t('Maintenance Schedule'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${maintenanceEvents.length} items',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...sortedEvents
                  .take(5)
                  .map((event) => _buildMaintenanceItem(event)),
              if (maintenanceEvents.length > 5) ...[
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    '+${maintenanceEvents.length - 5} more items',
                    style: const TextStyle(color: const Color(0xFFFF7A00), fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMaintenanceItem(MaintenanceEvent event) {
    final priority = _getPriority(event.title);

    // For now, don't show maintenance as overdue since we don't have current vehicle km
    // This will be fixed when we pass currentVehicleKm to the widget
    final daysUntilDue = 999; // Don't show overdue for new maintenance

    Color priorityColor;
    String priorityText;

    switch (priority) {
      case 1:
        priorityColor = Colors.red;
        priorityText = 'High';
        break;
      case 2:
        priorityColor = Colors.orange;
        priorityText = 'Medium';
        break;
      case 3:
        priorityColor = Colors.green;
        priorityText = 'Low';
        break;
      default:
        priorityColor = Colors.grey;
        priorityText = 'Normal';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: priorityColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: priorityColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: priorityColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        priorityText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(event.serviceDate),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.speed, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${event.kilometersAtService.toStringAsFixed(0)} km',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                if (daysUntilDue >= 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    daysUntilDue == 0
                        ? 'Due today'
                        : daysUntilDue == 1
                        ? 'Due tomorrow'
                        : 'Due in $daysUntilDue days',
                    style: TextStyle(
                      fontSize: 11,
                      color: daysUntilDue <= 7 ? Colors.red : Colors.grey[600],
                      fontWeight: daysUntilDue <= 7
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${event.cost.toStringAsFixed(0)} EGP',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                event.serviceProvider,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getPriority(String title) {
    final maintenanceService = MaintenanceService();
    // Find the interval key based on title
    for (final entry
        in MaintenanceService.defaultMaintenanceIntervals.entries) {
      if (maintenanceService.getMaintenanceTitle(entry.key) == title) {
        return maintenanceService.getMaintenancePriority(entry.key);
      }
    }
    return 2; // Default to medium priority
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(date.year, date.month, date.day);

    if (eventDate == today) {
      return 'Today';
    } else if (eventDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (eventDate.isBefore(today)) {
      return 'Overdue';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}
