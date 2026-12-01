import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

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
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: t('Dashboard'),
        ),
        NavigationDestination(
          icon: Icon(Icons.directions_car_outlined),
          selectedIcon: Icon(Icons.directions_car),
          label: t('Vehicles'),
        ),
        NavigationDestination(
          icon: Icon(Icons.route_outlined),
          selectedIcon: Icon(Icons.route),
          label: t('Trips'),
        ),
        NavigationDestination(
          icon: Icon(Icons.build_outlined),
          selectedIcon: Icon(Icons.build),
          label: t('Service'),
        ),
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
          tooltip: t('Add'),
          child: const Icon(Icons.add),
        );
      case 2:
        return FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTripScreen()),
          ),
          tooltip: t('Add'),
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
          tooltip: t('Add'),
          child: const Icon(Icons.add),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
