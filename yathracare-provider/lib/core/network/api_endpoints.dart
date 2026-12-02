final class ApiEndpoints {
  const ApiEndpoints._();

  // Auth Endpoints
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';

  // Onboarding Endpoints
  static const String getBusinessTypes = '/onboarding/business-types';
  static const String vehicleBrandsCatalog = '/vehicle-brands/catalog';
  static const String saveBusinessType = '/onboarding/select-business-type';
  static const String saveBusinessDetails = '/onboarding/business-details';
  static const String getServiceCatalog = '/onboarding/service-catalog';
  static const String saveServicesAndPhotos = '/onboarding/services-photos';
  static const String saveStaffAvailability = '/onboarding/staff-availability';
  static const String uploadDocuments = '/onboarding/documents';
  static const String completeOnboarding = '/onboarding/complete';

  // Provider Endpoints
  static const String providerDashboard = '/provider/dashboard';
  static const String providerProfile = '/provider/profile';
  static const String providerReviews = '/provider/dashboard/reviews';
  static const String branches = '/provider/branches';
  static const String createBranch = '/provider/branches';
  static String branchDetails(String branchId) => '/provider/branches/$branchId';
  static String promoteBranch(String branchId) =>
      '/provider/branches/$branchId/primary';
  static String deleteBranch(String branchId) =>
      '/provider/branches/$branchId';
  static String deleteDashboardService(String serviceId) =>
      '/provider/dashboard/services/$serviceId';
  static String deleteService(String serviceId) =>
      '/provider/dashboard/services/$serviceId';

  /// Resolves full URL for server-uploaded storage files
  static String storageUrl(String path) {
    if (path.isEmpty) return '';
    var clean = path.trim();

    // Preserve local device file paths as-is
    if (clean.startsWith('/data/') ||
        clean.startsWith('/storage/emulated/') ||
        clean.startsWith('file://') ||
        clean.startsWith('content://') ||
        RegExp(r'^[a-zA-Z]:[/\\]').hasMatch(clean)) {
      return clean;
    }

    // Prefer the returned URL when available; do not incorrectly construct a URL if the API already supplies one.
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      // Upgrade cleartext HTTP on relaxplzz.com to HTTPS
      if (clean.startsWith('http://relaxplzz.com')) {
        clean = clean.replaceFirst('http://', 'https://');
      }
      // If already formatted with /storage/app/public/, return it
      if (clean.contains('/storage/app/public/')) {
        return clean;
      }
      // On relaxplzz.com LiteSpeed hosting, physical files are served from /storage/app/public/
      if (clean.contains('relaxplzz.com/yatracare/public/storage/')) {
        return clean.replaceFirst(
          'relaxplzz.com/yatracare/public/storage/',
          'relaxplzz.com/yatracare/storage/app/public/',
        );
      }
      if (clean.contains('relaxplzz.com/yatracare/storage/')) {
        return clean.replaceFirst(
          'relaxplzz.com/yatracare/storage/',
          'relaxplzz.com/yatracare/storage/app/public/',
        );
      }
      if (clean.contains('relaxplzz.com/public/storage/')) {
        return clean.replaceFirst(
          'relaxplzz.com/public/storage/',
          'relaxplzz.com/yatracare/storage/app/public/',
        );
      }
      if (clean.contains('relaxplzz.com/storage/')) {
        return clean.replaceFirst(
          'relaxplzz.com/storage/',
          'relaxplzz.com/yatracare/storage/app/public/',
        );
      }
      // If it's a localhost / 127.0.0.1 / 10.0.2.2 emulator address, extract relative storage path
      if (clean.contains('localhost') ||
          clean.contains('127.0.0.1') ||
          clean.contains('10.0.2.2')) {
        final storageIdx = clean.indexOf('/storage/');
        if (storageIdx != -1) {
          clean = clean.substring(storageIdx + 9);
        } else {
          final publicIdx = clean.indexOf('/public/');
          if (publicIdx != -1) {
            clean = clean.substring(publicIdx + 8);
          }
        }
      } else {
        return clean;
      }
    }

    // Strip leading slashes and any 'public/', 'storage/', 'app/public/' prefix
    while (clean.startsWith('/')) {
      clean = clean.substring(1);
    }
    if (clean.startsWith('public/storage/')) {
      clean = clean.substring(15);
    }
    if (clean.startsWith('storage/app/public/')) {
      clean = clean.substring(19);
    }
    if (clean.startsWith('app/public/')) {
      clean = clean.substring(11);
    }
    if (clean.startsWith('public/')) {
      clean = clean.substring(7);
    }
    if (clean.startsWith('storage/')) {
      clean = clean.substring(8);
    }

    return 'https://relaxplzz.com/yatracare/storage/app/public/$clean';
  }

  // Workshop Endpoints
  static const String workshopBusinessDetails = '/workshop/business-details';

  // Fuel Endpoints
  static const String fuelBusinessDetails = '/fuel/business-details';

  // Taxi Service Endpoints
  static const String taxiBusinessDetails = '/taxi-service/business-details';

  // Doorstep Service Endpoints
  static const String doorstepBusinessDetails =
      '/doorstep-service/business-details';

  // Towing Endpoints
  static const String towingBusinessDetails = '/towing/business-details';

  // Service Station Endpoints
  static const String serviceStationBusinessDetails =
      '/service-station/business-details';

  // Pollution Check Endpoints
  static const String pollutionCheckBusinessDetails =
      '/pollution-check/business-details';

  // Marketplace Endpoints
  static const String marketPlaceBusinessDetails =
      '/market-place/business-details';

  // Vehicle Scrap Endpoints
  static const String vehicleScrapBusinessDetails =
      '/vehicle-scrap/business-details';

  // Ambulance Endpoints
  static const String ambulanceBusinessDetails = '/ambulance/business-details';

  // Rental Endpoints
  static const String rentalBusinessDetails = '/rental/business-details';

  // Tyre Repair Endpoints
  static const String tyreRepairBusinessDetails =
      '/tyre-repair/business-details';

  // Vehicle Care Endpoints
  static const String vehicleCareBusinessDetails =
      '/vehicle-care/business-details';

  // Parking Endpoints
  static const String parkingBusinessDetails = '/parking/business-details';

  // Accessories Endpoints
  static const String accessoriesBusinessDetails =
      '/accessories/business-details';

  // EV Charging Endpoints
  static const String evChargingBusinessDetails =
      '/ev-charging/business-details';

  // Vehicle Detailing Endpoints
  static const String vehicleDetailingBusinessDetails =
      '/vehicle-detailing/business-details';

  // Mechanic Endpoints
  static const String mechanicDashboard = '/mechanic/dashboard';
  static const String mechanicProfile = '/mechanic/profile';
  static const String mechanicSpecialization = '/mechanic/specialization';
  static const String mechanicStatus = '/mechanic/status';

  // Driver Endpoints
  static const String driverDashboard = '/driver/dashboard';
  static const String driverProfile = '/driver/profile';
  static const String driverStatus = '/driver/status';

  /// Resolves the dedicated business details GET/POST endpoint path for a category.
  static String? getBusinessDetailsEndpoint(String categoryId) {
    final normalized = categoryId
        .toLowerCase()
        .trim()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    switch (normalized) {
      case 'workshop':
      case 'mechanic':
        return workshopBusinessDetails;
      case 'fuel':
        return fuelBusinessDetails;
      case 'taxi_service':
      case 'call_taxi':
      case 'taxi':
        return taxiBusinessDetails;
      case 'doorstep_service':
      case 'doorstep':
        return doorstepBusinessDetails;
      case 'towing':
        return towingBusinessDetails;
      case 'service_station':
        return serviceStationBusinessDetails;
      case 'ev_charging':
        return evChargingBusinessDetails;
      case 'vehicle_detailing':
      case 'detailing':
        return vehicleDetailingBusinessDetails;
      case 'pollution_check':
      case 'pollution':
        return pollutionCheckBusinessDetails;
      case 'market_place':
      case 'marketing_place':
      case 'marketplace':
        return marketPlaceBusinessDetails;
      case 'vehicle_scrap':
      case 'scrap':
        return vehicleScrapBusinessDetails;
      case 'ambulance':
        return ambulanceBusinessDetails;
      case 'rental':
      case 'rentals':
        return rentalBusinessDetails;
      case 'tyre_repair':
      case 'tyre':
        return tyreRepairBusinessDetails;
      case 'vehicle_care':
        return vehicleCareBusinessDetails;
      case 'parking':
        return parkingBusinessDetails;
      case 'accessories':
        return accessoriesBusinessDetails;
      default:
        return null;
    }
  }
}
