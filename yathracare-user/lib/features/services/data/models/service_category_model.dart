import 'package:yathra_care/core/constants/app_images.dart';

class ServiceCategoryModel {
  final String id;
  final String slug;
  final String name;
  final String serviceType;
  final int activeBranchesCount;
  final String iconUrl;
  final String imagePath;
  final double? iconSize;
  final bool isWorkshop;
  final bool isRental;
  final bool isDemo;

  const ServiceCategoryModel({
    required this.id,
    this.slug = '',
    this.name = '',
    this.serviceType = 'branch',
    this.activeBranchesCount = 0,
    this.iconUrl = '',
    String? title,
    String? imagePath,
    this.iconSize,
    this.isWorkshop = false,
    this.isRental = false,
    this.isDemo = false,
  })  : imagePath = imagePath ?? '',
        _title = title;

  final String? _title;

  /// Returns `name` if not empty, otherwise falls back to `_title` or `id`.
  String get title => (name.isNotEmpty ? name : (_title ?? id));

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final slug = json['slug']?.toString() ?? id;
    final name = json['name']?.toString() ?? json['title']?.toString() ?? '';
    final serviceType = json['service_type']?.toString() ??
        json['serviceType']?.toString() ??
        'branch';
    final activeBranchesCount =
        (json['active_branches_count'] as num?)?.toInt() ??
            (json['activeBranchesCount'] as num?)?.toInt() ??
            0;
    final iconUrl =
        json['icon_url']?.toString() ?? json['iconUrl']?.toString() ?? '';

    final fallbackAsset = _resolveFallbackAsset(id, slug);
    final fallbackIconSize = _resolveFallbackIconSize(id, slug);

    return ServiceCategoryModel(
      id: id,
      slug: slug,
      name: name,
      serviceType: serviceType,
      activeBranchesCount: activeBranchesCount,
      iconUrl: iconUrl,
      imagePath: json['imagePath']?.toString() ?? fallbackAsset,
      iconSize: (json['iconSize'] as num?)?.toDouble() ?? fallbackIconSize,
      isWorkshop: json['isWorkshop'] == true ||
          id == 'workshop' ||
          slug == 'workshop',
      isRental: json['isRental'] == true || id == 'rental' || slug == 'rental',
      isDemo: json['isDemo'] == true || id.startsWith('demo_'),
    );
  }

  static String _resolveFallbackAsset(String id, String slug) {
    final key = id.isNotEmpty ? id.toLowerCase() : slug.toLowerCase();
    switch (key) {
      case 'mechanic':
        return AppImages.allMechanic;
      case 'workshop':
        return AppImages.allWorkshop;
      case 'towing':
        return AppImages.allTowing;
      case 'vehicle_care':
        return AppImages.allVehicleCare;
      case 'tyre':
      case 'tyre_repair':
        return AppImages.allTyreRepair;
      case 'pollution':
      case 'pollution_check':
        return AppImages.allPollutionCheck;
      case 'ev_charging':
        return AppImages.allEvCharging;
      case 'vehicle_detailing':
        return AppImages.allVehicleDetails;
      case 'drivers':
        return AppImages.allDrivers;
      case 'market_place':
      case 'marketplace':
        return AppImages.allMarketplace;
      case 'fuel':
        return AppImages.allFuel;
      case 'doorstep':
      case 'doorstep_service':
        return AppImages.allDoorstep;
      case 'ambulance':
        return AppImages.allAmbulance;
      case 'taxi':
      case 'taxi_service':
        return AppImages.allTaxiService;
      case 'service_station':
        return AppImages.allServiceStation;
      case 'parking':
        return AppImages.allParking;
      case 'accessories':
        return AppImages.allAccessories;
      case 'vehicle_scrap':
        return AppImages.vehicleScrap;
      case 'rental':
      case 'rentals':
        return AppImages.allRentals;
      case 'rental_car':
      case 'demo_car':
        return AppImages.car;
      case 'rental_bike':
      case 'demo_bike':
        return AppImages.bike;
      case 'demo_bus':
        return AppImages.bus;
      case 'demo_truck':
        return AppImages.truck;
      default:
        return AppImages.allWorkshop;
    }
  }

  static double? _resolveFallbackIconSize(String id, String slug) {
    final key = id.isNotEmpty ? id.toLowerCase() : slug.toLowerCase();
    if (key == 'pollution' ||
        key == 'pollution_check' ||
        key == 'ev_charging') {
      return 40.0;
    }
    if (key == 'market_place' || key == 'marketplace') {
      return 64.0;
    }
    if (key == 'vehicle_scrap') {
      return 68.0;
    }
    return null;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'slug': slug,
      'name': name,
      'title': title,
      'service_type': serviceType,
      'serviceType': serviceType,
      'active_branches_count': activeBranchesCount,
      'activeBranchesCount': activeBranchesCount,
      'icon_url': iconUrl,
      'iconUrl': iconUrl,
      'imagePath': imagePath,
      if (iconSize != null) 'iconSize': iconSize,
      'isWorkshop': isWorkshop,
      'isRental': isRental,
      'isDemo': isDemo,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  ServiceCategoryModel copyWith({
    String? id,
    String? slug,
    String? name,
    String? serviceType,
    int? activeBranchesCount,
    String? iconUrl,
    String? title,
    String? imagePath,
    double? iconSize,
    bool? isWorkshop,
    bool? isRental,
    bool? isDemo,
  }) {
    return ServiceCategoryModel(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      serviceType: serviceType ?? this.serviceType,
      activeBranchesCount: activeBranchesCount ?? this.activeBranchesCount,
      iconUrl: iconUrl ?? this.iconUrl,
      title: title ?? this.title,
      imagePath: imagePath ?? this.imagePath,
      iconSize: iconSize ?? this.iconSize,
      isWorkshop: isWorkshop ?? this.isWorkshop,
      isRental: isRental ?? this.isRental,
      isDemo: isDemo ?? this.isDemo,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceCategoryModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          slug == other.slug &&
          name == other.name &&
          serviceType == other.serviceType &&
          activeBranchesCount == other.activeBranchesCount &&
          iconUrl == other.iconUrl &&
          imagePath == other.imagePath &&
          iconSize == other.iconSize &&
          isWorkshop == other.isWorkshop &&
          isRental == other.isRental &&
          isDemo == other.isDemo;

  @override
  int get hashCode =>
      id.hashCode ^
      slug.hashCode ^
      name.hashCode ^
      serviceType.hashCode ^
      activeBranchesCount.hashCode ^
      iconUrl.hashCode ^
      imagePath.hashCode ^
      iconSize.hashCode ^
      isWorkshop.hashCode ^
      isRental.hashCode ^
      isDemo.hashCode;
}
