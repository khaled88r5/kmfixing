import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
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
          itemCount: provider.vehicles.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14, left: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('Garage'),
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${provider.vehicles.length} vehicle${provider.vehicles.length == 1 ? '' : 's'} registered',
                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              );
            }
            final vehicle = provider.vehicles[index - 1];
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
          title: Text(t('Delete Vehicle')),
          content: Text(
            'Are you sure you want to delete "${vehicle.displayName}"? This will also delete all associated trips and maintenance events.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t('Cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deleteVehicle(vehicle.id);
              },
              child: Text(t('Delete'), style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
