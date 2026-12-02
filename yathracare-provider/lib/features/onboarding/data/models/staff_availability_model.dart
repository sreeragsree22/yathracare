class StaffAvailabilityModel {
  const StaffAvailabilityModel({
    this.mechanicCount = 2,
    this.towingVehicleCount = 2,
    this.driverCount = 1,
    this.fuelVanCount = 1,
    this.is24x7Available = true,
  });

  final int mechanicCount;
  final int towingVehicleCount;
  final int driverCount;
  final int fuelVanCount;
  final bool is24x7Available;

  StaffAvailabilityModel copyWith({
    int? mechanicCount,
    int? towingVehicleCount,
    int? driverCount,
    int? fuelVanCount,
    bool? is24x7Available,
  }) {
    return StaffAvailabilityModel(
      mechanicCount: mechanicCount ?? this.mechanicCount,
      towingVehicleCount: towingVehicleCount ?? this.towingVehicleCount,
      driverCount: driverCount ?? this.driverCount,
      fuelVanCount: fuelVanCount ?? this.fuelVanCount,
      is24x7Available: is24x7Available ?? this.is24x7Available,
    );
  }

  factory StaffAvailabilityModel.fromJson(Map<String, dynamic> json) {
    return StaffAvailabilityModel(
      mechanicCount: json['mechanic_count'] as int? ?? 2,
      towingVehicleCount: json['towing_vehicle_count'] as int? ?? 2,
      driverCount: json['driver_count'] as int? ?? 1,
      fuelVanCount: json['fuel_van_count'] as int? ?? 1,
      is24x7Available: json['is_24x7_available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mechanic_count': mechanicCount,
      'towing_vehicle_count': towingVehicleCount,
      'driver_count': driverCount,
      'fuel_van_count': fuelVanCount,
      'is_24x7_available': is24x7Available,
    };
  }
}
