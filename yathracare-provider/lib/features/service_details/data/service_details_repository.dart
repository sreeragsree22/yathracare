import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/service_details/data/models/brand_item_model.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_details_model.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_offered_item_model.dart';

abstract interface class ServiceDetailsRepository {
  ServiceDetailsModel getServiceDetails({
    String? serviceId,
    String? categoryId,
    String? branchId,
    String? effectiveBranchId,
    ServiceItemModel? serviceItem,
    ServiceBusinessDetailsModel? onboardingDetails,
    BranchModel? branch,
    List<BranchModel>? allBranches,
    List<String>? photos,
  });

  Future<List<String>> getServicePhotos({
    required String serviceId,
    required String branchId,
  });

  Future<bool> deleteService(String serviceId);
}

class ApiServiceDetailsRepository implements ServiceDetailsRepository {
  const ApiServiceDetailsRepository();

  /// Identifies which of the services officially support "Services Offered".
  /// Only categories with actual catalog capabilities support Services Offered.
  static bool supportsServicesOffered(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
      case ServiceIdentifiers.tyreRepair:
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.doorstepService:
      case ServiceIdentifiers.towing:
      case ServiceIdentifiers.serviceStation:
      case ServiceIdentifiers.vehicleDetailing:
        return true;
      default:
        return false;
    }
  }

  /// Identifies which of the services officially support "About / Description".
  static bool supportsAbout(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
      case ServiceIdentifiers.doorstepService:
      case ServiceIdentifiers.serviceStation:
      case ServiceIdentifiers.vehicleDetailing:
      case ServiceIdentifiers.pollutionCheck:
      case ServiceIdentifiers.marketplace:
      case ServiceIdentifiers.tyreRepair:
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.accessories:
        return true;
      default:
        return false;
    }
  }

  /// Identifies which of the services officially support "Brands".
  static bool supportsBrands(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
      case ServiceIdentifiers.taxiService:
      case ServiceIdentifiers.serviceStation:
      case ServiceIdentifiers.vehicleDetailing:
      case ServiceIdentifiers.marketplace:
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.accessories:
      case ServiceIdentifiers.rental:
      case ServiceIdentifiers.tyreRepair:
        return true;
      default:
        return false;
    }
  }

  /// Identifies which of the services officially support "Vehicles Supported / Serviced".
  static bool supportsVehicles(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
      case ServiceIdentifiers.taxiService:
      case ServiceIdentifiers.doorstepService:
      case ServiceIdentifiers.towing:
      case ServiceIdentifiers.serviceStation:
      case ServiceIdentifiers.vehicleDetailing:
      case ServiceIdentifiers.marketplace:
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.parking:
      case ServiceIdentifiers.accessories:
      case ServiceIdentifiers.tyreRepair:
        return true;
      default:
        return false;
    }
  }

  /// Identifies which of the services officially support "Years of Experience".
  static bool supportsYearsOfExperience(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
      case ServiceIdentifiers.doorstepService:
      case ServiceIdentifiers.vehicleDetailing:
      case ServiceIdentifiers.pollutionCheck:
      case ServiceIdentifiers.tyreRepair:
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.accessories:
      case ServiceIdentifiers.towing:
        return true;
      default:
        return false;
    }
  }

  /// Identifies which of the services officially support "Customers Served".
  static bool supportsCustomersServed(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    return normalized == ServiceIdentifiers.workshop;
  }

  /// Identifies which of the services officially support "Languages Known".
  static bool supportsLanguages(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.vehicleDetailing:
      case ServiceIdentifiers.pollutionCheck:
      case ServiceIdentifiers.marketplace:
      case ServiceIdentifiers.tyreRepair:
      case ServiceIdentifiers.vehicleCare:
        return true;
      default:
        return false;
    }
  }

  /// Identifies which of the services officially support "Payment Methods".
  static bool supportsPaymentMethods(String categoryId) {
    final normalized = ServiceIdentifiers.normalize(categoryId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
      case ServiceIdentifiers.towing:
      case ServiceIdentifiers.vehicleScrap:
      case ServiceIdentifiers.taxiService:
        return true;
      default:
        return false;
    }
  }

  @override
  ServiceDetailsModel getServiceDetails({
    String? serviceId,
    String? categoryId,
    String? branchId,
    String? effectiveBranchId,
    ServiceItemModel? serviceItem,
    ServiceBusinessDetailsModel? onboardingDetails,
    BranchModel? branch,
    List<BranchModel>? allBranches,
    List<String>? photos,
  }) {
    final effectiveCatId = categoryId ??
        (serviceItem != null
            ? ServiceIdentifiers.normalize(serviceItem.category)
            : ServiceIdentifiers.workshop);

    final resolvedBranchId =
        branchId ?? effectiveBranchId ?? branch?.id ?? 'branch_1';
    final effectiveBranchName = branch?.name.isNotEmpty == true
        ? branch!.name
        : (resolvedBranchId == 'branch_1' ? 'Main Branch' : 'Sub Branch');

    // 1. Business Name & Service Title (never hardcoded mock)
    String serviceName = '';
    if (onboardingDetails != null &&
        onboardingDetails.businessName.trim().isNotEmpty) {
      serviceName = onboardingDetails.businessName.trim();
    } else if (serviceItem != null &&
        serviceItem.name.trim().isNotEmpty) {
      serviceName = serviceItem.name.trim();
    } else if (branch != null && branch.name.trim().isNotEmpty) {
      serviceName = branch.name.trim();
    } else {
      serviceName = ServiceIdentifiers.getDisplayName(effectiveCatId);
    }

    // 2. Hero Banner Path
    final heroBanner = AppImages.getHeroBannerForService(effectiveCatId);

    // 3. Description (never hardcoded mock)
    String description = '';
    if (onboardingDetails != null &&
        onboardingDetails.about.trim().isNotEmpty) {
      description = onboardingDetails.about.trim();
    }

    // 4. Location Text
    String locationText = '';
    if (branch != null && branch.address.trim().isNotEmpty) {
      locationText = branch.address.trim();
    } else if (onboardingDetails != null &&
        onboardingDetails.address.trim().isNotEmpty) {
      locationText = onboardingDetails.address.trim();
    } else if (serviceItem != null && serviceItem.location.trim().isNotEmpty) {
      locationText = serviceItem.location.trim();
    }

    // 5. Working Hours / Status
    String statusText = '';
    if (branch != null && branch.workingHours.trim().isNotEmpty) {
      statusText = 'Hours: ${branch.workingHours.trim()}';
    } else if (onboardingDetails != null &&
        onboardingDetails.workingHours.trim().isNotEmpty) {
      statusText = 'Hours: ${onboardingDetails.workingHours.trim()}';
    }

    final hasServicesOffered = supportsServicesOffered(effectiveCatId);

    // 6. Brands & Supported Vehicles (Resolved first so they can be filtered from Services Offered)
    final brands = _buildBrands(onboardingDetails, effectiveCatId);
    final supportedVehicles = supportsVehicles(effectiveCatId)
        ? (onboardingDetails?.supportedVehicleTypes ?? const <String>[])
        : const <String>[];

    // 7. Services Offered List:
    // Strictly prioritize actual backend capability data from serviceItem.servicesOffered or onboardingDetails.servicesOffered
    // Filter out duplicate brand names, vehicle types, and category names.
    final List<ServiceOfferedItemModel> servicesOffered;
    if (!hasServicesOffered) {
      servicesOffered = const <ServiceOfferedItemModel>[];
    } else {
      final rawCandidates = <String>[];
      if (serviceItem != null && serviceItem.servicesOffered.isNotEmpty) {
        rawCandidates.addAll(serviceItem.servicesOffered);
      } else if (onboardingDetails != null && onboardingDetails.servicesOffered.isNotEmpty) {
        rawCandidates.addAll(onboardingDetails.servicesOffered);
      }

      final catDisplayName = ServiceIdentifiers.getDisplayName(effectiveCatId).toLowerCase();
      final catSlug = effectiveCatId.toLowerCase();
      final lowerVehicles = supportedVehicles.map((v) => v.toLowerCase().trim()).toSet();
      final lowerBrands = brands.map((b) => b.name.toLowerCase().trim()).toSet();

      final filteredCandidates = <String>[];
      for (final raw in rawCandidates) {
        final t = raw.trim();
        final lower = t.toLowerCase();
        if (t.isEmpty) continue;
        // Exclude category names and aliases (e.g., 'Accessories Service', 'Accessories')
        if (lower == catDisplayName ||
            lower == catSlug ||
            lower == '$catDisplayName service' ||
            lower == '${catSlug} service' ||
            lower == '${catDisplayName}s service') {
          continue;
        }
        // Exclude vehicle supported types
        if (lowerVehicles.contains(lower) || _isKnownVehicleType(lower)) {
          continue;
        }
        // Exclude brand names
        if (lowerBrands.contains(lower)) {
          continue;
        }
        if (!filteredCandidates.contains(t)) {
          filteredCandidates.add(t);
        }
      }

      servicesOffered = filteredCandidates
          .map((title) => ServiceOfferedItemModel(
                id: 'so_${title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}',
                title: title,
                price: serviceItem?.price,
                iconSvgPath: _resolveServiceIconSvg(title, effectiveCatId),
              ))
          .toList();
    }

    // 8. Photos: Use real uploaded photos
    final effectivePhotos = photos ?? const <String>[];

    // 9. Build categorySpecificFields strictly according to 17-category specification
    final categoryFields = <String, dynamic>{};
    if (onboardingDetails != null) {
      switch (effectiveCatId) {
        case ServiceIdentifiers.workshop:
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          if (onboardingDetails.customersServed != null &&
              onboardingDetails.customersServed! > 0) {
            categoryFields['customers_served'] =
                onboardingDetails.customersServed;
          }
          if (onboardingDetails.paymentMethods.isNotEmpty) {
            categoryFields['payment_methods'] =
                onboardingDetails.paymentMethods;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.serviceArea.trim().isNotEmpty) {
            categoryFields['service_radius'] =
                onboardingDetails.serviceArea.trim();
          }
          break;

        case ServiceIdentifiers.fuel:
          if (onboardingDetails.availableFuelTypes.isNotEmpty) {
            categoryFields['fuel_types'] =
                onboardingDetails.availableFuelTypes;
          }
          if (onboardingDetails.amenities.isNotEmpty) {
            categoryFields['station_amenities'] = onboardingDetails.amenities;
          }
          if (onboardingDetails.stationHighlights.isNotEmpty) {
            categoryFields['station_highlights'] =
                onboardingDetails.stationHighlights;
          }
          if (onboardingDetails.reorderFuelAvailable) {
            categoryFields['pre_order_fuel_available'] = true;
          }
          break;

        case ServiceIdentifiers.taxiService:
          if (onboardingDetails.availableVehicleTypes.isNotEmpty) {
            categoryFields['vehicle_types'] =
                onboardingDetails.availableVehicleTypes;
          }
          if (onboardingDetails.taxiVehicles.isNotEmpty) {
            categoryFields['taxi_fleet_details'] = onboardingDetails
                .taxiVehicles
                .map((v) => {
                      'model_name': v.modelName,
                      'registration_number': v.carNumber,
                      'vehicle_category': v.vehicleType,
                      'seating_capacity': v.seatingCapacity,
                    })
                .toList();
          }
          if (onboardingDetails.paymentMethods.isNotEmpty) {
            categoryFields['payment_methods'] =
                onboardingDetails.paymentMethods;
          }
          break;

        case ServiceIdentifiers.doorstepService:
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          break;

        case ServiceIdentifiers.towing:
          categoryFields['valid_commercial_towing_license'] =
              onboardingDetails.isLicensed;
          categoryFields['fully_insured_transit_service'] =
              onboardingDetails.isInsured;
          categoryFields['live_support_24x7'] =
              onboardingDetails.has24x7LiveSupport;
          categoryFields['no_hidden_charges_guarantee'] =
              onboardingDetails.noHiddenCharges;
          if (onboardingDetails.paymentMethods.isNotEmpty) {
            categoryFields['payment_methods'] =
                onboardingDetails.paymentMethods;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          break;

        case ServiceIdentifiers.serviceStation:
          if (onboardingDetails.serviceArea.trim().isNotEmpty) {
            categoryFields['service_radius'] =
                onboardingDetails.serviceArea.trim();
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          break;

        case ServiceIdentifiers.evCharging:
          if (onboardingDetails.totalEvSlots != null) {
            categoryFields['total_ev_slots'] = onboardingDetails.totalEvSlots;
          }
          if (onboardingDetails.availableEvSlots != null) {
            categoryFields['available_ev_slots'] =
                onboardingDetails.availableEvSlots;
          }
          if (onboardingDetails.amenities.isNotEmpty) {
            categoryFields['station_amenities'] = onboardingDetails.amenities;
          }
          if (onboardingDetails.stationHighlights.isNotEmpty) {
            categoryFields['station_highlights'] =
                onboardingDetails.stationHighlights;
          }
          break;

        case ServiceIdentifiers.vehicleDetailing:
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.languages.isNotEmpty) {
            categoryFields['languages_known'] = onboardingDetails.languages;
          }
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          break;

        case ServiceIdentifiers.pollutionCheck:
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          if (onboardingDetails.languages.isNotEmpty) {
            categoryFields['languages_known'] = onboardingDetails.languages;
          }
          break;

        case ServiceIdentifiers.marketplace:
          if (onboardingDetails.popularVehicles.isNotEmpty) {
            categoryFields['popular_vehicles'] = onboardingDetails
                .popularVehicles
                .map((v) => {
                      'model_name': v.name,
                      'body_type': v.category,
                      'fuel_type': v.fuelType,
                    })
                .toList();
          }
          if (onboardingDetails.availableVehicleTypes.isNotEmpty) {
            categoryFields['available_vehicle_types'] =
                onboardingDetails.availableVehicleTypes;
          }
          if (onboardingDetails.whyChoose.isNotEmpty) {
            categoryFields['why_choose_us'] = onboardingDetails.whyChoose;
          }
          if (onboardingDetails.deliveryAvailable) {
            categoryFields['vehicle_home_delivery_available'] = true;
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.languages.isNotEmpty) {
            categoryFields['languages_known'] = onboardingDetails.languages;
          }
          break;

        case ServiceIdentifiers.vehicleScrap:
          categoryFields['government_registered_facility'] =
              onboardingDetails.isRegistered;
          categoryFields['license_verified'] = onboardingDetails.isLicensed;
          categoryFields['expert_staff_and_technicians'] =
              onboardingDetails.hasExpertStaff;
          categoryFields['live_support_24x7'] =
              onboardingDetails.has24x7LiveSupport;
          categoryFields['no_hidden_charges_guarantee'] =
              onboardingDetails.noHiddenCharges;
          categoryFields['free_pickup_service'] =
              onboardingDetails.isPickupAvailable;
          if (onboardingDetails.paymentMethods.isNotEmpty) {
            categoryFields['payment_methods'] =
                onboardingDetails.paymentMethods;
          }
          break;

        case ServiceIdentifiers.ambulance:
          final ambTypes = onboardingDetails.ambulanceTypes.isNotEmpty
              ? onboardingDetails.ambulanceTypes
              : (onboardingDetails.rawServiceData['ambulance_types']
                          as List<dynamic>? ??
                      const [])
                  .map((e) => e.toString().trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
          if (ambTypes.isNotEmpty) {
            categoryFields['ambulance_types'] = ambTypes;
          }

          final sOffered = onboardingDetails.servicesOffered.isNotEmpty
              ? onboardingDetails.servicesOffered
              : (onboardingDetails.rawServiceData['services_offered']
                          as List<dynamic>? ??
                      const [])
                  .map((e) => e.toString().trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
          if (sOffered.isNotEmpty) {
            categoryFields['services_offered'] = sOffered;
          }

          categoryFields['is_24x7_available'] =
              onboardingDetails.is24x7Available ||
                  onboardingDetails.rawServiceData['is_24x7_available'] ==
                      true ||
                  onboardingDetails.rawServiceData['is_24x7_available'] == 1 ||
                  onboardingDetails.rawServiceData['is_24x7_available'] ==
                      'true';

          final sRadius = (onboardingDetails.serviceRadius?.isNotEmpty == true)
              ? onboardingDetails.serviceRadius!
              : (onboardingDetails.rawServiceData['service_radius']
                          ?.toString()
                          .isNotEmpty ==
                      true
                  ? onboardingDetails.rawServiceData['service_radius']
                      .toString()
                  : (onboardingDetails.serviceArea.isNotEmpty
                      ? onboardingDetails.serviceArea
                      : onboardingDetails.rawServiceData['service_area']
                          ?.toString()));
          if (sRadius != null && sRadius.isNotEmpty) {
            categoryFields['service_radius'] = sRadius;
          }

          final sArea = onboardingDetails.serviceArea.isNotEmpty
              ? onboardingDetails.serviceArea
              : onboardingDetails.rawServiceData['service_area']?.toString();
          if (sArea != null && sArea.isNotEmpty && sArea != sRadius) {
            categoryFields['service_area'] = sArea;
          }
          break;

        case ServiceIdentifiers.rental:
          final carMap = <String, dynamic>{};
          if (onboardingDetails.availableCarTypes.isNotEmpty) {
            carMap['available_car_types'] =
                onboardingDetails.availableCarTypes;
          }
          if (onboardingDetails.popularCars.isNotEmpty) {
            carMap['popular_rental_cars'] = onboardingDetails.popularCars
                .map((c) => {
                      'model_name': c.name,
                      'body_type': c.category,
                      'fuel_type': c.fuelType,
                      if (c.pricePerDay != null) 'price_per_day': c.pricePerDay,
                    })
                .toList();
          }
          if (onboardingDetails.carWhyChoose.isNotEmpty) {
            carMap['why_choose_us'] = onboardingDetails.carWhyChoose;
          }
          if (onboardingDetails.carDeliveryAvailable) {
            carMap['vehicle_home_delivery_available'] = true;
          }
          if (carMap.isNotEmpty) {
            categoryFields['car_rental'] = carMap;
          }

          final bikeMap = <String, dynamic>{};
          if (onboardingDetails.availableBikeTypes.isNotEmpty) {
            bikeMap['available_bike_types'] =
                onboardingDetails.availableBikeTypes;
          }
          if (onboardingDetails.popularBikes.isNotEmpty) {
            bikeMap['popular_rental_bikes'] = onboardingDetails.popularBikes
                .map((b) => {
                      'model_name': b.name,
                      'body_type': b.category,
                      'fuel_type': b.fuelType,
                      if (b.pricePerDay != null) 'price_per_day': b.pricePerDay,
                    })
                .toList();
          }
          if (onboardingDetails.bikeWhyChoose.isNotEmpty) {
            bikeMap['why_choose_us'] = onboardingDetails.bikeWhyChoose;
          }
          if (onboardingDetails.bikeDeliveryAvailable) {
            bikeMap['vehicle_home_delivery_available'] = true;
          }
          if (bikeMap.isNotEmpty) {
            categoryFields['bike_rental'] = bikeMap;
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          break;

        case ServiceIdentifiers.tyreRepair:
          if (onboardingDetails.supportedTyreBrands.isNotEmpty) {
            categoryFields['supported_tyre_brands'] =
                onboardingDetails.supportedTyreBrands;
          }
          if (onboardingDetails.jobsCompleted != null) {
            categoryFields['jobs_completed'] = onboardingDetails.jobsCompleted;
          }
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          if (onboardingDetails.languages.isNotEmpty) {
            categoryFields['languages_known'] = onboardingDetails.languages;
          }
          break;

        case ServiceIdentifiers.vehicleCare:
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          if (onboardingDetails.languages.isNotEmpty) {
            categoryFields['languages_known'] = onboardingDetails.languages;
          }
          break;

        case ServiceIdentifiers.parking:
          if (onboardingDetails.totalSlots != null) {
            categoryFields['total_parking_slots'] =
                onboardingDetails.totalSlots;
          }
          if (onboardingDetails.availableSlots != null) {
            categoryFields['available_parking_slots'] =
                onboardingDetails.availableSlots;
          }
          if (onboardingDetails.amenities.isNotEmpty) {
            categoryFields['amenities'] = onboardingDetails.amenities;
          }
          if (onboardingDetails.stationHighlights.isNotEmpty) {
            categoryFields['station_highlights'] =
                onboardingDetails.stationHighlights;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands'] = onboardingDetails.brands;
          }
          break;

        case ServiceIdentifiers.accessories:
          if (onboardingDetails.serviceArea.trim().isNotEmpty) {
            categoryFields['service_radius'] =
                onboardingDetails.serviceArea.trim();
          }
          if (onboardingDetails.brands.isNotEmpty) {
            categoryFields['brands_supported'] = onboardingDetails.brands;
          }
          if (onboardingDetails.supportedVehicleTypes.isNotEmpty) {
            categoryFields['vehicles_supported'] =
                onboardingDetails.supportedVehicleTypes;
          }
          if (onboardingDetails.yearsOfExperience != null &&
              onboardingDetails.yearsOfExperience! > 0) {
            categoryFields['years_of_experience'] =
                onboardingDetails.yearsOfExperience;
          }
          break;
      }

      if (!categoryFields.containsKey('amenities') &&
          !categoryFields.containsKey('station_amenities') &&
          onboardingDetails.amenities.isNotEmpty) {
        categoryFields['amenities'] = onboardingDetails.amenities;
      }
      if (!categoryFields.containsKey('station_highlights') &&
          onboardingDetails.stationHighlights.isNotEmpty) {
        categoryFields['station_highlights'] =
            onboardingDetails.stationHighlights;
      }
      if (!categoryFields.containsKey('total_slots') &&
          !categoryFields.containsKey('total_parking_slots') &&
          onboardingDetails.totalSlots != null) {
        categoryFields['total_slots'] = onboardingDetails.totalSlots;
      }
      if (!categoryFields.containsKey('available_slots') &&
          !categoryFields.containsKey('available_parking_slots') &&
          !categoryFields.containsKey('available_ev_slots') &&
          onboardingDetails.availableSlots != null) {
        categoryFields['available_slots'] = onboardingDetails.availableSlots;
      }

      // Populate universal business and contact info for all categories
      _populateUniversalBusinessAndContactFields(
        categoryFields: categoryFields,
        onboardingDetails: onboardingDetails,
        branch: branch,
        categoryId: effectiveCatId,
      );
    }

    return ServiceDetailsModel(
      serviceId: serviceId ?? 'srv_1',
      serviceName: serviceName,
      category: serviceItem?.category ??
          ServiceIdentifiers.getDisplayName(effectiveCatId),
      categoryId: effectiveCatId,
      branchId: resolvedBranchId,
      branchName: effectiveBranchName,
      heroBannerPath: heroBanner,
      description: supportsAbout(effectiveCatId) ? description : '',
      locationText: locationText,
      statusText: statusText,
      isOpen: serviceItem?.isAvailable ?? true,
      servicesOffered: servicesOffered,
      brands: brands,
      photos: effectivePhotos,
      rating: serviceItem?.rating ?? 0.0,
      reviewsCount: serviceItem?.reviewsCount ?? 0,
      price: serviceItem?.price,
      supportsServicesOffered: hasServicesOffered,
      supportedVehicles: supportedVehicles,
      yearsOfExperience: supportsYearsOfExperience(effectiveCatId)
          ? onboardingDetails?.yearsOfExperience
          : null,
      customersServed: supportsCustomersServed(effectiveCatId)
          ? onboardingDetails?.customersServed
          : null,
      languages: supportsLanguages(effectiveCatId)
          ? (onboardingDetails?.languages ?? const <String>[])
          : const <String>[],
      paymentMethods: supportsPaymentMethods(effectiveCatId)
          ? (onboardingDetails?.paymentMethods ?? const <String>[])
          : const <String>[],
      categorySpecificFields: categoryFields,
    );
  }

  @override
  Future<List<String>> getServicePhotos({
    required String serviceId,
    required String branchId,
  }) async {
    return const <String>[];
  }

  @override
  Future<bool> deleteService(String serviceId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return true;
  }

  static String? _resolveServiceIconSvg(String title, String categoryId) {
    final lower = title.toLowerCase();
    if (lower.contains('wash') || lower.contains('cleaning') || lower.contains('clean')) {
      return AppIcons.carWashSvg;
    }
    if (lower.contains('oil') || lower.contains('lube') || lower.contains('fluid')) {
      return AppIcons.oilChangeSvg;
    }
    if (lower.contains('ceramic')) {
      return AppIcons.ceramicSvg;
    }
    if (lower.contains('ppf') || lower.contains('film') || lower.contains('wrap')) {
      return AppIcons.ppfSvg;
    }
    if (lower.contains('tyre') || lower.contains('tire') || lower.contains('wheel')) {
      return AppIcons.tyreSvg;
    }
    if (lower.contains('puncture')) {
      return AppIcons.punctureSvg;
    }
    if (lower.contains('nitro') || lower.contains('air')) {
      return AppIcons.nitrogenAirSvg;
    }
    if (lower.contains('ac') || lower.contains('cooling')) {
      return AppIcons.acUnitSvg;
    }
    if (lower.contains('engine') || lower.contains('motor')) {
      return AppIcons.engineSvg;
    }
    if (lower.contains('tow') || lower.contains('flatbed')) {
      return AppIcons.carTowingSvg;
    }
    if (lower.contains('accident') || lower.contains('recovery')) {
      return AppIcons.accidentRecoverySvg;
    }
    if (lower.contains('inspect') || lower.contains('repair') || lower.contains('onsite')) {
      return AppIcons.onsiteRepairSvg;
    }
    if (lower.contains('ambulance') || lower.contains('emergency') || lower.contains('icu') || lower.contains('patient')) {
      return AppIcons.ambulanceSvg;
    }

    switch (ServiceIdentifiers.normalize(categoryId)) {
      case ServiceIdentifiers.ambulance:
        return AppIcons.ambulanceSvg;
      case ServiceIdentifiers.vehicleDetailing:
        return AppIcons.ceramicSvg;
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.serviceStation:
        return AppIcons.carWashSvg;
      case ServiceIdentifiers.tyreRepair:
        return AppIcons.tyreSvg;
      case ServiceIdentifiers.towing:
        return AppIcons.carTowingSvg;
      case ServiceIdentifiers.workshop:
      default:
        return AppIcons.generalServiceSvg;
    }
  }

  static void _populateUniversalBusinessAndContactFields({
    required Map<String, dynamic> categoryFields,
    required ServiceBusinessDetailsModel onboardingDetails,
    required BranchModel? branch,
    required String categoryId,
  }) {
    final raw = onboardingDetails.rawServiceData;

    // 1. Business Name
    final businessName = onboardingDetails.businessName.trim().isNotEmpty
        ? onboardingDetails.businessName.trim()
        : (raw['business_name']?.toString().trim().isNotEmpty == true
            ? raw['business_name'].toString().trim()
            : (branch?.name.trim().isNotEmpty == true
                ? branch!.name.trim()
                : ''));
    if (businessName.isNotEmpty &&
        !categoryFields.containsKey('business_name')) {
      categoryFields['business_name'] = businessName;
    }

    // 2. Owner Name
    final ownerName = onboardingDetails.ownerName.trim().isNotEmpty
        ? onboardingDetails.ownerName.trim()
        : (raw['owner_name']?.toString().trim().isNotEmpty == true
            ? raw['owner_name'].toString().trim()
            : '');
    if (ownerName.isNotEmpty && !categoryFields.containsKey('owner_name')) {
      categoryFields['owner_name'] = ownerName;
    }

    // 3. Email
    final email = onboardingDetails.email.trim().isNotEmpty
        ? onboardingDetails.email.trim()
        : (raw['email']?.toString().trim().isNotEmpty == true
            ? raw['email'].toString().trim()
            : '');
    if (email.isNotEmpty && !categoryFields.containsKey('email')) {
      categoryFields['email'] = email;
    }

    // 4. Contact Numbers (deduplicated)
    final rawContacts = onboardingDetails.contactNumbers.isNotEmpty
        ? onboardingDetails.contactNumbers
        : (raw['contact_numbers'] as List<dynamic>? ?? const [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
    final List<String> uniqueContacts = [];
    for (final c in rawContacts) {
      if (c.isNotEmpty && !uniqueContacts.contains(c)) uniqueContacts.add(c);
    }
    final singleContact = onboardingDetails.contactNumber.trim().isNotEmpty
        ? onboardingDetails.contactNumber.trim()
        : (raw['contact_number']?.toString().trim().isNotEmpty == true
            ? raw['contact_number'].toString().trim()
            : (branch?.contactNumber.trim().isNotEmpty == true
                ? branch!.contactNumber.trim()
                : ''));
    if (singleContact.isNotEmpty && !uniqueContacts.contains(singleContact)) {
      uniqueContacts.add(singleContact);
    }
    if (uniqueContacts.isNotEmpty &&
        !categoryFields.containsKey('contact_numbers')) {
      categoryFields['contact_numbers'] = uniqueContacts;
    }

    // 5. WhatsApp Numbers (deduplicated)
    final rawWhatsapps = onboardingDetails.whatsappNumbers.isNotEmpty
        ? onboardingDetails.whatsappNumbers
        : (raw['whatsapp_numbers'] as List<dynamic>? ?? const [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
    final List<String> uniqueWhatsapps = [];
    for (final w in rawWhatsapps) {
      if (w.isNotEmpty && !uniqueWhatsapps.contains(w)) uniqueWhatsapps.add(w);
    }
    final singleWhatsapp = onboardingDetails.whatsappNumber.trim().isNotEmpty
        ? onboardingDetails.whatsappNumber.trim()
        : (raw['whatsapp_number']?.toString().trim().isNotEmpty == true
            ? raw['whatsapp_number'].toString().trim()
            : '');
    if (singleWhatsapp.isNotEmpty &&
        !uniqueWhatsapps.contains(singleWhatsapp)) {
      uniqueWhatsapps.add(singleWhatsapp);
    }
    if (uniqueWhatsapps.isNotEmpty &&
        !categoryFields.containsKey('whatsapp_numbers')) {
      categoryFields['whatsapp_numbers'] = uniqueWhatsapps;
    }

    // 6. Working Days
    final workingDays = onboardingDetails.workingDays.trim().isNotEmpty
        ? onboardingDetails.workingDays.trim()
        : (raw['working_days']?.toString().trim().isNotEmpty == true
            ? raw['working_days'].toString().trim()
            : (branch?.workingDays.trim().isNotEmpty == true
                ? branch!.workingDays.trim()
                : ''));
    if (workingDays.isNotEmpty &&
        !categoryFields.containsKey('working_days')) {
      categoryFields['working_days'] = workingDays;
    }

    // 7. Working Hours
    final workingHours = onboardingDetails.workingHours.trim().isNotEmpty
        ? onboardingDetails.workingHours.trim()
        : (raw['working_hours']?.toString().trim().isNotEmpty == true
            ? raw['working_hours'].toString().trim()
            : (branch?.workingHours.trim().isNotEmpty == true
                ? branch!.workingHours.trim()
                : ''));
    if (workingHours.isNotEmpty &&
        !categoryFields.containsKey('working_hours')) {
      categoryFields['working_hours'] = workingHours;
    }

    // 8. 24x7 Availability
    final has24x7 = onboardingDetails.is24x7Available ||
        raw.containsKey('is_24x7_available') ||
        raw['is_24x7_available'] != null;
    if (has24x7 && !categoryFields.containsKey('is_24x7_available')) {
      categoryFields['is_24x7_available'] =
          onboardingDetails.is24x7Available ||
              raw['is_24x7_available'] == true ||
              raw['is_24x7_available'] == 1 ||
              raw['is_24x7_available'] == '1' ||
              raw['is_24x7_available'] == 'true';
    }

    // 9. Address & Landmark
    final address = onboardingDetails.address.trim().isNotEmpty
        ? onboardingDetails.address.trim()
        : (raw['address']?.toString().trim().isNotEmpty == true
            ? raw['address'].toString().trim()
            : (branch?.address.trim().isNotEmpty == true
                ? branch!.address.trim()
                : ''));
    if (address.isNotEmpty && !categoryFields.containsKey('address')) {
      categoryFields['address'] = address;
    }

    final landmark = onboardingDetails.landmark.trim().isNotEmpty
        ? onboardingDetails.landmark.trim()
        : (raw['landmark']?.toString().trim().isNotEmpty == true
            ? raw['landmark'].toString().trim()
            : (branch?.landmark.trim().isNotEmpty == true
                ? branch!.landmark.trim()
                : ''));
    if (landmark.isNotEmpty && !categoryFields.containsKey('landmark')) {
      categoryFields['landmark'] = landmark;
    }

    // 10. Service Radius / Area
    final serviceRadius =
        (onboardingDetails.serviceRadius?.trim().isNotEmpty == true)
            ? onboardingDetails.serviceRadius!.trim()
            : (raw['service_radius']?.toString().trim().isNotEmpty == true
                ? raw['service_radius'].toString().trim()
                : (onboardingDetails.serviceArea.trim().isNotEmpty
                    ? onboardingDetails.serviceArea.trim()
                    : (raw['service_area']?.toString().trim().isNotEmpty == true
                        ? raw['service_area'].toString().trim()
                        : '')));
    if (serviceRadius.isNotEmpty &&
        !categoryFields.containsKey('service_radius') &&
        (categoryId == ServiceIdentifiers.ambulance ||
            ServiceIdentifiers.requiresServiceArea(categoryId))) {
      categoryFields['service_radius'] = serviceRadius;
    }
  }

  List<BrandItemModel> _buildBrands(
      ServiceBusinessDetailsModel? onboardingDetails,
      [String? categoryId]) {
    if (categoryId != null && !supportsBrands(categoryId)) {
      return const <BrandItemModel>[];
    }
    if (onboardingDetails != null) {
      final allBrandNames = <String>[];
      if (onboardingDetails.brands.isNotEmpty) {
        allBrandNames.addAll(onboardingDetails.brands);
      }
      if (onboardingDetails.supportedTyreBrands.isNotEmpty) {
        allBrandNames.addAll(onboardingDetails.supportedTyreBrands);
      }
      if (allBrandNames.isNotEmpty) {
        return allBrandNames.toSet().map((brandName) {
          final logoAsset = AppImages.getBrandLogo(brandName);
          return BrandItemModel(
            name: brandName,
            logoAssetPath: logoAsset,
            isCustom: logoAsset == null,
          );
        }).toList();
      }
    }
    return const <BrandItemModel>[];
  }
  static bool _isKnownVehicleType(String text) {
    final clean = text.toLowerCase().trim();
    return clean.contains('wheeler') ||
        clean.contains('bike') ||
        clean == 'car' ||
        (clean.contains('car') && (clean.contains('four') || clean.contains('4'))) ||
        (clean.contains('auto') && (clean.contains('three') || clean.contains('3'))) ||
        clean.contains('bus') ||
        clean.contains('truck') ||
        clean.contains('commercial vehicle') ||
        clean.contains('heavy vehicle') ||
        clean.contains('electric vehicle') ||
        clean == '2_wheeler' ||
        clean == '4_wheeler' ||
        clean == '3_wheeler' ||
        clean == 'heavy' ||
        clean == 'commercial' ||
        clean == 'ev';
  }
}

// Preserve backwards-compatible alias
typedef MockServiceDetailsRepository = ApiServiceDetailsRepository;
