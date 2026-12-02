import 'package:flutter/material.dart';
import 'package:yathra_care/features/accessories/presentation/screens/find_accessories_screen.dart';
import 'package:yathra_care/features/ambulance/presentation/screens/find_ambulance_screen.dart';
import 'package:yathra_care/features/demo_videos/presentation/screens/demo_videos_landing_screen.dart';
import 'package:yathra_care/features/doorstep/presentation/screens/find_doorstep_service_screen.dart';
import 'package:yathra_care/features/drivers/presentation/screens/find_drivers_screen.dart';
import 'package:yathra_care/features/ev_charging/presentation/screens/find_ev_charging_screen.dart';
import 'package:yathra_care/features/fuel/presentation/screens/find_fuel_station_screen.dart';
import 'package:yathra_care/features/marketplace/presentation/screens/find_marketplace_screen.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/find_mechanic_screen.dart';
import 'package:yathra_care/features/parking/presentation/screens/find_parking_screen.dart';
import 'package:yathra_care/features/pollution_check/presentation/screens/find_pollution_check_screen.dart';
import 'package:yathra_care/features/rentals/presentation/screens/find_rental_screen.dart';
import 'package:yathra_care/features/service_station/presentation/screens/find_service_station_screen.dart';
import 'package:yathra_care/features/taxi_service/presentation/screens/find_taxi_screen.dart';
import 'package:yathra_care/features/towing/presentation/screens/find_towing_service_screen.dart';
import 'package:yathra_care/features/tyre_replacement/presentation/screens/find_tyre_replacement_screen.dart';
import 'package:yathra_care/features/vehicle_care/presentation/screens/find_vehicle_care_screen.dart';
import 'package:yathra_care/features/vehicle_details/presentation/screens/find_vehicle_details_screen.dart';
import 'package:yathra_care/features/vehicle_scrap/presentation/screens/find_vehicle_scrap_screen.dart';
import 'package:yathra_care/features/workshops/presentation/screens/find_workshop_screen.dart';

final class ServicesNavigationHelper {
  const ServicesNavigationHelper._();

  static void navigateToCategory(
    BuildContext context, {
    required String id,
    required String title,
    String slug = '',
    String serviceType = 'branch',
    bool isRental = false,
    bool isDemo = false,
    bool showFilters = true,
  }) {
    final lowerId = id.toLowerCase();
    final lowerSlug = slug.toLowerCase();
    final lowerTitle = title.toLowerCase();
    final lowerType = serviceType.toLowerCase();

    debugPrint(
        '🚀 [ServicesNavigationHelper] Navigating -> id: "$id", slug: "$slug", title: "$title", type: "$serviceType"');

    if (isRental || lowerId == 'rental' || lowerSlug == 'rental') {
      final initialType = (lowerTitle == 'car' || lowerId == 'rental_car')
          ? 'Car'
          : (lowerTitle == 'bike' || lowerId == 'rental_bike')
              ? 'Bike'
              : 'All';
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindRentalScreen(
            initialVehicleType: initialType,
            showFilters: showFilters,
          ),
        ),
      );
      return;
    }

    if (isDemo || lowerId.startsWith('demo_')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DemoVideosLandingScreen(),
        ),
      );
      return;
    }

    if (lowerId == 'workshop' ||
        lowerSlug == 'workshop' ||
        lowerTitle.contains('workshop')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindWorkshopScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'mechanic' ||
        lowerSlug == 'mechanic' ||
        lowerType == 'on_demand_mechanic' ||
        lowerTitle.contains('mechanic')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindMechanicScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'fuel' ||
        lowerSlug == 'fuel' ||
        lowerTitle.contains('fuel')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindFuelStationScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'towing' ||
        lowerSlug == 'towing' ||
        lowerTitle.contains('towing')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindTowingServiceScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'taxi_service' ||
        lowerSlug == 'taxi_service' ||
        lowerId == 'taxi' ||
        lowerTitle.contains('taxi')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindTaxiScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'service_station' ||
        lowerSlug == 'service_station' ||
        lowerTitle.contains('service station')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindServiceStationScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'doorstep_service' ||
        lowerSlug == 'doorstep_service' ||
        lowerId == 'doorstep' ||
        lowerTitle.contains('doorstep') ||
        lowerTitle.contains('door step')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindDoorstepServiceScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'vehicle_detailing' ||
        lowerSlug == 'vehicle_detailing' ||
        lowerTitle.contains('vehicle detail') ||
        lowerTitle.contains('detailing')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindVehicleDetailsScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'drivers' ||
        lowerSlug == 'drivers' ||
        lowerType == 'on_demand_driver' ||
        lowerTitle.contains('driver')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindDriversScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'market_place' ||
        lowerSlug == 'market_place' ||
        lowerId == 'marketplace' ||
        lowerTitle.contains('market')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindMarketplaceScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'vehicle_scrap' ||
        lowerSlug == 'vehicle_scrap' ||
        lowerTitle.contains('scrap')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindVehicleScrapScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'vehicle_care' ||
        lowerSlug == 'vehicle_care' ||
        lowerTitle.contains('vehicle care')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindVehicleCareScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'ambulance' ||
        lowerSlug == 'ambulance' ||
        lowerTitle.contains('ambulance')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindAmbulanceScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'pollution_check' ||
        lowerSlug == 'pollution_check' ||
        lowerId == 'pollution' ||
        lowerTitle.contains('pollution')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindPollutionCheckScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'ev_charging' ||
        lowerSlug == 'ev_charging' ||
        lowerTitle.contains('ev charging') ||
        lowerTitle.contains('charging')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindEvChargingScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'tyre_repair' ||
        lowerSlug == 'tyre_repair' ||
        lowerId == 'tyre' ||
        lowerTitle.contains('tyre')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindTyreReplacementScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'parking' ||
        lowerSlug == 'parking' ||
        lowerTitle.contains('parking')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FindParkingScreen(showFilters: showFilters),
        ),
      );
      return;
    }

    if (lowerId == 'accessories' ||
        lowerSlug == 'accessories' ||
        lowerTitle.contains('accessories')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FindAccessoriesScreen(showFilters: showFilters),
        ),
      );
      return;
    }
  }
}

