import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/maintenance_event.dart';
import '../widgets/maintenance_card.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.maintenanceEvents.isEmpty) {
          return const Center(
            child: Text('No maintenance events recorded yet'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.maintenanceEvents.length,
          itemBuilder: (context, index) {
            final event = provider.maintenanceEvents[index];
            return MaintenanceCard(
              event: event,
              currentVehicleKm: provider.selectedVehicleCurrentKm,
              onDelete: () =>
                  _showDeleteMaintenanceDialog(context, provider, event),
              onResetKm: () => _resetMaintenanceKm(context, provider, event),
              onResetDate: () =>
                  _resetMaintenanceDate(context, provider, event),
            );
          },
        );
      },
    );
  }

  void _showDeleteMaintenanceDialog(
    BuildContext context,
    AppProvider provider,
    MaintenanceEvent event,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Maintenance Event'),
          content: Text('Are you sure you want to delete "${event.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deleteMaintenanceEvent(event.id);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _resetMaintenanceKm(
    BuildContext context,
    AppProvider provider,
    MaintenanceEvent event,
  ) {
    provider.resetMaintenanceKm(event);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Maintenance kilometers reset successfully'),
      ),
    );
  }

  void _resetMaintenanceDate(
    BuildContext context,
    AppProvider provider,
    MaintenanceEvent event,
  ) {
    final updatedEvent = event.copyWith(lastDateReset: DateTime.now());
    provider.updateMaintenanceEvent(updatedEvent);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Date reminder reset successfully')),
    );
  }
}
