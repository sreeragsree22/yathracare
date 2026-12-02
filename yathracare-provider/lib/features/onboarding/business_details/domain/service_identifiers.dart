/// Centralized canonical identifiers, aliases, and display title mappings
/// for all business and service types supported by YathraCare Provider.
class ServiceIdentifiers {
  ServiceIdentifiers._();

  // Canonical Service Identifiers
  static const String workshop = 'workshop';
  static const String mechanic = 'mechanic';
  static const String fuel = 'fuel';
  static const String taxiService = 'taxi_service';
  static const String doorstepService = 'doorstep_service';
  static const String towing = 'towing';
  static const String serviceStation = 'service_station';
  static const String evCharging = 'ev_charging';
  static const String vehicleDetailing = 'vehicle_detailing';
  static const String pollutionCheck = 'pollution_check';
  static const String driver = 'driver';
  static const String marketplace = 'market_place';
  static const String vehicleScrap = 'vehicle_scrap';
  static const String ambulance = 'ambulance';
  static const String rental = 'rental';
  static const String tyreRepair = 'tyre_repair';
  static const String vehicleCare = 'vehicle_care';
  static const String parking = 'parking';
  static const String accessories = 'accessories';

  // Legacy & Alternate Aliases (supported for backward compatibility)
  static const String aliasCallTaxi = 'call_taxi';
  static const String aliasTaxi = 'taxi';
  static const String aliasMarketingPlace = 'marketing_place';
  static const String aliasMarketplace = 'marketplace';
  static const String aliasDrivers = 'drivers';
  static const String aliasDetailing = 'detailing';
  static const String aliasRentals = 'rentals';
  static const String aliasScrap = 'scrap';
  static const String aliasTyre = 'tyre';

  /// All 19 officially supported services.
  static const List<String> allServices = [
    workshop,
    mechanic,
    fuel,
    taxiService,
    doorstepService,
    towing,
    serviceStation,
    evCharging,
    vehicleDetailing,
    pollutionCheck,
    driver,
    marketplace,
    vehicleScrap,
    ambulance,
    rental,
    tyreRepair,
    vehicleCare,
    parking,
    accessories,
  ];

  /// Normalizes any raw, legacy, or hyphenated service ID into its canonical form.
  static String normalize(String rawId) {
    final cleaned =
        rawId.toLowerCase().trim().replaceAll('-', '_').replaceAll(' ', '_');
    switch (cleaned) {
      case aliasCallTaxi:
      case aliasTaxi:
      case 'taxiservice':
        return taxiService;
      case aliasMarketingPlace:
      case aliasMarketplace:
        return marketplace;
      case aliasDrivers:
        return driver;
      case aliasDetailing:
      case 'vehicledetailing':
        return vehicleDetailing;
      case 'doorstep':
        return doorstepService;
      case 'servicestation':
        return serviceStation;
      case 'evcharging':
        return evCharging;
      case 'pollution':
      case 'pollutioncheck':
        return pollutionCheck;
      case aliasScrap:
      case 'vehiclescrap':
        return vehicleScrap;
      case aliasRentals:
        return rental;
      case aliasTyre:
      case 'tyrerepair':
        return tyreRepair;
      case 'vehiclecare':
        return vehicleCare;
      default:
        return cleaned;
    }
  }

  // Boolean Identification Helpers
  static bool isWorkshop(String id) => normalize(id) == workshop;
  static bool isMechanic(String id) => normalize(id) == mechanic;
  static bool isFuel(String id) => normalize(id) == fuel;
  static bool isTaxi(String id) => normalize(id) == taxiService;
  static bool isDoorstep(String id) => normalize(id) == doorstepService;
  static bool isTowing(String id) => normalize(id) == towing;
  static bool isServiceStation(String id) => normalize(id) == serviceStation;
  static bool isEvCharging(String id) => normalize(id) == evCharging;
  static bool isVehicleDetailing(String id) =>
      normalize(id) == vehicleDetailing;
  static bool isPollutionCheck(String id) => normalize(id) == pollutionCheck;
  static bool isDriver(String id) => normalize(id) == driver;
  static bool isMarketplace(String id) => normalize(id) == marketplace;
  static bool isVehicleScrap(String id) => normalize(id) == vehicleScrap;
  static bool isAmbulance(String id) => normalize(id) == ambulance;
  static bool isRental(String id) => normalize(id) == rental;
  static bool isTyreRepair(String id) => normalize(id) == tyreRepair;
  static bool isVehicleCare(String id) => normalize(id) == vehicleCare;
  static bool isParking(String id) => normalize(id) == parking;
  static bool isAccessories(String id) => normalize(id) == accessories;

  /// Services that support Payment Methods configuration:
  /// - Workshop
  /// - Towing
  /// - Vehicle Scrap
  static const Set<String> _servicesWithPaymentMethods = {
    workshop,
    towing,
    vehicleScrap,
  };

  /// Returns whether a service supports/displays payment methods.
  static bool supportsPaymentMethods(String serviceId) {
    return _servicesWithPaymentMethods.contains(normalize(serviceId));
  }

  /// Services that do NOT have a Service Area / Radius field:
  /// 1. Vehicle Scrap
  /// 2. Ambulance
  /// 3. Rental
  /// 4. EV Charging
  /// 5. Fuel
  /// 6. Taxi
  /// 7. Service Station
  /// 8. Pollution Check
  /// 9. Marketplace
  /// 10. Vehicle Care
  /// (and Parking)
  static const Set<String> _servicesWithoutServiceArea = {
    vehicleScrap,
    ambulance,
    rental,
    evCharging,
    fuel,
    taxiService,
    serviceStation,
    pollutionCheck,
    marketplace,
    vehicleCare,
    parking,
  };

  /// Returns whether a service requires/displays a Service Area / Radius field.
  /// Centralized rule applied across field visibility, validation, and local form handling.
  static bool requiresServiceArea(String serviceId) {
    final normalized = normalize(serviceId);
    return !_servicesWithoutServiceArea.contains(normalized);
  }

  /// Reusable convenience alias for [requiresServiceArea].
  static bool isServiceAreaApplicable(String serviceId) =>
      requiresServiceArea(serviceId);

  /// Returns the canonical display name for a given service identifier.
  /// Preserves the exact display strings from [business_details_screen.dart].
  static String getDisplayName(String id) {
    switch (normalize(id)) {
      case workshop:
        return 'Workshop';
      case mechanic:
        return 'Mechanic';
      case fuel:
        return 'Fuel Service';
      case taxiService:
        return 'Taxi Service';
      case vehicleCare:
        return 'Vehicle Care';
      case doorstepService:
        return 'Doorstep Service';
      case vehicleDetailing:
        return 'Vehicle Detailing';
      case driver:
        return 'Driver';
      case rental:
        return 'Rental';
      case marketplace:
        return 'Market Place';
      case accessories:
        return 'Accessories';
      case parking:
        return 'Parking';
      case serviceStation:
        return 'Service Station';
      case evCharging:
        return 'EV Charging Station';
      case pollutionCheck:
        return 'Pollution Check';
      case vehicleScrap:
        return 'Vehicle Scrap';
      case ambulance:
        return 'Ambulance';
      case tyreRepair:
        return 'Tyre Repair';
      case towing:
        return 'Towing';
      default:
        return id.replaceAll('_', ' ').toUpperCase();
    }
  }

  /// Returns the tab chip display name for a given service identifier.
  /// Preserves the exact tab display strings from [service_navigation_tabs_bar.dart]
  /// where 'ev_charging' is displayed as 'EV Charging'.
  static String getTabDisplayName(String id) {
    if (normalize(id) == evCharging) {
      return 'EV Charging';
    }
    return getDisplayName(id);
  }
}
