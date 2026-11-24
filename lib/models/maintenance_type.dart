enum MaintenanceType {
  oilChange,
  brakePadReplacement,
  filterChange,
  tireRotation,
  brakeFluidChange,
  transmissionFluidChange,
  coolantChange,
  sparkPlugReplacement,
  airFilterChange,
  fuelFilterChange,
  custom,
}

extension MaintenanceTypeExtension on MaintenanceType {
  String get typeDisplayName {
    switch (this) {
      case MaintenanceType.oilChange:
        return 'Oil Change';
      case MaintenanceType.brakePadReplacement:
        return 'Brake Pad Replacement';
      case MaintenanceType.filterChange:
        return 'Filter Change';
      case MaintenanceType.tireRotation:
        return 'Tire Rotation';
      case MaintenanceType.brakeFluidChange:
        return 'Brake Fluid Change';
      case MaintenanceType.transmissionFluidChange:
        return 'Transmission Fluid Change';
      case MaintenanceType.coolantChange:
        return 'Coolant Change';
      case MaintenanceType.sparkPlugReplacement:
        return 'Spark Plug Replacement';
      case MaintenanceType.airFilterChange:
        return 'Air Filter Change';
      case MaintenanceType.fuelFilterChange:
        return 'Fuel Filter Change';
      case MaintenanceType.custom:
        return 'Custom Service';
    }
  }
}
