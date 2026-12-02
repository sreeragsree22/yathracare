import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/utils/image_url_normalizer.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/fuel/data/models/fuel_station_model.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/doorstep/data/models/doorstep_service_model.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/service_station/data/models/service_station_model.dart';
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/vehicle_details/data/models/vehicle_detail_model.dart';
import 'package:yathra_care/features/pollution_check/data/models/pollution_check_model.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';
import 'package:yathra_care/features/vehicle_care/data/models/vehicle_care_model.dart';
import 'package:yathra_care/features/parking/data/models/parking_spot_model.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';

class CategoryBranchUserLocation {
  final double latitude;
  final double longitude;

  const CategoryBranchUserLocation({
    required this.latitude,
    required this.longitude,
  });

  factory CategoryBranchUserLocation.fromJson(Map<String, dynamic> json) {
    return CategoryBranchUserLocation(
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };
}

class CategoryBranchItemModel {
  final String id;
  final String branchId;
  final String providerId;
  final String name;
  final String categoryBadge;
  final String categorySlug;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final bool isVerified;
  final double? distanceKm;
  final String distanceText;
  final String etaText;
  final String locationText;
  final String contactNumber;
  final String servicesSummary;
  final List<String> vehicleTypesAvailable;
  final String? rentalCategory;
  final String workingDays;
  final String workingHours;
  final String closesAtText;

  const CategoryBranchItemModel({
    required this.id,
    required this.branchId,
    required this.providerId,
    required this.name,
    required this.categoryBadge,
    required this.categorySlug,
    this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.isOpen,
    required this.isVerified,
    this.distanceKm,
    required this.distanceText,
    required this.etaText,
    required this.locationText,
    required this.contactNumber,
    required this.servicesSummary,
    this.vehicleTypesAvailable = const [],
    this.rentalCategory,
    this.workingDays = '',
    this.workingHours = '',
    this.closesAtText = '',
  });

  factory CategoryBranchItemModel.fromJson(Map<String, dynamic> json) {
    final branchId = (json['branch_id'] ?? json['id'])?.toString() ?? '';
    final id = (json['id'] ?? json['branch_id'])?.toString() ?? branchId;
    final providerId = json['provider_id']?.toString() ?? '';
    final name = json['name']?.toString() ?? '';
    final categoryBadge = json['category_badge']?.toString() ?? '';
    final categorySlug = json['category_slug']?.toString() ?? '';
    final imageUrl = (json['image_url'] ??
            json['photo'] ??
            json['image'] ??
            json['thumbnail_url'])
        ?.toString();
    final rating = (json['rating'] as num?)?.toDouble() ?? 0.0;
    final reviewCount = (json['review_count'] as num?)?.toInt() ?? 0;
    final isOpen = json['is_open'] == true ||
        json['is_open'] == 1 ||
        json['is_open'] == '1' ||
        json['is_open'] == 'true';
    final isVerified = json['is_verified'] == true ||
        json['is_verified'] == 1 ||
        json['is_verified'] == '1' ||
        json['is_verified'] == 'true';
    final distanceKm = (json['distance_km'] as num?)?.toDouble() ??
        (json['distance'] is num ? (json['distance'] as num).toDouble() : null);
    final distanceText = (json['distance_text'] ??
            json['distance_formatted'] ??
            (json['distance'] is String ? json['distance'] : null))
        ?.toString() ??
        (distanceKm != null ? '${distanceKm.toStringAsFixed(1)} km away' : 'Nearby');
    final etaText = json['eta_text']?.toString() ?? '';
    final locationText = json['location_text']?.toString() ?? '';
    final contactNumber = json['contact_number']?.toString() ?? '';
    final servicesSummary = json['services_summary']?.toString() ?? '';

    final rawVehicleTypes = json['vehicle_types_available'] ??
        json['vehicle_types'] ??
        json['available_vehicle_types'] ??
        json['types_available'];
    final List<String> vehicleTypesAvailable;
    if (rawVehicleTypes is List) {
      vehicleTypesAvailable = rawVehicleTypes
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (rawVehicleTypes is String && rawVehicleTypes.trim().isNotEmpty) {
      vehicleTypesAvailable = rawVehicleTypes
          .split(RegExp(r'[,•|]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else {
      vehicleTypesAvailable = const [];
    }

    final rentalCategory = json['rental_category']?.toString().trim();
    final timingsMap = json['timings'] is Map ? json['timings'] as Map : null;
    final workingDays = (json['working_days'] ??
                json['working_days_text'] ??
                timingsMap?['working_days'] ??
                timingsMap?['working_days_text'])
            ?.toString()
            .trim() ??
        '';
    final workingHours = (json['working_hours'] ??
                json['working_hours_text'] ??
                json['opening_hours'] ??
                timingsMap?['working_hours'] ??
                timingsMap?['working_hours_text'])
            ?.toString()
            .trim() ??
        '';
    final closesAtText = (json['closes_at_text'] ??
                timingsMap?['closes_at_text'])
            ?.toString()
            .trim() ??
        '';

    return CategoryBranchItemModel(
      id: id,
      branchId: branchId,
      providerId: providerId,
      name: name,
      categoryBadge: categoryBadge,
      categorySlug: categorySlug,
      imageUrl: imageUrl,
      rating: rating,
      reviewCount: reviewCount,
      isOpen: isOpen,
      isVerified: isVerified,
      distanceKm: distanceKm,
      distanceText: distanceText,
      etaText: etaText,
      locationText: locationText,
      contactNumber: contactNumber,
      servicesSummary: servicesSummary,
      vehicleTypesAvailable: vehicleTypesAvailable,
      rentalCategory: rentalCategory,
      workingDays: workingDays,
      workingHours: workingHours,
      closesAtText: closesAtText,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'provider_id': providerId,
        'name': name,
        'category_badge': categoryBadge,
        'category_slug': categorySlug,
        'image_url': imageUrl,
        'rating': rating,
        'review_count': reviewCount,
        'is_open': isOpen,
        'is_verified': isVerified,
        'distance_km': distanceKm,
        'distance_text': distanceText,
        'eta_text': etaText,
        'location_text': locationText,
        'contact_number': contactNumber,
        'services_summary': servicesSummary,
        'vehicle_types_available': vehicleTypesAvailable,
        'rental_category': rentalCategory,
        'working_days': workingDays,
        'working_hours': workingHours,
      };

  CategoryBranchItemModel copyWith({
    String? id,
    String? branchId,
    String? providerId,
    String? name,
    String? categoryBadge,
    String? categorySlug,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    bool? isOpen,
    bool? isVerified,
    double? distanceKm,
    String? distanceText,
    String? etaText,
    String? locationText,
    String? contactNumber,
    String? servicesSummary,
    List<String>? vehicleTypesAvailable,
    String? rentalCategory,
  }) {
    return CategoryBranchItemModel(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      providerId: providerId ?? this.providerId,
      name: name ?? this.name,
      categoryBadge: categoryBadge ?? this.categoryBadge,
      categorySlug: categorySlug ?? this.categorySlug,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOpen: isOpen ?? this.isOpen,
      isVerified: isVerified ?? this.isVerified,
      distanceKm: distanceKm ?? this.distanceKm,
      distanceText: distanceText ?? this.distanceText,
      etaText: etaText ?? this.etaText,
      locationText: locationText ?? this.locationText,
      contactNumber: contactNumber ?? this.contactNumber,
      servicesSummary: servicesSummary ?? this.servicesSummary,
      vehicleTypesAvailable: vehicleTypesAvailable ?? this.vehicleTypesAvailable,
      rentalCategory: rentalCategory ?? this.rentalCategory,
    );
  }

  List<String> get servicesList => servicesSummary
      .split(RegExp(r'[,•|]'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  String get effectiveImage {
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      final normalized = normalizeImageUrl(imageUrl!.trim());
      if (normalized != null && normalized.isNotEmpty) {
        return normalized;
      }
    }
    return '';
  }

  // Adapters to Domain Models
  WorkshopModel toWorkshopModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.workshopManoda;
    return WorkshopModel(
      id: branchId,
      name: name,
      imagePath: img,
      isVerified: isVerified,
      rating: rating,
      reviewCount: reviewCount,
      isOpen: isOpen,
      servicesOffered: servicesSummary,
      locationText: locationText,
      distanceText: distanceText,
      etaText: etaText,
      phoneNumber: contactNumber,
    );
  }

  FuelStationModel toFuelStationModel() {
    final effectiveImg = effectiveImage.isNotEmpty ? effectiveImage : AppImages.oil;
    return FuelStationModel(
      id: branchId,
      name: name,
      logoPath: effectiveImg,
      imagePath: effectiveImg,
      rating: rating,
      reviewCount: reviewCount,
      isOpen: isOpen,
      isOpenText: isOpen ? 'Open Now' : 'Closed',
      distanceText: distanceText,
      etaText: etaText,
      locationText: locationText,
      amenities: const [],
      highlights: const [],
      availableFuelTypes: const [],
      phoneNumber: contactNumber,
    );
  }

  TaxiModel toTaxiModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.car;
    return TaxiModel(
      id: branchId,
      name: name,
      rating: rating,
      category: categoryBadge.isNotEmpty ? categoryBadge : 'Sedan',
      seatsCount: 4,
      distanceText: distanceText,
      etaText: etaText,
      imagePath: img,
      driverName: name,
      isAvailable: isOpen,
      locationText: locationText,
      phoneNumber: contactNumber,
    );
  }

  DoorstepServiceModel toDoorstepServiceModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return DoorstepServiceModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList.isNotEmpty
          ? servicesList
          : const ['Oil Change', 'General Service', 'Battery Check'],
      isOpen: isOpen,
      openingHours: '08:00 AM - 08:00 PM',
      priceStartsFrom: 0.0,
      priceMatrix: const {},
      amenities: const ['Doorstep Service', 'Genuine Parts', 'Warranty'],
      highlights: const ['Experienced Mechanics', 'On-time Guarantee'],
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      experience: '',
      workers: '',
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Trusted doorstep service provider.',
      etaText: etaText,
      closesAtText: '',
      isVerified: isVerified,
      supportedBrands: const [],
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Two Wheeler / Bike', 'Four Wheeler / Car'],
      serviceArea: locationText,
      workingDays: '',
      workingHours: '',
    );
  }

  TowingServiceModel toTowingServiceModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.towing;
    return TowingServiceModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      etaText: etaText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList.isNotEmpty
          ? servicesList
          : const ['Flatbed Towing', 'Accident Recovery', 'Wheel Lift'],
      isAvailable: isOpen,
      isFavorite: false,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      startingPrice: 0.0,
      vehiclePrices: const {},
      is24x7: true,
      isTruck: true,
      isCar: true,
      licenseAndInsured: 'Licensed & Insured',
      expertStaff: 'Certified Operators',
      serviceArea: locationText,
      trustBadges: const ['24/7 Available', 'GPS Tracked', 'Fast Response'],
      highlights: const ['Prompt Service', 'Hydraulic Lift Available'],
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Car', 'SUV', 'Two Wheeler', 'Commercial'],
      workingDays: '',
      workingHours: '',
    );
  }

  ServiceStationModel toServiceStationModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return ServiceStationModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList.isNotEmpty
          ? servicesList
          : const ['Full Wash', 'Water Wash', 'Interior Vacuum', 'Underbody Wash'],
      isOpen: isOpen,
      openingHours: '',
      priceStartsFrom: 0.0,
      priceMatrix: const {},
      amenities: const ['Customer Lounge', 'Wi-Fi', 'Restroom'],
      highlights: const ['Professional Wash'],
      isFavorite: false,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      trustBadges: const ['Verified Station'],
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Complete vehicle wash and service station.',
      etaText: etaText,
      closesAtText: '',
      isVerified: isVerified,
      supportedBrands: const [],
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Two Wheeler', 'Four Wheeler / Car', 'SUV'],
    );
  }

  EvChargingStationModel toEvChargingStationModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.evCharging;
    return EvChargingStationModel(
      id: branchId,
      name: name,
      rating: rating,
      reviewCount: reviewCount,
      slotsText: servicesSummary.isNotEmpty ? servicesSummary : 'Charging Slots',
      totalSlots: 0,
      availableSlots: 0,
      locationText: locationText,
      distanceText: distanceText,
      fullAddress: locationText,
      imagePath: img,
      photos: [img],
      isOpen: isOpen,
      timeAway: etaText.isNotEmpty ? etaText : '',
      amenities: const [],
      highlights: const [],
      phoneNumber: contactNumber,
      whatsappNumber: contactNumber,
      isFavorite: false,
    );
  }

  VehicleDetailModel toVehicleDetailModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return VehicleDetailModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList,
      isOpen: isOpen,
      openingHours: '',
      priceStartsFrom: 0.0,
      priceStartsFromPeriod: 'job',
      experience: '',
      jobsCompleted: '',
      workArea: locationText,
      languages: 'English, Malayalam, Hindi',
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Premium vehicle detailing studio.',
      isFavorite: false,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      etaText: etaText,
      closesAtText: '',
      workers: '',
      isVerified: isVerified,
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Car / SUV', 'Luxury Vehicles', 'Bikes'],
      supportedBrands: const [],
      workingDays: workingDays,
      workingHours: workingHours,
    );
  }

  PollutionCheckModel toPollutionCheckModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return PollutionCheckModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList.isNotEmpty
          ? servicesList
          : const ['Petrol Emission Test', 'Diesel Smoke Test', 'CNG Check', 'Green Certificate'],
      isOpen: isOpen,
      openingHours: '',
      priceStartsFrom: 0.0,
      priceStartsFromPeriod: 'test',
      experience: '',
      jobsCompleted: '',
      workArea: locationText,
      workingDays: '',
      workingHours: '',
      languages: 'Malayalam, English, Hindi',
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Authorized Government Pollution Testing Center.',
      isFavorite: false,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      etaText: etaText,
      closesAtText: '',
      workers: '',
      isVerified: isVerified,
    );
  }

  MarketplaceItemModel toMarketplaceItemModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return MarketplaceItemModel(
      id: branchId,
      name: name,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      locationText: locationText,
      distanceText: distanceText,
      phoneNumber: contactNumber,
      whatsappNumber: contactNumber,
      openingHours: workingHours.isNotEmpty ? workingHours : closesAtText,
      sundayHours: '',
      isOpen: isOpen,
      isFavorite: false,
      etaText: etaText,
      vehicleTypesAvailable: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Four Wheeler / Car', 'Two Wheeler / Bike'],
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Automotive marketplace providing spare parts.',
      homeDeliveryAvailable: true,
      supportedBrands: const [],
      workingDays: workingDays,
      workingHours: workingHours,
      languagesKnown: 'English, Malayalam, Hindi',
    );
  }

  VehicleScrapModel toVehicleScrapModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.scrapJpg;
    return VehicleScrapModel(
      id: branchId,
      name: name,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      fullAddress: locationText,
      imagePath: img,
      isAvailable: isOpen,
      isVerified: isVerified,
      phoneNumber: contactNumber,
      badges: const ['Govt Authorized', 'Fair Valuation'],
      expertStaff: 'Experienced Scrap Evaluators',
      serviceArea: locationText,
      workingDays: '',
      workingHours: '',
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Government-registered vehicle scrapping facility.',
      vehicleCategories: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Cars', 'Commercial Vehicles', 'Two Wheelers'],
      isPickupAvailable: true,
    );
  }

  AmbulanceServiceModel toAmbulanceServiceModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.ambulanceMock;
    return AmbulanceServiceModel(
      id: branchId,
      name: name,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList,
      isAvailable: isOpen,
      isFavorite: false,
      etaText: etaText.isNotEmpty ? etaText : '',
    );
  }

  static bool _isBikeType(String t) {
    final lower = t.toLowerCase();
    return lower.contains('bike') ||
        lower.contains('scooter') ||
        lower.contains('cruiser') ||
        lower.contains('commuter') ||
        lower.contains('sports') ||
        lower.contains('moped') ||
        lower.contains('motorcycle') ||
        lower.contains('two wheeler') ||
        lower.contains('gearless');
  }

  static bool _isCarType(String t) {
    final lower = t.toLowerCase();
    return lower.contains('car') ||
        lower.contains('hatchback') ||
        lower.contains('sedan') ||
        lower.contains('suv') ||
        lower.contains('muv') ||
        lower.contains('compact suv') ||
        lower.contains('luxury') ||
        lower.contains('four wheeler') ||
        lower.contains('van');
  }

  bool get offersBike {
    final catLower = rentalCategory?.toLowerCase() ?? '';
    if (catLower == 'bike' || catLower == 'both') return true;
    if (vehicleTypesAvailable.any(_isBikeType)) return true;
    final badgeLower = categoryBadge.toLowerCase();
    if (badgeLower.contains('bike') || badgeLower.contains('two wheeler')) return true;
    final summaryLower = servicesSummary.toLowerCase();
    if (summaryLower.contains('bike') ||
        summaryLower.contains('two wheeler') ||
        summaryLower.contains('scooter')) return true;
    final nameLower = name.toLowerCase();
    if (nameLower.contains('bike') || nameLower.contains('two wheeler')) return true;
    return false;
  }

  bool get offersCar {
    final catLower = rentalCategory?.toLowerCase() ?? '';
    if (catLower == 'car' || catLower == 'both') return true;
    if (vehicleTypesAvailable.any(_isCarType)) return true;
    final badgeLower = categoryBadge.toLowerCase();
    if (badgeLower.contains('car') || badgeLower.contains('four wheeler')) return true;
    final summaryLower = servicesSummary.toLowerCase();
    if (summaryLower.contains('car') ||
        summaryLower.contains('four wheeler')) return true;
    final nameLower = name.toLowerCase();
    if (nameLower.contains('car') || nameLower.contains('four wheeler')) return true;
    return false;
  }

  bool isEligibleForRentalFilter(String filter) {
    final f = filter.trim().toLowerCase();
    if (f == 'bike') {
      return offersBike || (!offersBike && !offersCar);
    }
    if (f == 'car') {
      return offersCar || (!offersBike && !offersCar);
    }
    return true; // 'all'
  }

  RentalProviderModel toRentalProviderModel({String? activeFilter}) {
    final filter = activeFilter?.trim().toLowerCase();
    final bool isBikeFilter = filter == 'bike';
    final bool isCarFilter = filter == 'car';

    final List<String> types;
    if (isBikeFilter) {
      types = vehicleTypesAvailable.where(_isBikeType).toList();
    } else if (isCarFilter) {
      types = vehicleTypesAvailable.where(_isCarType).toList();
    } else {
      types = List<String>.from(vehicleTypesAvailable);
    }

    final String rentalMockImage = (offersBike && !offersCar)
        ? AppImages.bike
        : AppImages.car;

    final img = effectiveImage.isNotEmpty ? effectiveImage : rentalMockImage;

    return RentalProviderModel(
      id: branchId,
      name: name,
      rentalCategory: rentalCategory,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      openingHours: workingHours,
      isOpen: isOpen,
      isFavorite: false,
      vehicleTypesAvailable: types,
      priceMatrix: const {},
      deliveryAvailable: true,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      etaText: etaText,
      closesAtText: closesAtText.isNotEmpty ? closesAtText : workingHours,
      workingDays: workingDays,
      workingHours: workingHours,
      languagesKnown: const [],
    );
  }

  TyreServiceModel toTyreServiceModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return TyreServiceModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList,
      isOpen: isOpen,
      openingHours: '',
      priceStartsFrom: 0.0,
      priceStartsFromPeriod: 'job',
      experience: '',
      jobsCompleted: '',
      workArea: locationText,
      languages: 'Malayalam, English',
      workingDays: '',
      workingHours: '',
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Complete tyre sales, wheel alignment and replacement center.',
      isFavorite: false,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      etaText: etaText,
      closesAtText: '',
      workers: '',
      isVerified: isVerified,
      supportedBrands: const [],
    );
  }

  VehicleCareModel toVehicleCareModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return VehicleCareModel(
      id: branchId,
      name: name,
      logoPath: img,
      imagePath: img,
      rating: rating,
      reviewCount: reviewCount,
      distanceText: distanceText,
      locationText: locationText,
      phoneNumber: contactNumber,
      servicesOffered: servicesList.isNotEmpty
          ? servicesList
          : const ['Periodic Maintenance', 'Engine Care', 'Brake Inspection', 'AC Service'],
      isOpen: isOpen,
      openingHours: '',
      priceStartsFrom: 0.0,
      priceStartsFromPeriod: 'service',
      experience: '',
      jobsCompleted: '',
      workArea: locationText,
      languages: 'Malayalam, English',
      aboutText: servicesSummary.isNotEmpty ? servicesSummary : 'Comprehensive vehicle maintenance and care services.',
      isFavorite: false,
      photoCount: effectiveImage.isNotEmpty ? 1 : 0,
      etaText: etaText,
      closesAtText: '',
      workers: '',
      isVerified: isVerified,
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Two Wheeler', 'Four Wheeler / Car'],
      supportedBrands: const [],
      cctvLiveSupportAvailable: true,
    );
  }

  ParkingSpotModel toParkingSpotModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.workshopManoda;
    return ParkingSpotModel(
      id: branchId,
      name: name,
      locationText: locationText,
      distanceText: distanceText,
      closesAtText: '',
      rating: rating.toStringAsFixed(1),
      reviewCount: '($reviewCount)',
      imagePath: img,
      availableSlots: 0,
      totalSlots: 0,
      isFavorite: false,
      isVerified: isVerified,
      amenities: const ['CCTV Surveillance', 'Covered Parking', 'EV Charging', '24/7 Security'],
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Two Wheeler / Bike', 'Four Wheeler / Car', 'Commercial Vehicles'],
      phoneNumber: contactNumber,
    );
  }

  AccessoryShopModel toAccessoryShopModel() {
    final img = effectiveImage.isNotEmpty ? effectiveImage : AppImages.serviceCentre;
    return AccessoryShopModel(
      id: branchId,
      name: name,
      locationText: locationText,
      distanceText: distanceText,
      closesAtText: closesAtText.isNotEmpty ? closesAtText : workingHours,
      rating: rating.toStringAsFixed(1),
      reviewCount: '($reviewCount)',
      imagePath: img,
      isOpen: isOpen,
      isFavorite: false,
      servicesOffered: servicesList.isNotEmpty
          ? servicesList
          : const ['Audio Systems', 'Seat Covers', 'LED Lights', 'Dashcams', 'Floor Mats'],
      workingDays: workingDays,
      workingHours: workingHours,
      vehicleSupported: vehicleTypesAvailable.isNotEmpty ? vehicleTypesAvailable : const ['Two Wheeler / Bike', 'Four Wheeler / Car'],
      phoneNumber: contactNumber,
    );
  }
}

class CategoryBranchPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const CategoryBranchPagination({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 10,
    this.total = 0,
  });

  factory CategoryBranchPagination.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CategoryBranchPagination();
    return CategoryBranchPagination(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'current_page': currentPage,
        'last_page': lastPage,
        'per_page': perPage,
        'total': total,
      };
}

class CategoryBranchListResponse {
  final bool success;
  final String message;
  final String category;
  final String categoryName;
  final int totalCount;
  final CategoryBranchUserLocation? userLocation;
  final List<CategoryBranchItemModel> items;
  final CategoryBranchPagination? pagination;

  const CategoryBranchListResponse({
    required this.success,
    required this.message,
    required this.category,
    required this.categoryName,
    required this.totalCount,
    this.userLocation,
    required this.items,
    this.pagination,
  });

  factory CategoryBranchListResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    final itemsList = (data['items'] is List)
        ? (data['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(CategoryBranchItemModel.fromJson)
            .toList()
        : <CategoryBranchItemModel>[];

    final userLocMap = data['user_location'] is Map<String, dynamic>
        ? data['user_location'] as Map<String, dynamic>
        : null;

    final pagMap = data['pagination'] is Map<String, dynamic>
        ? data['pagination'] as Map<String, dynamic>
        : (json['pagination'] is Map<String, dynamic>
            ? json['pagination'] as Map<String, dynamic>
            : (data['meta'] is Map<String, dynamic>
                ? data['meta'] as Map<String, dynamic>
                : null));

    return CategoryBranchListResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      categoryName: data['category_name']?.toString() ?? '',
      totalCount: (data['total_count'] as num?)?.toInt() ?? itemsList.length,
      userLocation: userLocMap != null
          ? CategoryBranchUserLocation.fromJson(userLocMap)
          : null,
      items: itemsList,
      pagination: pagMap != null ? CategoryBranchPagination.fromJson(pagMap) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'data': {
          'category': category,
          'category_name': categoryName,
          'total_count': totalCount,
          'user_location': userLocation?.toJson(),
          'items': items.map((e) => e.toJson()).toList(),
          if (pagination != null) 'pagination': pagination!.toJson(),
        },
      };
}
