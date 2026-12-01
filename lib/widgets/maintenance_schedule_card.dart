import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import '../models/maintenance_event.dart';
import '../models/maintenance_type.dart';

class MaintenanceScheduleCard extends StatelessWidget {
  final List<MaintenanceEvent> maintenanceEvents;
  final VoidCallback? onTap;

  const MaintenanceScheduleCard({
    super.key,
    required this.maintenanceEvents,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sortedEvents = List<MaintenanceEvent>.from(maintenanceEvents)
      ..sort((a, b) => a.serviceDate.compareTo(b.serviceDate));

    final upcomingEvents = sortedEvents
        .where((event) => event.serviceDate.isAfter(DateTime.now()))
        .take(5)
        .toList();

    if (upcomingEvents.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t('Maintenance Schedule'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: onTap,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  t('No upcoming maintenance scheduled'),
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('Upcoming Maintenance'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: onTap,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...upcomingEvents.map((event) => _buildMaintenanceItem(context, event)),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceItem(BuildContext context, MaintenanceEvent event) {
    final daysUntil = event.serviceDate.difference(DateTime.now()).inDays;
    
    Color statusColor;
    String statusText;
    
    if (daysUntil <= 7) {
      statusColor = Colors.orange;
      statusText = 'Due soon';
    } else if (daysUntil <= 30) {
      statusColor = const Color(0xFFFF7A00);
      statusText = 'Upcoming';
    } else {
      statusColor = Colors.green;
      statusText = 'Scheduled';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(4),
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
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  event.type.typeDisplayName,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(event.serviceDate),
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.speed, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${event.kilometersAtService.toStringAsFixed(0)} km',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference <= 7) return 'In $difference days';
    return '${date.day}/${date.month}/${date.year}';
  }
} 
