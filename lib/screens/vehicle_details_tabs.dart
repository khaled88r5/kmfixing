import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

import '../models/vehicle.dart';
import '../providers/app_provider.dart';
import '../widgets/maintenance_card.dart';
import '../widgets/trip_card.dart';

class VehicleOverviewTab extends StatelessWidget {
  final AppProvider provider;
  final Vehicle vehicle;

  const VehicleOverviewTab({
    super.key,
    required this.provider,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final trips = provider.trips
        .where((trip) => trip.vehicleId == vehicle.id)
        .toList();
    final maintenanceEvents = provider.maintenanceEvents
        .where((event) => event.vehicleId == vehicle.id)
        .toList();

    final totalDistance = trips.fold<double>(
      0,
      (sum, trip) => sum + trip.distance,
    );
    final totalCost = maintenanceEvents.fold<double>(
      0,
      (sum, event) => sum + event.cost,
    );

    final calculatedCurrentKm = vehicle.calculateCurrentKilometers(trips);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.directions_car,
                        size: 48,
                        color: const Color(0xFFFF7A00),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.displayName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Current: ${calculatedCurrentKm.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              'Start: ${vehicle.startKilometers.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoItem(
                          label: t('Year'),
                          value: vehicle.year.toString(),
                          icon: Icons.calendar_today,
                        ),
                      ),
                      Expanded(
                        child: _InfoItem(
                          label: t('Last Maintenance'),
                          value: _formatDate(vehicle.lastMaintenanceDate),
                          icon: Icons.build,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Total Trips',
                  value: trips.length.toString(),
                  icon: Icons.route,
                  color: const Color(0xFFFF7A00),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Total Distance',
                  value: '${totalDistance.toStringAsFixed(1)} km',
                  icon: Icons.straighten,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Maintenance Events',
                  value: maintenanceEvents.length.toString(),
                  icon: Icons.build,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Total Cost',
                  value: '${totalCost.toStringAsFixed(2)} EGP',
                  icon: Icons.attach_money,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            t('Recent Activity'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (trips.isNotEmpty) ...[
            Text(
              t('Recent Trips'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            ...trips.take(3).map((trip) => TripCard(trip: trip)),
          ],
          if (maintenanceEvents.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              t('Recent Maintenance'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            ...maintenanceEvents.take(3).map(
                  (event) => MaintenanceCard(
                    event: event,
                    currentVehicleKm: calculatedCurrentKm,
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class VehicleTripsTab extends StatelessWidget {
  final AppProvider provider;
  final Vehicle vehicle;

  const VehicleTripsTab({
    super.key,
    required this.provider,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final trips = provider.trips
        .where((trip) => trip.vehicleId == vehicle.id)
        .toList();

    if (trips.isEmpty) {
      return Center(child: Text(t('No trips recorded for this vehicle')));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        return TripCard(trip: trips[index]);
      },
    );
  }
}

class VehicleMaintenanceTab extends StatelessWidget {
  final AppProvider provider;
  final Vehicle vehicle;

  const VehicleMaintenanceTab({
    super.key,
    required this.provider,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final maintenanceEvents = provider.maintenanceEvents
        .where((event) => event.vehicleId == vehicle.id)
        .toList();

    final trips = provider.trips
        .where((trip) => trip.vehicleId == vehicle.id)
        .toList();
    final calculatedCurrentKm = vehicle.calculateCurrentKilometers(trips);

    if (maintenanceEvents.isEmpty) {
      return Center(
        child: Text(t('No maintenance events recorded for this vehicle')),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: maintenanceEvents.length,
      itemBuilder: (context, index) {
        return MaintenanceCard(
          event: maintenanceEvents[index],
          currentVehicleKm: calculatedCurrentKm,
        );
      },
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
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
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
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
  } else {
    return '${date.month}/${date.day}/${date.year}';
  }
}
