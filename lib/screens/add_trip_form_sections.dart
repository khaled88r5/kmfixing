import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../providers/app_provider.dart';

class NoVehiclesPlaceholder extends StatelessWidget {
  const NoVehiclesPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_car, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No vehicles available',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Add a vehicle first to record trips',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class TripVehicleCard extends StatelessWidget {
  final AppProvider provider;
  final Vehicle? selectedVehicle;
  final ValueChanged<Vehicle?> onChanged;

  const TripVehicleCard({
    super.key,
    required this.provider,
    required this.selectedVehicle,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Vehicle',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Vehicle>(
              value: selectedVehicle,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Vehicle',
              ),
              items: provider.vehicles.map((vehicle) {
                return DropdownMenuItem<Vehicle>(
                  value: vehicle,
                  child: Text(vehicle.displayName),
                );
              }).toList(),
              onChanged: onChanged,
              validator: (value) {
                if (value == null) {
                  return 'Please select a vehicle';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class TripDetailsCard extends StatelessWidget {
  final TextEditingController distanceController;

  const TripDetailsCard({
    super.key,
    required this.distanceController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: distanceController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Distance (km)',
                prefixIcon: Icon(Icons.straighten),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter distance';
                }
                final distance = double.tryParse(value);
                if (distance == null || distance <= 0) {
                  return 'Please enter a valid distance';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class TripTimeCard extends StatelessWidget {
  final TextEditingController startTimeController;
  final TextEditingController endTimeController;
  final VoidCallback onSelectStartTime;
  final VoidCallback onSelectEndTime;

  const TripTimeCard({
    super.key,
    required this.startTimeController,
    required this.endTimeController,
    required this.onSelectStartTime,
    required this.onSelectEndTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip Time',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: startTimeController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Start Time',
                      prefixIcon: Icon(Icons.access_time),
                    ),
                    readOnly: true,
                    onTap: onSelectStartTime,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: endTimeController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'End Time',
                      prefixIcon: Icon(Icons.access_time),
                    ),
                    readOnly: true,
                    onTap: onSelectEndTime,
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

class TripNotesCard extends StatelessWidget {
  final TextEditingController notesController;

  const TripNotesCard({
    super.key,
    required this.notesController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notes (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: notesController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Trip Notes',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
