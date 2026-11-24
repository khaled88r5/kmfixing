import 'package:flutter/material.dart';

import '../providers/app_provider.dart';
import 'add_maintenance_screen.dart';
import 'add_trip_screen.dart';
import 'add_vehicle_screen.dart';
import 'dashboard_screen.dart';
import 'maintenance_screen.dart';
import 'trips_screen.dart';
import 'vehicles_screen.dart';

class MainBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MainBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.blue[800],
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.blue[200],
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.directions_car),
          label: 'Vehicles',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.route), label: 'Trips'),
        BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Maintenance'),
      ],
    );
  }
}

class MainBody extends StatelessWidget {
  final int currentIndex;

  const MainBody({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    switch (currentIndex) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const VehiclesScreen();
      case 2:
        return const TripsScreen();
      case 3:
        return const MaintenanceScreen();
      default:
        return const DashboardScreen();
    }
  }
}

class MainFloatingActionButton extends StatelessWidget {
  final int currentIndex;
  final AppProvider provider;

  const MainFloatingActionButton({
    super.key,
    required this.currentIndex,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    switch (currentIndex) {
      case 1:
        return FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddVehicleScreen()),
          ),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        );
      case 2:
        return FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTripScreen()),
          ),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        );
      case 3:
        return FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddMaintenanceScreen(),
            ),
          ),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
