final class ServiceItemModel {
  const ServiceItemModel({
    required this.id,
    required this.name,
    required this.category,
    this.categorySlug = '',
    required this.location,
    this.imagePath,
    this.imageUrl,
    this.isApproved = false,
    this.isAvailable = true,
    this.isPartiallyFilled = false,
    this.statusBadge,
    this.statusColor,
    this.rating = 4.5,
    this.reviewsCount = 10,
    this.branchId,
    this.createdAt,
    this.serviceId,
    this.servicesOffered = const <String>[],
    this.subServices = const <ServiceItemModel>[],
    this.source,
    this.price,
  });

  final String id;
  final String name;
  final String category;
  final String categorySlug;
  final String location;
  final String? imagePath;
  final String? imageUrl;
  final bool isApproved;
  final bool isAvailable;
  final bool isPartiallyFilled;
  final String? statusBadge;
  final String? statusColor;
  final double rating;
  final int reviewsCount;
  final String? branchId;
  final DateTime? createdAt;
  final int? serviceId;
  final List<String> servicesOffered;
  final List<ServiceItemModel> subServices;
  final String? source;
  final double? price;

  ServiceItemModel copyWith({
    String? id,
    String? name,
    String? category,
    String? categorySlug,
    String? location,
    String? imagePath,
    String? imageUrl,
    bool? isApproved,
    bool? isAvailable,
    bool? isPartiallyFilled,
    String? statusBadge,
    String? statusColor,
    double? rating,
    int? reviewsCount,
    String? branchId,
    DateTime? createdAt,
    int? serviceId,
    List<String>? servicesOffered,
    List<ServiceItemModel>? subServices,
    String? source,
    double? price,
  }) {
    return ServiceItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      categorySlug: categorySlug ?? this.categorySlug,
      location: location ?? this.location,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      isApproved: isApproved ?? this.isApproved,
      isAvailable: isAvailable ?? this.isAvailable,
      isPartiallyFilled: isPartiallyFilled ?? this.isPartiallyFilled,
      statusBadge: statusBadge ?? this.statusBadge,
      statusColor: statusColor ?? this.statusColor,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      branchId: branchId ?? this.branchId,
      createdAt: createdAt ?? this.createdAt,
      serviceId: serviceId ?? this.serviceId,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      subServices: subServices ?? this.subServices,
      source: source ?? this.source,
      price: price ?? this.price,
    );
  }

  factory ServiceItemModel.fromJson(Map<String, dynamic> json) {
    final rawApproved = json['is_approved'];
    final rawStatus = json['status']?.toString().toUpperCase() ??
        json['status_badge']?.toString().toUpperCase();
    final bool parsedApproved = rawApproved == true ||
        rawApproved == 1 ||
        rawApproved == '1' ||
        rawApproved == 'true' ||
        rawApproved == 'approved' ||
        rawApproved == 'APPROVED' ||
        rawStatus == 'ACTIVE' ||
        rawStatus == 'APPROVED';

    final rawAvailable = json['is_available'];
    final bool parsedAvailable = rawAvailable == null ||
        rawAvailable == true ||
        rawAvailable == 1 ||
        rawAvailable == '1' ||
        rawAvailable == 'true';

    final rawPartiallyFilled = json['is_partially_filled'];
    final bool parsedPartiallyFilled = rawPartiallyFilled == true ||
        rawPartiallyFilled == 1 ||
        rawPartiallyFilled == '1' ||
        rawPartiallyFilled == 'true' ||
        rawStatus == 'DRAFT' ||
        rawStatus == 'PARTIAL' ||
        rawStatus == 'PARTIALLY_FILLED' ||
        rawStatus == 'PARTIALLY FILLED' ||
        rawStatus == 'INCOMPLETE';

    String? statusBadge = json['status_badge'] as String?;
    String? statusColor = json['status_color'] as String?;

    if (parsedPartiallyFilled && !parsedApproved) {
      statusBadge ??= 'Partially Filled';
      statusColor ??= '#F97316';
    }

    int? parsedServiceId;
    if (json['service_id'] != null) {
      if (json['service_id'] is int) {
        parsedServiceId = json['service_id'] as int;
      } else {
        parsedServiceId = int.tryParse(json['service_id'].toString());
      }
    }

    final List<String> parsedServicesOffered = [];
    final rawOffered = json['offered_services'] ?? json['services_offered'];
    if (rawOffered is List) {
      for (final item in rawOffered) {
        if (item != null) {
          final s = item.toString().trim();
          if (s.isNotEmpty && !parsedServicesOffered.contains(s)) {
            parsedServicesOffered.add(s);
          }
        }
      }
    }

    final List<ServiceItemModel> parsedSubServices = [];
    if (json['services'] is List) {
      for (final item in json['services'] as List) {
        if (item is Map<String, dynamic>) {
          parsedSubServices.add(ServiceItemModel.fromJson(item));
          final sName = item['name']?.toString().trim();
          if (sName != null && sName.isNotEmpty && !parsedServicesOffered.contains(sName)) {
            parsedServicesOffered.add(sName);
          }
        }
      }
    }

    final rawCategory = json['category'] as String? ?? 'Workshop';
    if (parsedServicesOffered.isEmpty && rawCategory.contains(',')) {
      for (final part in rawCategory.split(',')) {
        final trimmed = part.trim();
        if (trimmed.isNotEmpty && !parsedServicesOffered.contains(trimmed)) {
          parsedServicesOffered.add(trimmed);
        }
      }
    }

    return ServiceItemModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      category: rawCategory,
      categorySlug: json['category_slug'] as String? ?? '',
      location: json['location'] as String? ?? '',
      imagePath: json['image_path'] as String?,
      imageUrl: json['image_url'] as String?,
      isApproved: parsedApproved,
      isAvailable: parsedAvailable,
      isPartiallyFilled: parsedPartiallyFilled && !parsedApproved,
      statusBadge: statusBadge,
      statusColor: statusColor,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 10,
      branchId: json['branch_id']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      serviceId: parsedServiceId,
      servicesOffered: parsedServicesOffered,
      subServices: parsedSubServices,
      source: json['source']?.toString(),
      price: (json['price'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category,
      'category_slug': categorySlug,
      'location': location,
      if (imagePath != null) 'image_path': imagePath,
      if (imageUrl != null) 'image_url': imageUrl,
      'is_approved': isApproved,
      'is_available': isAvailable,
      'is_partially_filled': isPartiallyFilled,
      if (statusBadge != null) 'status_badge': statusBadge,
      if (statusColor != null) 'status_color': statusColor,
      'rating': rating,
      'reviews_count': reviewsCount,
      if (branchId != null) 'branch_id': branchId,
      if (serviceId != null) 'service_id': serviceId,
      if (source != null) 'source': source,
      if (price != null) 'price': price,
      if (servicesOffered.isNotEmpty) 'offered_services': servicesOffered,
      if (servicesOffered.isNotEmpty) 'services_offered': servicesOffered,
      if (subServices.isNotEmpty) 'services': subServices.map((e) => e.toJson()).toList(),
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
