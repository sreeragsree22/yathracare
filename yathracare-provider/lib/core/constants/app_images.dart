final class AppImages {
  const AppImages._();

  static const String _basePath = 'assets/images';
  static const String _allServicesPath = 'assets/images/all services';
  static const String _iconsPath = 'assets/icons';

  // Brand Assets
  static const String yatraLogo = '$_basePath/logoyathra.png';

  // Hero Illustration
  static const String loginHero = '$_basePath/login.png';
  static const String dashboardGreetingBanner =
      '$_basePath/dashboard_greeting_banner.png';
  static const String serviceRewardsBg = '$_basePath/service_rewards_bg.png';
  static const String serviceWorkshopSample =
      '$_basePath/service_workshop_sample.png';
  static const String reviewerAvatarSample =
      '$_basePath/reviewer_avatar_sample.png';

  // SVGs
  static const String indiaFlagSvg = '$_iconsPath/india_flag.svg';
  static const String googleSvg = '$_iconsPath/google.svg';
  static const String gmailSvg = '$_iconsPath/gmail.svg';

  // Business Category Banner Images (Main Card Images)
  static const String workshop = '$_basePath/workshop.png';
  static const String mechanic = '$_basePath/mechanic.png';
  static const String fuel = '$_basePath/fuel.png';
  static const String taxiService = '$_basePath/taxi_service.png';
  static const String doorstepService = '$_basePath/doorstep_service.png';
  static const String towing = '$_basePath/towing.png';
  static const String ambulance = '$_basePath/ambulance.png';
  static const String rental = '$_basePath/rental.png';
  static const String tyreRepair = '$_basePath/tyre_repair.png';
  static const String vehicleCare = '$_basePath/vehicle_care.png';
  static const String parking = '$_basePath/parking.png';
  static const String accessories = '$_basePath/accessories.png';
  static const String serviceStation = '$_basePath/service_station.png';
  static const String evCharging = '$_basePath/ev_charging.png';
  static const String vehicleDetailing = '$_basePath/vehicle_detailing.png';
  static const String pollutionCheck = '$_basePath/pollution_check.png';
  static const String driver = '$_basePath/driver.png';
  static const String marketPlace = '$_basePath/market_place.png';
  static const String vehicleScrap = '$_basePath/vehicle_scrap.png';
  static const String car1 = '$_basePath/car1.png';
  static const String car2 = '$_basePath/car2.png';
  static const String car3 = '$_basePath/car3.png';
  static const String defaultBranch = '$_basePath/default_branch.png';

  // Service Details Hero & Gallery Assets
  static const String workshopDetailsScreen =
      '$_basePath/workshop_detailsscreen.png';
  static const String photosMock = '$_basePath/photos_mock.png';
  static const String photosMock1 = '$_basePath/photos_mock1.png';
  static const String photosMock2 = '$_basePath/photos_mock2.png';
  static const String photosMock3 = '$_basePath/photos_mock3.png';

  // Brand Logos
  static const String brandBmw = '$_iconsPath/bmw.png';
  static const String brandHonda = '$_iconsPath/honda.png';
  static const String brandKia = '$_iconsPath/kia.png';
  static const String brandSuzuki = '$_iconsPath/suzuki.png';
  static const String brandTata = '$_iconsPath/tata.png';
  static const String brandToyota = '$_iconsPath/toyota.png';

  // Category Icon PNGs (from 'all services' folder for rounded circle badges)
  static const String workshopIcon = '$_allServicesPath/workshop.png';
  static const String mechanicIcon = '$_allServicesPath/mechanic.png';
  static const String fuelIcon = '$_allServicesPath/fuel.png';
  static const String taxiServiceIcon = '$_allServicesPath/taxi_service.png';
  static const String doorstepServiceIcon =
      '$_allServicesPath/doorstep_service.png';
  static const String towingIcon = '$_allServicesPath/towing.png';
  static const String ambulanceIcon = '$_allServicesPath/ambulance.png';
  static const String rentalIcon = '$_allServicesPath/rental.png';
  static const String tyreRepairIcon = '$_allServicesPath/tyre_repair.png';
  static const String vehicleCareIcon = '$_allServicesPath/vehicle_care.png';
  static const String parkingIcon = '$_allServicesPath/parking.png';
  static const String accessoriesIcon = '$_allServicesPath/accessories.png';
  static const String serviceStationIcon =
      '$_allServicesPath/service_station.png';
  static const String evChargingIcon = '$_allServicesPath/charging_station.png';
  static const String vehicleDetailingIcon =
      '$_allServicesPath/vehicle_detailing.png';
  static const String pollutionCheckIcon =
      '$_allServicesPath/pollution_check.png';
  static const String driverIcon = '$_allServicesPath/driver.png';
  static const String marketPlaceIcon = '$_allServicesPath/market_place.png';
  static const String vehicleScrapIcon = '$_allServicesPath/vehicle_scrap.png';

  // Business Details & Search Assets
  static const String searchAddress = '$_basePath/searchaddress.png';

  /// Returns the asset icon path for a brand name, or null if custom/not found.
  static String? getBrandLogo(String brandName) {
    final normalized = brandName.toLowerCase().trim();
    if (normalized.contains('bmw')) return brandBmw;
    if (normalized.contains('honda')) return brandHonda;
    if (normalized.contains('kia')) return brandKia;
    if (normalized.contains('suzuki') || normalized.contains('maruti')) {
      return brandSuzuki;
    }
    if (normalized.contains('tata')) return brandTata;
    if (normalized.contains('toyota')) return brandToyota;
    return null;
  }

  /// Returns the hero banner image for the Service Details screen.
  static String getHeroBannerForService(String id) {
    final normalized =
        id.toLowerCase().trim().replaceAll('-', '_').replaceAll(' ', '_');
    if (normalized == 'workshop') {
      return workshopDetailsScreen;
    }
    return getBannerImageForBusinessType(id);
  }

  /// Returns the local asset banner image path for any business type ID/key.
  static String getBannerImageForBusinessType(String id) {
    final normalized =
        id.toLowerCase().trim().replaceAll('-', '_').replaceAll(' ', '_');
    switch (normalized) {
      case 'workshop':
        return workshop;
      case 'mechanic':
        return mechanic;
      case 'fuel':
        return fuel;
      case 'taxi_service':
      case 'taxiservice':
      case 'taxi':
        return taxiService;
      case 'doorstep_service':
      case 'doorstep':
        return doorstepService;
      case 'towing':
        return towing;
      case 'service_station':
      case 'servicestation':
        return serviceStation;
      case 'ev_charging':
      case 'evcharging':
        return evCharging;
      case 'vehicle_detailing':
      case 'vehicledetailing':
      case 'detailing':
        return vehicleDetailing;
      case 'pollution_check':
      case 'pollutioncheck':
      case 'pollution':
        return pollutionCheck;
      case 'driver':
      case 'drivers':
        return driver;
      case 'market_place':
      case 'marketplace':
        return marketPlace;
      case 'vehicle_scrap':
      case 'vehiclescrap':
      case 'scrap':
        return vehicleScrap;
      case 'ambulance':
        return ambulance;
      case 'rental':
      case 'rentals':
        return rental;
      case 'tyre_repair':
      case 'tyrerepair':
      case 'tyre':
        return tyreRepair;
      case 'vehicle_care':
      case 'vehiclecare':
        return vehicleCare;
      case 'parking':
        return parking;
      case 'accessories':
        return accessories;
      default:
        return workshop;
    }
  }

  /// Returns the category icon image path from local assets.
  static String getIconForBusinessType(String id) {
    final normalized =
        id.toLowerCase().trim().replaceAll('-', '_').replaceAll(' ', '_');
    switch (normalized) {
      case 'workshop':
        return workshopIcon;
      case 'mechanic':
        return mechanicIcon;
      case 'fuel':
        return fuelIcon;
      case 'taxi_service':
      case 'taxiservice':
      case 'taxi':
        return taxiServiceIcon;
      case 'doorstep_service':
      case 'doorstep':
        return doorstepServiceIcon;
      case 'towing':
        return towingIcon;
      case 'service_station':
      case 'servicestation':
        return serviceStationIcon;
      case 'ev_charging':
      case 'evcharging':
        return evChargingIcon;
      case 'vehicle_detailing':
      case 'vehicledetailing':
      case 'detailing':
        return vehicleDetailingIcon;
      case 'pollution_check':
      case 'pollutioncheck':
      case 'pollution':
        return pollutionCheckIcon;
      case 'driver':
      case 'drivers':
        return driverIcon;
      case 'market_place':
      case 'marketplace':
        return marketPlaceIcon;
      case 'vehicle_scrap':
      case 'vehiclescrap':
      case 'scrap':
        return vehicleScrapIcon;
      case 'ambulance':
        return ambulanceIcon;
      case 'rental':
      case 'rentals':
        return rentalIcon;
      case 'tyre_repair':
      case 'tyrerepair':
      case 'tyre':
        return tyreRepairIcon;
      case 'vehicle_care':
      case 'vehiclecare':
        return vehicleCareIcon;
      case 'parking':
        return parkingIcon;
      case 'accessories':
        return accessoriesIcon;
      default:
        return workshopIcon;
    }
  }
}
