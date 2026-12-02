import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/utils/image_url_normalizer.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';

class BrandInfoModel {
  final dynamic id;
  final String name;
  final String slug;
  final String? logoUrl;
  final String? vehicleCategory;

  const BrandInfoModel({
    this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
    this.vehicleCategory,
  });

  factory BrandInfoModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString() ?? '';
    final rawSlug = json['slug']?.toString();
    final slug = (rawSlug != null && rawSlug.isNotEmpty)
        ? rawSlug
        : rawName
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
            .replaceAll(RegExp(r'^-+|-+$'), '');

    return BrandInfoModel(
      id: json['id'],
      name: rawName,
      slug: slug,
      logoUrl: normalizeImageUrl(json['logo_url']?.toString()),
      vehicleCategory: json['vehicle_category']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'logo_url': logoUrl,
        'vehicle_category': vehicleCategory,
      };
}

class BrandServiceCentreItem {
  final String branchId;
  final String name;
  final String? providerName;
  final String categoryId;
  final bool isAuthorized;
  final String? photoUrl;
  final String address;
  final String? landmark;
  final String? contactNumber;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;
  final String? distanceText;
  final double rating;
  final int reviewCount;
  final String? workingDays;
  final String? workingHours;
  final bool isOpen;
  final List<String> supportedBrands;
  final List<String> enabledCategories;
  final List<String> servicesOffered;

  const BrandServiceCentreItem({
    required this.branchId,
    required this.name,
    this.providerName,
    required this.categoryId,
    this.isAuthorized = false,
    this.photoUrl,
    required this.address,
    this.landmark,
    this.contactNumber,
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.distanceText,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.workingDays,
    this.workingHours,
    this.isOpen = true,
    this.supportedBrands = const [],
    this.enabledCategories = const [],
    this.servicesOffered = const [],
  });

  /// Returns the human-readable list of services offered by this centre
  List<String> get effectiveServices {
    if (servicesOffered.isNotEmpty) return servicesOffered;
    if (enabledCategories.isNotEmpty) {
      return enabledCategories.map((c) {
        return c
            .replaceAll('_', ' ')
            .split(' ')
            .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
            .join(' ');
      }).toList();
    }
    return const [];
  }

  factory BrandServiceCentreItem.fromJson(Map<String, dynamic> json) {
    final branchId = (json['branch_id'] ?? json['id'])?.toString() ?? '';
    final name = json['name']?.toString() ?? '';
    final providerName = json['provider_name']?.toString();
    final categoryId = (json['category_id'] ?? json['category_slug'] ?? 'workshop')?.toString() ?? 'workshop';
    final isAuthorized = json['is_authorized'] == true ||
        json['is_authorized'] == 1 ||
        json['is_authorized'] == '1';
    final photoUrl = normalizeImageUrl(json['photo_url']?.toString());
    final address = json['address']?.toString() ?? '';
    final landmark = json['landmark']?.toString();
    final contactNumber = json['contact_number']?.toString();

    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();
    final distanceKm = (json['distance_km'] as num?)?.toDouble();
    final distanceText = json['distance_text'] as String?;

    final rating = (json['rating'] as num?)?.toDouble() ?? 0.0;
    final reviewCount = (json['review_count'] as num?)?.toInt() ?? 0;

    final workingDays = json['working_days']?.toString();
    final workingHours = json['working_hours']?.toString();
    final isOpen = json['is_open'] == true ||
        json['is_open'] == 1 ||
        json['is_open'] == '1';

    final supportedBrands = (json['supported_brands'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];

    final enabledCategories = (json['enabled_categories'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];

    final servicesOfferedRaw = json['services_offered'] ?? json['services'];
    final List<String> servicesOffered;
    if (servicesOfferedRaw is List) {
      servicesOffered = servicesOfferedRaw
          .map((e) => e is Map ? e['name']?.toString() ?? '' : e.toString())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (servicesOfferedRaw is String && servicesOfferedRaw.isNotEmpty) {
      servicesOffered = servicesOfferedRaw.split(',').map((s) => s.trim()).toList();
    } else {
      servicesOffered = const [];
    }

    return BrandServiceCentreItem(
      branchId: branchId,
      name: name,
      providerName: providerName,
      categoryId: categoryId,
      isAuthorized: isAuthorized,
      photoUrl: photoUrl,
      address: address,
      landmark: landmark,
      contactNumber: contactNumber,
      latitude: lat,
      longitude: lng,
      distanceKm: distanceKm,
      distanceText: distanceText,
      rating: rating,
      reviewCount: reviewCount,
      workingDays: workingDays,
      workingHours: workingHours,
      isOpen: isOpen,
      supportedBrands: supportedBrands,
      enabledCategories: enabledCategories,
      servicesOffered: servicesOffered,
    );
  }

  WorkshopModel toWorkshopModel() {
    final effectiveServicesText = effectiveServices.isNotEmpty
        ? effectiveServices.join(', ')
        : (providerName ?? 'Authorized Service Centre');

    return WorkshopModel(
      id: branchId,
      name: name,
      imagePath: photoUrl != null && photoUrl!.isNotEmpty
          ? photoUrl!
          : AppImages.workshopManoda,
      isVerified: isAuthorized,
      rating: rating > 0 ? rating : 4.5,
      reviewCount: reviewCount,
      isOpen: isOpen,
      servicesOffered: effectiveServicesText,
      locationText: landmark != null && landmark!.isNotEmpty
          ? '$address ($landmark)'
          : address,
      distanceText: distanceText ?? (distanceKm != null ? '${distanceKm!.toStringAsFixed(1)} km away' : ''),
      etaText: workingHours ?? '',
      phoneNumber: contactNumber ?? '',
    );
  }
}

class BrandPaginationModel {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  const BrandPaginationModel({
    this.currentPage = 1,
    this.perPage = 15,
    this.total = 0,
    this.lastPage = 1,
  });

  bool get hasMore => currentPage < lastPage;

  factory BrandPaginationModel.fromJson(Map<String, dynamic> json) {
    return BrandPaginationModel(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 15,
      total: (json['total'] as num?)?.toInt() ?? 0,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'current_page': currentPage,
        'per_page': perPage,
        'total': total,
        'last_page': lastPage,
      };
}

class BrandServiceCentresResponse {
  final bool success;
  final String? message;
  final BrandInfoModel? brand;
  final List<BrandServiceCentreItem> serviceCentres;
  final BrandPaginationModel pagination;

  const BrandServiceCentresResponse({
    required this.success,
    this.message,
    this.brand,
    this.serviceCentres = const [],
    this.pagination = const BrandPaginationModel(),
  });

  factory BrandServiceCentresResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final message = json['message'] as String?;

    final data = json['data'];
    if (data is Map<String, dynamic>) {
      final brand = data['brand'] is Map<String, dynamic>
          ? BrandInfoModel.fromJson(data['brand'] as Map<String, dynamic>)
          : null;

      final centresList = (data['service_centres'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(BrandServiceCentreItem.fromJson)
              .toList() ??
          const [];

      final seen = <String>{};
      final uniqueCentres = <BrandServiceCentreItem>[];
      for (final c in centresList) {
        if (c.branchId.isEmpty || seen.add(c.branchId)) {
          uniqueCentres.add(c);
        }
      }

      final pagination = data['pagination'] is Map<String, dynamic>
          ? BrandPaginationModel.fromJson(data['pagination'] as Map<String, dynamic>)
          : const BrandPaginationModel();

      return BrandServiceCentresResponse(
        success: success,
        message: message,
        brand: brand,
        serviceCentres: uniqueCentres,
        pagination: pagination,
      );
    }

    return BrandServiceCentresResponse(
      success: success,
      message: message,
      serviceCentres: const [],
      pagination: const BrandPaginationModel(),
    );
  }
}
