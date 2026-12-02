import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/doorstep/data/models/doorstep_service_model.dart';
import 'package:yathra_care/features/drivers/data/models/driver_model.dart';
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/fuel/data/models/fuel_station_model.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/mechanics/data/models/mechanic_model.dart';
import 'package:yathra_care/features/parking/data/models/parking_spot_model.dart';
import 'package:yathra_care/features/pollution_check/data/models/pollution_check_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/service_station/data/models/service_station_model.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';
import 'package:yathra_care/features/vehicle_care/data/models/vehicle_care_model.dart';
import 'package:yathra_care/features/vehicle_details/data/models/vehicle_detail_model.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/wishlist/data/models/favorite_item_model.dart';

class WishlistItemModel {
  final String id;
  final String categoryKey;
  final String categoryName;
  final String categoryIconPath;
  final String name;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final String locationText;
  final String distanceText;
  final String phoneNumber;
  final String etaText;
  final List<String> tags;
  final bool isVerified;
  final bool isOpen;
  bool get isFavorite => this.isFavoriteValue;
  final bool isFavoriteValue;
  final dynamic rawItem;

  const WishlistItemModel({
    required this.id,
    required this.categoryKey,
    required this.categoryName,
    required this.categoryIconPath,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.locationText,
    required this.distanceText,
    required this.phoneNumber,
    this.etaText = '15–20 mins',
    this.tags = const [],
    this.isVerified = true,
    this.isOpen = true,
    bool isFavorite = true,
    this.rawItem,
  }) : isFavoriteValue = isFavorite;

  static String normalizeCategoryKey(String input) {
    final s = input.trim().toLowerCase();
    return switch (s) {
      'workshops' => 'workshop',
      'marketplace' => 'market_place',
      'rentals' => 'rental',
      'tyre_replacement' || 'tyre' => 'tyre_repair',
      'doorstep' => 'doorstep_service',
      'taxi' => 'taxi_service',
      'driver' => 'drivers',
      _ => s,
    };
  }

  String get normalizedCategoryKey => normalizeCategoryKey(categoryKey);

  String get uniqueId => '${normalizedCategoryKey}_$id';

  bool matches(WishlistItemModel other) => uniqueId == other.uniqueId;

  static (String name, String icon, String fallbackImage) _getCategoryMeta(String rawCategory) {
    final cat = rawCategory.trim().toLowerCase();
    switch (cat) {
      case 'workshop' || 'workshops':
        return ('Workshops', AppImages.allWorkshop, AppImages.car1);
      case 'fuel':
        return ('Fuel Service', AppImages.allFuel, AppImages.oil);
      case 'taxi_service' || 'taxi':
        return ('Taxi Service', AppImages.allTaxiService, AppImages.car2);
      case 'doorstep_service' || 'doorstep':
        return ('Doorstep Service', AppImages.allDoorstep, AppImages.car3);
      case 'towing':
        return ('Towing Service', AppImages.allTowing, AppImages.towing);
      case 'service_station':
        return ('Service Station', AppImages.allServiceStation, AppImages.serviceCentre);
      case 'ev_charging':
        return ('EV Charging', AppImages.allEvCharging, AppImages.evCharging);
      case 'vehicle_detailing':
        return ('Vehicle Detailing', AppImages.allVehicleDetails, AppImages.car1);
      case 'pollution_check':
        return ('Pollution Check', AppImages.allPollutionCheck, AppImages.serviceLocation);
      case 'market_place' || 'marketplace':
        return ('Marketplace', AppImages.allMarketplace, AppImages.car2);
      case 'vehicle_scrap':
        return ('Vehicle Scrap', AppImages.vehicleScrap, AppImages.vehicleScrap);
      case 'ambulance':
        return ('Ambulance', AppImages.allAmbulance, AppImages.ambulanceMock);
      case 'rental' || 'rentals':
        return ('Rentals', AppImages.allRentals, AppImages.car1);
      case 'tyre_repair' || 'tyre_replacement' || 'tyre':
        return ('Tyre Replacement', AppImages.allTyreRepair, AppImages.serviceTyre);
      case 'vehicle_care':
        return ('Vehicle Care', AppImages.allVehicleCare, AppImages.serviceCentre);
      case 'parking':
        return ('Parking', AppImages.allParking, AppImages.serviceLocation);
      case 'accessories':
        return ('Accessories', AppImages.allAccessories, AppImages.car3);
      case 'mechanic':
        return ('Mechanic', AppImages.allMechanic, AppImages.mechanic);
      case 'drivers' || 'driver':
        return ('Drivers', AppImages.allDrivers, AppImages.driver);
      default:
        return (
          rawCategory.isNotEmpty
              ? '${rawCategory[0].toUpperCase()}${rawCategory.substring(1)}'
              : 'Service',
          AppImages.allWorkshop,
          AppImages.car1,
        );
    }
  }

  factory WishlistItemModel.fromFavorite(FavoriteItemModel fav) {
    final meta = _getCategoryMeta(fav.categoryId);
    final fallbackMock = meta.$3;
    final photo = fav.photo;
    final img = (photo != null &&
            photo.isNotEmpty &&
            (photo.startsWith('http://') || photo.startsWith('https://')))
        ? photo
        : fallbackMock;

    return WishlistItemModel(
      id: fav.branchId.isNotEmpty ? fav.branchId : fav.id.toString(),
      categoryKey: fav.categoryId,
      categoryName: meta.$1,
      categoryIconPath: meta.$2,
      name: fav.branchName,
      imagePath: img,
      rating: 4.8,
      reviewCount: 0,
      locationText: fav.address,
      distanceText: 'Nearby',
      phoneNumber: '',
      etaText: '10–15 mins',
      tags: const [],
      isVerified: true,
      isOpen: true,
      isFavorite: true,
      rawItem: fav,
    );
  }

  factory WishlistItemModel.fromWorkshop(WorkshopModel workshop) {
    return WishlistItemModel(
      id: workshop.id,
      categoryKey: 'workshop',
      categoryName: 'Workshops',
      categoryIconPath: AppImages.allWorkshop,
      name: workshop.name,
      imagePath: workshop.imagePath,
      rating: workshop.rating,
      reviewCount: workshop.reviewCount,
      locationText: workshop.locationText,
      distanceText: workshop.distanceText.contains('away')
          ? workshop.distanceText
          : '${workshop.distanceText} away',
      phoneNumber: workshop.phoneNumber,
      etaText: workshop.etaText,
      tags: workshop.servicesOffered
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isVerified: workshop.isVerified,
      isOpen: workshop.isOpen,
      rawItem: workshop,
    );
  }

  factory WishlistItemModel.fromMechanic(MechanicModel mechanic) {
    return WishlistItemModel(
      id: mechanic.id,
      categoryKey: 'mechanic',
      categoryName: 'Mechanic',
      categoryIconPath: AppImages.allMechanic,
      name: mechanic.name,
      imagePath: mechanic.photoPath,
      rating: mechanic.rating,
      reviewCount: mechanic.reviewCount,
      locationText: mechanic.workArea,
      distanceText: mechanic.distanceText.contains('away')
          ? mechanic.distanceText
          : '${mechanic.distanceText} away',
      phoneNumber: '+919876543211',
      etaText: mechanic.etaText,
      tags: mechanic.skillsList.isNotEmpty
          ? mechanic.skillsList
          : ['Engine Repair', 'AC', 'Tyre Repair'],
      isVerified: true,
      isOpen: mechanic.isAvailable,
      rawItem: mechanic,
    );
  }

  factory WishlistItemModel.fromParking(ParkingSpotModel parking) {
    final parsedRating = double.tryParse(parking.rating) ?? 4.8;
    final parsedReviews = int.tryParse(parking.reviewCount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 138;
    return WishlistItemModel(
      id: parking.id,
      categoryKey: 'parking',
      categoryName: 'Parking',
      categoryIconPath: AppImages.allParking,
      name: parking.name,
      imagePath: parking.imagePath,
      rating: parsedRating,
      reviewCount: parsedReviews,
      locationText: parking.locationText,
      distanceText: parking.distanceText.contains('away')
          ? parking.distanceText
          : '${parking.distanceText} away',
      phoneNumber: parking.phoneNumber,
      etaText: '15–20 mins',
      tags: parking.amenities,
      isVerified: parking.isVerified,
      isOpen: true,
      rawItem: parking,
    );
  }

  factory WishlistItemModel.fromMarketplace(MarketplaceItemModel marketplace) {
    return WishlistItemModel(
      id: marketplace.id,
      categoryKey: 'market_place',
      categoryName: 'Market Place',
      categoryIconPath: AppImages.allMarketplace,
      name: marketplace.name,
      imagePath: marketplace.imagePath,
      rating: marketplace.rating,
      reviewCount: marketplace.reviewCount,
      locationText: marketplace.locationText,
      distanceText: marketplace.distanceText.contains('away')
          ? marketplace.distanceText
          : '${marketplace.distanceText} away',
      phoneNumber: marketplace.phoneNumber,
      etaText: marketplace.etaText,
      tags: marketplace.vehicleTypesAvailable,
      isVerified: true,
      isOpen: marketplace.isOpen,
      rawItem: marketplace,
    );
  }

  factory WishlistItemModel.fromRental(RentalProviderModel rental) {
    return WishlistItemModel(
      id: rental.id,
      categoryKey: 'rental',
      categoryName: 'Rentals',
      categoryIconPath: AppImages.allRentals,
      name: rental.name,
      imagePath: rental.imagePath,
      rating: rental.rating,
      reviewCount: rental.reviewCount,
      locationText: rental.locationText,
      distanceText: rental.distanceText.contains('away')
          ? rental.distanceText
          : '${rental.distanceText} away',
      phoneNumber: rental.phoneNumber,
      etaText: rental.etaText,
      tags: rental.vehicleTypesAvailable,
      isVerified: true,
      isOpen: rental.isOpen,
      rawItem: rental,
    );
  }

  factory WishlistItemModel.fromServiceStation(ServiceStationModel station) {
    return WishlistItemModel(
      id: station.id,
      categoryKey: 'service_station',
      categoryName: 'Service Stations',
      categoryIconPath: AppImages.allServiceStation,
      name: station.name,
      imagePath: station.imagePath,
      rating: station.rating,
      reviewCount: station.reviewCount,
      locationText: station.locationText,
      distanceText: station.distanceText.contains('away')
          ? station.distanceText
          : '${station.distanceText} away',
      phoneNumber: station.phoneNumber,
      etaText: station.etaText,
      tags: station.servicesOffered,
      isVerified: station.isVerified,
      isOpen: station.isOpen,
      rawItem: station,
    );
  }

  factory WishlistItemModel.fromTowing(TowingServiceModel towing) {
    return WishlistItemModel(
      id: towing.id,
      categoryKey: 'towing',
      categoryName: 'Towing',
      categoryIconPath: AppImages.allTowing,
      name: towing.name,
      imagePath: towing.imagePath,
      rating: towing.rating,
      reviewCount: towing.reviewCount,
      locationText: towing.locationText,
      distanceText: towing.distanceText.contains('away')
          ? towing.distanceText
          : '${towing.distanceText} away',
      phoneNumber: towing.phoneNumber,
      etaText: '15–20 mins',
      tags: towing.servicesOffered,
      isVerified: true,
      isOpen: towing.isAvailable,
      rawItem: towing,
    );
  }

  factory WishlistItemModel.fromEvCharging(EvChargingStationModel ev) {
    return WishlistItemModel(
      id: ev.id,
      categoryKey: 'ev_charging',
      categoryName: 'EV Charging',
      categoryIconPath: AppImages.allEvCharging,
      name: ev.name,
      imagePath: ev.imagePath,
      rating: ev.rating,
      reviewCount: ev.reviewCount,
      locationText: ev.locationText,
      distanceText: ev.distanceText.contains('away')
          ? ev.distanceText
          : '${ev.distanceText} away',
      phoneNumber: ev.phoneNumber,
      etaText: ev.timeAway,
      tags: ev.amenities,
      isVerified: true,
      isOpen: ev.isOpen,
      rawItem: ev,
    );
  }

  factory WishlistItemModel.fromFuel(FuelStationModel fuel) {
    return WishlistItemModel(
      id: fuel.id,
      categoryKey: 'fuel',
      categoryName: 'Fuel Stations',
      categoryIconPath: AppImages.allFuel,
      name: fuel.name,
      imagePath: fuel.imagePath,
      rating: fuel.rating,
      reviewCount: fuel.reviewCount,
      locationText: fuel.locationText,
      distanceText: fuel.distanceText.contains('away')
          ? fuel.distanceText
          : '${fuel.distanceText} away',
      phoneNumber: fuel.phoneNumber,
      etaText: fuel.etaText,
      tags: fuel.amenities,
      isVerified: true,
      isOpen: fuel.isOpen,
      rawItem: fuel,
    );
  }

  factory WishlistItemModel.fromDriver(DriverModel driver) {
    return WishlistItemModel(
      id: driver.id,
      categoryKey: 'drivers',
      categoryName: 'Drivers',
      categoryIconPath: AppImages.allDrivers,
      name: driver.name,
      imagePath: driver.imagePath,
      rating: driver.rating,
      reviewCount: driver.reviewCount,
      locationText: 'Trivandrum, Kerala',
      distanceText: driver.distanceText.contains('away')
          ? driver.distanceText
          : '${driver.distanceText} away',
      phoneNumber: driver.phoneNumber,
      etaText: driver.etaText,
      tags: driver.servicesOffered,
      isVerified: driver.isVerified,
      isOpen: driver.statusText.toLowerCase() == 'available',
      rawItem: driver,
    );
  }

  factory WishlistItemModel.fromAccessory(AccessoryShopModel shop) {
    final parsedRating = double.tryParse(shop.rating) ?? 4.7;
    final parsedReviews = int.tryParse(shop.reviewCount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 120;
    return WishlistItemModel(
      id: shop.id,
      categoryKey: 'accessories',
      categoryName: 'Accessories',
      categoryIconPath: AppImages.allAccessories,
      name: shop.name,
      imagePath: shop.imagePath,
      rating: parsedRating,
      reviewCount: parsedReviews,
      locationText: shop.locationText,
      distanceText: shop.distanceText.contains('away')
          ? shop.distanceText
          : '${shop.distanceText} away',
      phoneNumber: shop.phoneNumber,
      etaText: '5 mins',
      tags: shop.servicesOffered,
      isVerified: true,
      isOpen: shop.isOpen,
      rawItem: shop,
    );
  }

  factory WishlistItemModel.fromVehicleCare(VehicleCareModel care) {
    return WishlistItemModel(
      id: care.id,
      categoryKey: 'vehicle_care',
      categoryName: 'Vehicle Care',
      categoryIconPath: AppImages.allVehicleCare,
      name: care.name,
      imagePath: care.imagePath,
      rating: care.rating,
      reviewCount: care.reviewCount,
      locationText: care.locationText,
      distanceText: care.distanceText.contains('away')
          ? care.distanceText
          : '${care.distanceText} away',
      phoneNumber: care.phoneNumber,
      etaText: care.etaText,
      tags: care.servicesOffered,
      isVerified: care.isVerified,
      isOpen: care.isOpen,
      rawItem: care,
    );
  }

  factory WishlistItemModel.fromPollutionCheck(PollutionCheckModel pollution) {
    return WishlistItemModel(
      id: pollution.id,
      categoryKey: 'pollution_check',
      categoryName: 'Pollution Check',
      categoryIconPath: AppImages.allPollutionCheck,
      name: pollution.name,
      imagePath: pollution.imagePath,
      rating: pollution.rating,
      reviewCount: pollution.reviewCount,
      locationText: pollution.locationText,
      distanceText: pollution.distanceText.contains('away')
          ? pollution.distanceText
          : '${pollution.distanceText} away',
      phoneNumber: pollution.phoneNumber,
      etaText: pollution.etaText,
      tags: pollution.servicesOffered,
      isVerified: pollution.isVerified,
      isOpen: pollution.isOpen,
      rawItem: pollution,
    );
  }

  factory WishlistItemModel.fromTyre(TyreServiceModel tyre) {
    return WishlistItemModel(
      id: tyre.id,
      categoryKey: 'tyre_repair',
      categoryName: 'Tyre Service',
      categoryIconPath: AppImages.allTyreRepair,
      name: tyre.name,
      imagePath: tyre.imagePath,
      rating: tyre.rating,
      reviewCount: tyre.reviewCount,
      locationText: tyre.locationText,
      distanceText: tyre.distanceText.contains('away')
          ? tyre.distanceText
          : '${tyre.distanceText} away',
      phoneNumber: tyre.phoneNumber,
      etaText: tyre.etaText,
      tags: tyre.servicesOffered,
      isVerified: tyre.isVerified,
      isOpen: tyre.isOpen,
      rawItem: tyre,
    );
  }

  factory WishlistItemModel.fromDoorstep(DoorstepServiceModel doorstep) {
    return WishlistItemModel(
      id: doorstep.id,
      categoryKey: 'doorstep_service',
      categoryName: 'Doorstep Service',
      categoryIconPath: AppImages.allDoorstep,
      name: doorstep.name,
      imagePath: doorstep.imagePath,
      rating: doorstep.rating,
      reviewCount: doorstep.reviewCount,
      locationText: doorstep.locationText,
      distanceText: doorstep.distanceText.contains('away')
          ? doorstep.distanceText
          : '${doorstep.distanceText} away',
      phoneNumber: doorstep.phoneNumber,
      etaText: doorstep.etaText,
      tags: doorstep.servicesOffered,
      isVerified: doorstep.isVerified,
      isOpen: doorstep.isOpen,
      rawItem: doorstep,
    );
  }

  factory WishlistItemModel.fromVehicleDetailing(VehicleDetailModel detailing) {
    return WishlistItemModel(
      id: detailing.id,
      categoryKey: 'vehicle_detailing',
      categoryName: 'Vehicle Detailing',
      categoryIconPath: AppImages.allVehicleDetails,
      name: detailing.name,
      imagePath: detailing.imagePath,
      rating: detailing.rating,
      reviewCount: detailing.reviewCount,
      locationText: detailing.locationText,
      distanceText: detailing.distanceText.contains('away')
          ? detailing.distanceText
          : '${detailing.distanceText} away',
      phoneNumber: detailing.phoneNumber,
      etaText: detailing.etaText,
      tags: detailing.servicesOffered,
      isVerified: detailing.isVerified,
      isOpen: detailing.isOpen,
      rawItem: detailing,
    );
  }

  factory WishlistItemModel.fromAmbulance(AmbulanceServiceModel ambulance) {
    return WishlistItemModel(
      id: ambulance.id,
      categoryKey: 'ambulance',
      categoryName: 'Ambulance',
      categoryIconPath: AppImages.allAmbulance,
      name: ambulance.name,
      imagePath: ambulance.imagePath,
      rating: ambulance.rating,
      reviewCount: ambulance.reviewCount,
      locationText: ambulance.locationText,
      distanceText: ambulance.distanceText.contains('away')
          ? ambulance.distanceText
          : '${ambulance.distanceText} away',
      phoneNumber: ambulance.phoneNumber,
      etaText: ambulance.etaText,
      tags: ambulance.servicesOffered,
      isVerified: true,
      isOpen: ambulance.isAvailable,
      rawItem: ambulance,
    );
  }

  factory WishlistItemModel.fromTaxi(TaxiModel taxi) {
    return WishlistItemModel(
      id: taxi.id,
      categoryKey: 'taxi_service',
      categoryName: 'Taxi Service',
      categoryIconPath: AppImages.allTaxiService,
      name: taxi.name,
      imagePath: taxi.imagePath,
      rating: taxi.rating,
      reviewCount: 95,
      locationText: taxi.locationText,
      distanceText: taxi.distanceText.contains('away')
          ? taxi.distanceText
          : '${taxi.distanceText} away',
      phoneNumber: taxi.phoneNumber,
      etaText: taxi.etaText,
      tags: [taxi.category, '${taxi.seatsCount} Seater', 'AC Taxi'],
      isVerified: true,
      isOpen: taxi.isAvailable,
      rawItem: taxi,
    );
  }

  factory WishlistItemModel.fromVehicleScrap(VehicleScrapModel scrap) {
    return WishlistItemModel(
      id: scrap.id,
      categoryKey: 'vehicle_scrap',
      categoryName: 'Vehicle Scrap',
      categoryIconPath: AppImages.vehicleScrap,
      name: scrap.name,
      imagePath: scrap.imagePath,
      rating: scrap.rating,
      reviewCount: scrap.reviewCount,
      locationText: scrap.locationText,
      distanceText: scrap.distanceText.contains('away')
          ? scrap.distanceText
          : '${scrap.distanceText} away',
      phoneNumber: scrap.phoneNumber,
      etaText: '5 mins',
      tags: scrap.badges,
      isVerified: scrap.isVerified,
      isOpen: scrap.isAvailable,
      rawItem: scrap,
    );
  }

  WishlistItemModel copyWith({
    String? id,
    String? categoryKey,
    String? categoryName,
    String? categoryIconPath,
    String? name,
    String? imagePath,
    double? rating,
    int? reviewCount,
    String? locationText,
    String? distanceText,
    String? phoneNumber,
    String? etaText,
    List<String>? tags,
    bool? isVerified,
    bool? isOpen,
    bool? isFavorite,
    dynamic rawItem,
  }) {
    return WishlistItemModel(
      id: id ?? this.id,
      categoryKey: categoryKey ?? this.categoryKey,
      categoryName: categoryName ?? this.categoryName,
      categoryIconPath: categoryIconPath ?? this.categoryIconPath,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      locationText: locationText ?? this.locationText,
      distanceText: distanceText ?? this.distanceText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      etaText: etaText ?? this.etaText,
      tags: tags ?? this.tags,
      isVerified: isVerified ?? this.isVerified,
      isOpen: isOpen ?? this.isOpen,
      isFavorite: isFavorite ?? this.isFavorite,
      rawItem: rawItem ?? this.rawItem,
    );
  }
}
