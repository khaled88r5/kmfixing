import '../models/maintenance_type.dart';

class MaintenanceService {
  static final MaintenanceService _instance = MaintenanceService._internal();
  factory MaintenanceService() => _instance;
  MaintenanceService._internal();

  // Default maintenance intervals in kilometers
  static const Map<String, int> defaultMaintenanceIntervals = {
    'oil_change': 5000, // Oil change every 5,000 km
    'brake_pads': 40000, // Brake pads every 40,000 km
    'air_filter': 15000, // Air filter every 15,000 km
    'fuel_filter': 30000, // Fuel filter every 30,000 km
    'timing_belt': 60000, // Timing belt every 60,000 km
    'tire_rotation': 10000, // Tire rotation every 10,000 km
    'brake_fluid': 20000, // Brake fluid every 20,000 km
    'transmission_fluid': 50000, // Transmission fluid every 50,000 km
    'coolant': 40000, // Coolant every 40,000 km
    'spark_plugs': 60000, // Spark plugs every 60,000 km
  };

  // Get default maintenance intervals
  Map<String, int> getDefaultMaintenanceIntervals() {
    return Map.from(defaultMaintenanceIntervals);
  }

  // Get maintenance type from interval key
  MaintenanceType getMaintenanceType(String intervalKey) {
    switch (intervalKey) {
      case 'oil_change':
        return MaintenanceType.oilChange;
      case 'brake_pads':
        return MaintenanceType.brakePadReplacement;
      case 'air_filter':
        return MaintenanceType.airFilterChange;
      case 'fuel_filter':
        return MaintenanceType.fuelFilterChange;
      case 'timing_belt':
        return MaintenanceType.custom; // Custom for timing belt
      case 'tire_rotation':
        return MaintenanceType.tireRotation;
      case 'brake_fluid':
        return MaintenanceType.brakeFluidChange;
      case 'transmission_fluid':
        return MaintenanceType.transmissionFluidChange;
      case 'coolant':
        return MaintenanceType.coolantChange;
      case 'spark_plugs':
        return MaintenanceType.sparkPlugReplacement;
      default:
        return MaintenanceType.custom;
    }
  }

  // Get maintenance title from interval key
  String getMaintenanceTitle(String intervalKey) {
    switch (intervalKey) {
      case 'oil_change':
        return 'Oil Change';
      case 'brake_pads':
        return 'Brake Pad Replacement';
      case 'air_filter':
        return 'Air Filter Replacement';
      case 'fuel_filter':
        return 'Fuel Filter Replacement';
      case 'timing_belt':
        return 'Timing Belt Replacement';
      case 'tire_rotation':
        return 'Tire Rotation';
      case 'brake_fluid':
        return 'Brake Fluid Change';
      case 'transmission_fluid':
        return 'Transmission Fluid Change';
      case 'coolant':
        return 'Coolant Change';
      case 'spark_plugs':
        return 'Spark Plug Replacement';
      default:
        return 'Custom Service';
    }
  }

  // Get maintenance description from interval key
  String getMaintenanceDescription(String intervalKey) {
    switch (intervalKey) {
      case 'oil_change':
        return 'Regular engine oil change to maintain engine performance and longevity';
      case 'brake_pads':
        return 'Brake pad replacement for optimal braking performance and safety';
      case 'air_filter':
        return 'Engine air filter replacement to ensure clean air intake';
      case 'fuel_filter':
        return 'Fuel filter replacement to maintain fuel system cleanliness';
      case 'timing_belt':
        return 'Timing belt replacement to prevent engine damage';
      case 'tire_rotation':
        return 'Tire rotation to ensure even tire wear and extend tire life';
      case 'brake_fluid':
        return 'Brake fluid change to maintain braking system performance';
      case 'transmission_fluid':
        return 'Transmission fluid change to maintain transmission performance';
      case 'coolant':
        return 'Coolant change to maintain engine cooling system';
      case 'spark_plugs':
        return 'Spark plug replacement to maintain engine ignition system';
      default:
        return 'Custom maintenance service';
    }
  }

  // Get estimated cost for maintenance type
  double getEstimatedCost(String intervalKey) {
    switch (intervalKey) {
      case 'oil_change':
        return 50.0;
      case 'brake_pads':
        return 200.0;
      case 'air_filter':
        return 30.0;
      case 'fuel_filter':
        return 40.0;
      case 'timing_belt':
        return 500.0;
      case 'tire_rotation':
        return 25.0;
      case 'brake_fluid':
        return 80.0;
      case 'transmission_fluid':
        return 150.0;
      case 'coolant':
        return 100.0;
      case 'spark_plugs':
        return 120.0;
      default:
        return 100.0;
    }
  }

  // Get next maintenance due date
  DateTime getNextMaintenanceDate(
    String intervalKey,
    DateTime lastServiceDate,
    int intervalKm,
  ) {
    // Calculate approximate date based on average daily driving (40 km/day)
    const averageDailyKm = 40;
    final daysUntilDue = intervalKm / averageDailyKm;
    return lastServiceDate.add(Duration(days: daysUntilDue.toInt()));
  }

  // Check if maintenance is due
  bool isMaintenanceDue(
    String intervalKey,
    double currentKm,
    double lastServiceKm,
    int intervalKm,
  ) {
    return (currentKm - lastServiceKm) >= intervalKm;
  }

  // Get maintenance priority (1 = high, 2 = medium, 3 = low)
  int getMaintenancePriority(String intervalKey) {
    switch (intervalKey) {
      case 'oil_change':
      case 'brake_pads':
      case 'timing_belt':
        return 1; // High priority
      case 'air_filter':
      case 'fuel_filter':
      case 'brake_fluid':
      case 'transmission_fluid':
        return 2; // Medium priority
      case 'tire_rotation':
      case 'coolant':
      case 'spark_plugs':
        return 3; // Low priority
      default:
        return 2;
    }
  }
}
