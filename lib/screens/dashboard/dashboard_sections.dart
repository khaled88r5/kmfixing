import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../models/trip.dart';
import '../../models/vehicle.dart';
import '../../providers/app_provider.dart';
import '../../widgets/maintenance_schedule_widget.dart';
import '../../widgets/speed_meter.dart';
import '../../widgets/tracking_button.dart';
import '../../widgets/trip_card.dart';

class DashboardHeaderControls extends StatelessWidget {
  final bool isWakeLockEnabled;
  final VoidCallback onGpsTest;
  final VoidCallback onTestNotification;
  final VoidCallback onToggleWakeLock;

  const DashboardHeaderControls({
    super.key,
    required this.isWakeLockEnabled,
    required this.onGpsTest,
    required this.onTestNotification,
    required this.onToggleWakeLock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SpeedMeter(),
          if (kDebugMode) ...[
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onGpsTest,
            icon: const Icon(Icons.gps_fixed),
            label: const Text('Test GPS Location'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: onTestNotification,
            icon: const Icon(Icons.notifications),
            label: const Text('Test Notification'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: onToggleWakeLock,
            icon: Icon(
              isWakeLockEnabled ? Icons.visibility : Icons.visibility_off,
            ),
            label: Text(
              isWakeLockEnabled ? 'Disable Keep Awake' : 'Enable Keep Awake',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isWakeLockEnabled ? Colors.orange : Colors.purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          ],
        ],
      ),
    );
  }
}

class VehicleSelectionCard extends StatelessWidget {
  final AppProvider provider;
  final Vehicle? selectedVehicle;

  const VehicleSelectionCard({
    super.key,
    required this.provider,
    required this.selectedVehicle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final v = selectedVehicle;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.directions_car, color: scheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT VEHICLE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    v?.displayName ?? 'No vehicle',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (v != null)
                    Text(
                      '${v.calculateCurrentKilometers(provider.trips.where((t) => t.vehicleId == v.id).toList()).toStringAsFixed(0)} km',
                      style: TextStyle(
                        color: scheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
            if (provider.vehicles.length > 1)
              PopupMenuButton<Vehicle>(
                tooltip: 'Switch vehicle',
                icon: Icon(Icons.swap_horiz, color: scheme.primary),
                onSelected: provider.selectVehicle,
                itemBuilder: (context) => provider.vehicles
                    .map((x) => PopupMenuItem(
                          value: x,
                          child: Text(x.displayName),
                        ))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class TrackingSectionCard extends StatelessWidget {
  final AppProvider provider;
  final bool isWakeLockEnabled;
  final String cooldownText;

  const TrackingSectionCard({
    super.key,
    required this.provider,
    required this.isWakeLockEnabled,
    required this.cooldownText,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Trip Tracking',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TrackingButton(
                  isTracking: provider.isTracking,
                  onStart: () => provider.startTracking(),
                  onStop: () => provider.stopTracking(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: provider.isMonitoring
                    ? Colors.green.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: provider.isMonitoring
                      ? Colors.green.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    provider.isMonitoring ? Icons.gps_fixed : Icons.gps_off,
                    color: provider.isMonitoring ? Colors.green : Colors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.isMonitoring
                              ? 'Speed Monitoring Active'
                              : 'Speed Monitoring Inactive',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: provider.isMonitoring
                                ? Colors.green[700]
                                : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          provider.isMonitoring
                              ? 'A trip starts when you move and ends when you stop (set the stop time in Settings)'
                              : 'Select a vehicle to start monitoring',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isWakeLockEnabled
                    ? const Color(0xFFFF7A00).withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isWakeLockEnabled
                      ? const Color(0xFFFF7A00).withOpacity(0.3)
                      : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isWakeLockEnabled
                        ? Icons.battery_charging_full
                        : Icons.battery_std,
                    color: isWakeLockEnabled ? const Color(0xFFFF7A00) : Colors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isWakeLockEnabled
                              ? 'Device Kept Awake'
                              : 'Device Sleep Enabled',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isWakeLockEnabled
                                ? const Color(0xFFFF7A00)
                                : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isWakeLockEnabled
                              ? 'Screen will stay on during tracking'
                              : 'Screen will turn off normally',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (provider.isMotionDetectionInCooldown) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer_off, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Motion Detection Paused',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[700],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Motion detection is temporarily disabled. Will resume in $cooldownText.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (provider.currentTrip != null) ...[
              const SizedBox(height: 16),
              TripInfoCard(trip: provider.currentTrip!),
            ],
          ],
        ),
      ),
    );
  }
}

class QuickStatsCard extends StatelessWidget {
  final Vehicle vehicle;
  final AppProvider provider;

  const QuickStatsCard({
    super.key,
    required this.vehicle,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final totalTrips = provider.trips.length;
    final totalDistance = provider.trips.fold<double>(
      0,
      (sum, trip) => sum + trip.distance,
    );
    final totalMaintenance = provider.maintenanceEvents.length;
    final calculatedCurrentKm = vehicle.startKilometers + totalDistance;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Stats',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    label: 'Current KM',
                    value: '${calculatedCurrentKm.toStringAsFixed(1)} km',
                    icon: Icons.speed,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    label: 'Total Trips',
                    value: totalTrips.toString(),
                    icon: Icons.route,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    label: 'Total Distance',
                    value: '${totalDistance.toStringAsFixed(1)} km',
                    icon: Icons.straighten,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    label: 'Maintenance',
                    value: totalMaintenance.toString(),
                    icon: Icons.build,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TripInfoCard extends StatelessWidget {
  final Trip trip;

  const TripInfoCard({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Text(
                'Active Trip',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TripInfoItem(
                  label: 'Distance',
                  value: trip.formattedDistance,
                  icon: Icons.straighten,
                  color: const Color(0xFFFF7A00),
                ),
              ),
              Expanded(
                child: _TripInfoItem(
                  label: 'Duration',
                  value: trip.formattedDuration,
                  icon: Icons.timer,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _TripInfoItem(
                  label: 'Avg Speed',
                  value: '${trip.averageSpeed.toStringAsFixed(1)} km/h',
                  icon: Icons.speed,
                  color: Colors.purple,
                ),
              ),
              Expanded(
                child: _TripInfoItem(
                  label: 'Max Speed',
                  value: '${trip.maxSpeed.toStringAsFixed(1)} km/h',
                  icon: Icons.trending_up,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecentTripsSection extends StatelessWidget {
  final AppProvider provider;

  const RecentTripsSection({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Trips',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: provider.trips.take(5).length,
            itemBuilder: (context, index) {
              final trip = provider.trips[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: SizedBox(width: 300, child: TripCard(trip: trip)),
              );
            },
          ),
        ),
      ],
    );
  }
}

class MaintenanceScheduleSection extends StatelessWidget {
  final AppProvider provider;
  final VoidCallback onAddMaintenance;

  const MaintenanceScheduleSection({
    super.key,
    required this.provider,
    required this.onAddMaintenance,
  });

  @override
  Widget build(BuildContext context) {
    return MaintenanceScheduleWidget(
      maintenanceEvents: provider.maintenanceEvents,
      onTap: onAddMaintenance,
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 24, color: const Color(0xFFFF7A00)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _TripInfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _TripInfoItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
