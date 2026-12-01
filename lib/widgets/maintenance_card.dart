import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import '../models/maintenance_event.dart';
import '../models/maintenance_type.dart';

class MaintenanceCard extends StatelessWidget {
  final MaintenanceEvent event;
  final VoidCallback? onDelete;
  final VoidCallback? onResetKm;
  final VoidCallback? onResetDate;
  final double currentVehicleKm;

  const MaintenanceCard({
    super.key,
    required this.event,
    this.onDelete,
    this.onResetKm,
    this.onResetDate,
    required this.currentVehicleKm,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getMaintenanceIcon(event.type),
                  size: 24,
                  color: _getMaintenanceColor(event.type),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title.isNotEmpty
                            ? event.title
                            : event.type.typeDisplayName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${event.kilometersAtService.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Service Date',
                    _formatDate(event.serviceDate),
                    Icons.calendar_today,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Cost',
                    '${event.cost.toStringAsFixed(2)} EGP',
                    Icons.attach_money,
                  ),
                ),
              ],
            ),
            if (event.serviceProvider.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildInfoItem(
                'Service Provider',
                event.serviceProvider,
                Icons.business,
              ),
            ],
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                event.description,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
            // New maintenance reminder section
            if (event.kmReminderEnabled || event.dateReminderEnabled) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                t('Maintenance Reminders'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (event.kmReminderEnabled) ...[
                Row(
                  children: [
                    const Icon(Icons.straighten, size: 16, color: const Color(0xFFFF7A00)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'KM Reminder: Every ${event.kmReminderInterval.toStringAsFixed(0)} km',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    if (onResetKm != null)
                      TextButton(
                        onPressed: onResetKm,
                        child: Text(
                          t('Reset KM'),
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Next due: ${event.getNextKmMaintenance(currentVehicleKm).toStringAsFixed(0)} km',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
              if (event.dateReminderEnabled) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Date Reminder: Every ${event.dateReminderInterval} ${event.dateReminderUnit}${event.dateReminderInterval > 1 ? 's' : ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    if (onResetDate != null)
                      TextButton(
                        onPressed: onResetDate,
                        child: Text(
                          t('Reset Date'),
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Next due: ${_formatDate(event.getNextDateMaintenance())}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  IconData _getMaintenanceIcon(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.oilChange:
        return Icons.opacity;
      case MaintenanceType.brakePadReplacement:
        return Icons.stop_circle;
      case MaintenanceType.filterChange:
        return Icons.filter_alt;
      case MaintenanceType.tireRotation:
        return Icons.rotate_right;
      case MaintenanceType.brakeFluidChange:
        return Icons.water_drop;
      case MaintenanceType.transmissionFluidChange:
        return Icons.settings;
      case MaintenanceType.coolantChange:
        return Icons.thermostat;
      case MaintenanceType.sparkPlugReplacement:
        return Icons.flash_on;
      case MaintenanceType.airFilterChange:
        return Icons.air;
      case MaintenanceType.fuelFilterChange:
        return Icons.local_gas_station;
      case MaintenanceType.custom:
        return Icons.build;
    }
  }

  Color _getMaintenanceColor(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.oilChange:
        return Colors.orange;
      case MaintenanceType.brakePadReplacement:
        return Colors.red;
      case MaintenanceType.filterChange:
        return const Color(0xFFFF7A00);
      case MaintenanceType.tireRotation:
        return Colors.green;
      case MaintenanceType.brakeFluidChange:
        return Colors.purple;
      case MaintenanceType.transmissionFluidChange:
        return Colors.brown;
      case MaintenanceType.coolantChange:
        return Colors.cyan;
      case MaintenanceType.sparkPlugReplacement:
        return Colors.yellow;
      case MaintenanceType.airFilterChange:
        return Colors.lightBlue;
      case MaintenanceType.fuelFilterChange:
        return Colors.amber;
      case MaintenanceType.custom:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(date.year, date.month, date.day);

    if (eventDate == today) {
      return 'Today';
    } else if (eventDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else if (eventDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}
