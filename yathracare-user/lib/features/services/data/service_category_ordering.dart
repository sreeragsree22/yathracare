import 'package:yathra_care/features/services/data/models/service_category_model.dart';

/// Single shared canonical ordering mechanism for all 19 service categories
/// across Home Page and Services Page in YathraCare User App.
class ServiceCategoryOrdering {
  const ServiceCategoryOrdering._();

  /// Canonical sequence of exactly 19 services:
  /// 1. Workshop
  /// 2. Mechanic
  /// 3. Drivers
  /// 4. Vehicle Care
  /// 5. Parking
  /// 6. Doorstep Service
  /// 7. Service Station
  /// 8. Fuels
  /// 9. Marketplace
  /// 10. Vehicle Scrap
  /// 11. Tyre Repair
  /// 12. Towing
  /// 13. Taxi Service
  /// 14. EV Charging Station
  /// 15. Pollution Check
  /// 16. Accessories
  /// 17. Rental
  /// 18. Ambulance
  /// 19. Vehicle Detailing
  static const List<String> canonicalOrder = [
    'workshop',          // 1. Workshop
    'mechanic',          // 2. Mechanic
    'drivers',           // 3. Drivers
    'vehicle_care',      // 4. Vehicle Care
    'parking',           // 5. Parking
    'doorstep_service',  // 6. Doorstep Service
    'service_station',   // 7. Service Station
    'fuel',              // 8. Fuels
    'market_place',      // 9. Marketplace
    'vehicle_scrap',     // 10. Vehicle Scrap
    'tyre_repair',       // 11. Tyre Repair
    'towing',            // 12. Towing
    'taxi_service',      // 13. Taxi Service
    'ev_charging',       // 14. EV Charging Station
    'pollution_check',   // 15. Pollution Check
    'accessories',       // 16. Accessories
    'rental',            // 17. Rental
    'ambulance',         // 18. Ambulance
    'vehicle_detailing', // 19. Vehicle Detailing
  ];

  /// Canonical display title mapping for the 19 services.
  static const Map<String, String> canonicalDisplayNames = {
    'workshop': 'Workshop',
    'mechanic': 'Mechanic',
    'drivers': 'Drivers',
    'vehicle_care': 'Vehicle Care',
    'parking': 'Parking',
    'doorstep_service': 'Doorstep Service',
    'service_station': 'Service Station',
    'fuel': 'Fuels',
    'market_place': 'Marketplace',
    'vehicle_scrap': 'Vehicle Scrap',
    'tyre_repair': 'Tyre Repair',
    'towing': 'Towing',
    'taxi_service': 'Taxi Service',
    'ev_charging': 'EV Charging Station',
    'pollution_check': 'Pollution Check',
    'accessories': 'Accessories',
    'rental': 'Rental',
    'ambulance': 'Ambulance',
    'vehicle_detailing': 'Vehicle Detailing',
  };

  /// Normalizes any raw category id, slug, or title into a canonical key.
  static String normalizeKey(String raw) {
    final clean =
        raw.toLowerCase().trim().replaceAll('-', '_').replaceAll(' ', '_');
    switch (clean) {
      case 'workshop':
        return 'workshop';
      case 'mechanic':
        return 'mechanic';
      case 'drivers':
      case 'driver':
        return 'drivers';
      case 'vehicle_care':
      case 'vehiclecare':
        return 'vehicle_care';
      case 'parking':
        return 'parking';
      case 'doorstep':
      case 'doorstep_service':
      case 'doorstepservice':
        return 'doorstep_service';
      case 'service_station':
      case 'servicestation':
        return 'service_station';
      case 'fuel':
      case 'fuels':
      case 'fuel_service':
      case 'fuelservice':
        return 'fuel';
      case 'market_place':
      case 'marketplace':
        return 'market_place';
      case 'vehicle_scrap':
      case 'vehiclescrap':
      case 'scrap':
        return 'vehicle_scrap';
      case 'tyre':
      case 'tyre_repair':
      case 'tyrerepair':
        return 'tyre_repair';
      case 'towing':
      case 'towing_service':
      case 'towingservice':
        return 'towing';
      case 'taxi':
      case 'taxi_service':
      case 'taxiservice':
      case 'call_taxi':
        return 'taxi_service';
      case 'ev_charging':
      case 'ev_charging_station':
      case 'evcharging':
      case 'charging_station':
        return 'ev_charging';
      case 'pollution':
      case 'pollution_check':
      case 'pollutioncheck':
        return 'pollution_check';
      case 'accessories':
        return 'accessories';
      case 'rental':
      case 'rentals':
        return 'rental';
      case 'ambulance':
        return 'ambulance';
      case 'vehicle_detailing':
      case 'vehicledetailing':
      case 'detailing':
      case 'vehicle_details':
        return 'vehicle_detailing';
      default:
        return clean;
    }
  }

  /// Sorts a list of [ServiceCategoryModel] strictly according to the 19-service sequence.
  /// Any additional existing categories not included in these 19 are preserved and
  /// appended after the specified categories in their existing relative order.
  static List<ServiceCategoryModel> sortCategories(
      List<ServiceCategoryModel> categories) {
    if (categories.isEmpty) return const [];

    final indexed = categories.asMap().entries.toList();
    indexed.sort((entryA, entryB) {
      final a = entryA.value;
      final b = entryB.value;
      final keyA = normalizeKey(a.slug.isNotEmpty ? a.slug : a.id);
      final keyB = normalizeKey(b.slug.isNotEmpty ? b.slug : b.id);

      final idxA = canonicalOrder.indexOf(keyA);
      final idxB = canonicalOrder.indexOf(keyB);

      final orderA = idxA == -1 ? 999999 : idxA;
      final orderB = idxB == -1 ? 999999 : idxB;

      final comp = orderA.compareTo(orderB);
      if (comp != 0) return comp;
      return entryA.key.compareTo(entryB.key); // strictly stable relative order
    });

    return indexed.map((e) => e.value).toList();
  }
}
