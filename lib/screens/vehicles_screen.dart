import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/vehicle.dart';
import '../widgets/vehicle_card.dart';
import 'vehicle_details_screen.dart';

class VehiclesScreen extends StatelessWidget {
  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.vehicles.length,
          itemBuilder: (context, index) {
            final vehicle = provider.vehicles[index];
            return VehicleCard(
              vehicle: vehicle,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VehicleDetailsScreen(vehicle: vehicle),
                ),
              ),
              onDelete: () =>
                  _showDeleteVehicleDialog(context, provider, vehicle),
            );
          },
        );
      },
    );
  }

  void _showDeleteVehicleDialog(
    BuildContext context,
    AppProvider provider,
    Vehicle vehicle,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Vehicle'),
          content: Text(
            'Are you sure you want to delete "${vehicle.displayName}"? This will also delete all associated trips and maintenance events.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deleteVehicle(vehicle.id);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
