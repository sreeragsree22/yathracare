import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class BranchDetailsResponse {
  final bool success;
  final String message;
  final BranchDetailsData? data;

  const BranchDetailsResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory BranchDetailsResponse.fromJson(Map<String, dynamic> json) {
    return BranchDetailsResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? BranchDetailsData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'data': data?.toJson(),
      };
}

class BranchLocationModel {
  final String address;
  final String? landmark;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;
  final String distanceText;
  final String etaText;

  const BranchLocationModel({
    this.address = '',
    this.landmark,
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.distanceText = 'Nearby',
    this.etaText = '',
  });

  factory BranchLocationModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BranchLocationModel();
    return BranchLocationModel(
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      distanceText: json['distance_text']?.toString() ?? 'Nearby',
      etaText: json['eta_text']?.toString() ??
          json['duration_text']?.toString() ??
          json['duration']?.toString() ??
          '',
    );
  }

  String get durationText => etaText;

  String get fullAddress {
    final cleanAddr = address.trim();
    final cleanLand = landmark?.trim();
    if (cleanLand != null && cleanLand.isNotEmpty) {
      if (cleanAddr.toLowerCase().contains(cleanLand.toLowerCase())) {
        return cleanAddr;
      }
      return cleanAddr.isNotEmpty ? '$cleanAddr (Near $cleanLand)' : cleanLand;
    }
    return cleanAddr.isNotEmpty ? cleanAddr : 'Address unavailable';
  }

  Map<String, dynamic> toJson() => {
        'address': address,
        'landmark': landmark,
        'latitude': latitude,
        'longitude': longitude,
        'distance_km': distanceKm,
        'distance_text': distanceText,
        'eta_text': etaText,
      };
}

class BranchContactModel {
  final String phone;
  final String whatsapp;
  final String email;
  final String website;

  const BranchContactModel({
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.website = '',
  });

  String get websiteUrl => website;

  factory BranchContactModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BranchContactModel();
    final p = json['phone']?.toString().trim() ?? '';
    final w = json['whatsapp']?.toString().trim() ?? '';
    return BranchContactModel(
      phone: p,
      whatsapp: w.isNotEmpty ? w : p,
      email: json['email']?.toString().trim() ?? '',
      website: json['website']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'whatsapp': whatsapp,
        'email': email,
        'website': website,
      };
}

class BranchTimingsModel {
  final String workingDays;
  final String workingHours;
  final bool isOpenNow;
  final String closesAtText;

  const BranchTimingsModel({
    this.workingDays = '',
    this.workingHours = '',
    this.isOpenNow = false,
    this.closesAtText = '',
  });

  String get workingDaysText => workingDays;
  String get workingHoursText => workingHours;
  bool get is24x7 =>
      workingHours.toLowerCase().contains('24') ||
      workingHours.toLowerCase().contains('round the clock');

  factory BranchTimingsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BranchTimingsModel();
    return BranchTimingsModel(
      workingDays: json['working_days']?.toString() ??
          json['working_days_text']?.toString() ??
          '',
      workingHours: json['working_hours']?.toString() ??
          json['working_hours_text']?.toString() ??
          '',
      isOpenNow: json['is_open_now'] == true ||
          json['is_open_now'] == 1 ||
          json['is_open_now'] == 'true',
      closesAtText: json['closes_at_text']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'working_days': workingDays,
        'working_hours': workingHours,
        'is_open_now': isOpenNow,
        'closes_at_text': closesAtText,
      };
}

class RatingDistributionModel {
  final int fiveStar;
  final int fourStar;
  final int threeStar;
  final int twoStar;
  final int oneStar;

  const RatingDistributionModel({
    this.fiveStar = 0,
    this.fourStar = 0,
    this.threeStar = 0,
    this.twoStar = 0,
    this.oneStar = 0,
  });

  factory RatingDistributionModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RatingDistributionModel();
    return RatingDistributionModel(
      fiveStar: (json['five_star'] as num?)?.toInt() ?? 0,
      fourStar: (json['four_star'] as num?)?.toInt() ?? 0,
      threeStar: (json['three_star'] as num?)?.toInt() ?? 0,
      twoStar: (json['two_star'] as num?)?.toInt() ?? 0,
      oneStar: (json['one_star'] as num?)?.toInt() ?? 0,
    );
  }

  double percentageForStar(int star) {
    final val = switch (star) {
      5 => fiveStar,
      4 => fourStar,
      3 => threeStar,
      2 => twoStar,
      1 => oneStar,
      _ => 0,
    };
    return (val / 100.0).clamp(0.0, 1.0);
  }

  String percentTextForStar(int star) {
    final val = switch (star) {
      5 => fiveStar,
      4 => fourStar,
      3 => threeStar,
      2 => twoStar,
      1 => oneStar,
      _ => 0,
    };
    return '$val%';
  }

  Map<String, dynamic> toJson() => {
        'five_star': fiveStar,
        'four_star': fourStar,
        'three_star': threeStar,
        'two_star': twoStar,
        'one_star': oneStar,
      };
}

class BranchRatingSummaryModel {
  final double averageRating;
  final int reviewCount;
  final RatingDistributionModel distribution;

  const BranchRatingSummaryModel({
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.distribution = const RatingDistributionModel(),
  });

  factory BranchRatingSummaryModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BranchRatingSummaryModel();
    return BranchRatingSummaryModel(
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      distribution: RatingDistributionModel.fromJson(
        json['distribution'] as Map<String, dynamic>?,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'average_rating': averageRating,
        'review_count': reviewCount,
        'distribution': distribution.toJson(),
      };
}

class BranchVerificationModel {
  final bool isVerified;
  final String status;
  final String badgeText;

  const BranchVerificationModel({
    this.isVerified = false,
    this.status = 'ACTIVE',
    this.badgeText = '',
  });

  factory BranchVerificationModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BranchVerificationModel();
    final verified = json['is_verified'] == true ||
        json['is_verified'] == 1 ||
        json['is_verified'] == 'true';
    return BranchVerificationModel(
      isVerified: verified,
      status: json['status']?.toString() ?? 'ACTIVE',
      badgeText: json['badge_text']?.toString() ??
          (verified ? 'Verified Partner' : ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'is_verified': isVerified,
        'status': status,
        'badge_text': badgeText,
      };
}

class BranchServiceOfferedModel {
  final String id;
  final String name;
  final String? iconUrl;

  const BranchServiceOfferedModel({
    required this.id,
    required this.name,
    this.iconUrl,
  });

  factory BranchServiceOfferedModel.fromJson(Map<String, dynamic> json) {
    final rawIcon = json['icon_url']?.toString().trim();
    final cleanIcon = (rawIcon != null &&
            (rawIcon.startsWith('http://') || rawIcon.startsWith('https://')))
        ? rawIcon
        : null;
    return BranchServiceOfferedModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      iconUrl: cleanIcon,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon_url': iconUrl,
      };
}

class BranchReviewItemModel {
  final String id;
  final String userName;
  final double rating;
  final String dateText;
  final String comment;

  const BranchReviewItemModel({
    required this.id,
    required this.userName,
    required this.rating,
    required this.dateText,
    required this.comment,
  });

  factory BranchReviewItemModel.fromJson(Map<String, dynamic> json) {
    return BranchReviewItemModel(
      id: json['id']?.toString() ?? '',
      userName: json['user_name']?.toString() ??
          json['userName']?.toString() ??
          'Customer',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      dateText: json['date_text']?.toString() ??
          json['dateText']?.toString() ??
          'Recently',
      comment: json['comment']?.toString() ?? '',
    );
  }

  bool get isDefaultPlaceholder =>
      id == 'default_rev_1' ||
      id.startsWith('default_') ||
      (userName == 'Rahul Menon' && comment.contains('Highly recommended!'));

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_name': userName,
        'rating': rating,
        'date_text': dateText,
        'comment': comment,
      };
}

class BranchReviewsPreviewModel {
  final double averageRating;
  final int totalReviews;
  final RatingDistributionModel? distribution;
  final List<BranchReviewItemModel> recentReviews;

  const BranchReviewsPreviewModel({
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.distribution,
    this.recentReviews = const [],
  });

  factory BranchReviewsPreviewModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BranchReviewsPreviewModel();
    final rawRecent = json['recent_reviews'];
    final List<BranchReviewItemModel> parsedRecent = [];
    if (rawRecent is List) {
      for (final r in rawRecent) {
        if (r is Map<String, dynamic>) {
          parsedRecent.add(BranchReviewItemModel.fromJson(r));
        }
      }
    }

    return BranchReviewsPreviewModel(
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      distribution: json['distribution'] is Map<String, dynamic>
          ? RatingDistributionModel.fromJson(
              json['distribution'] as Map<String, dynamic>,
            )
          : null,
      recentReviews: parsedRecent,
    );
  }

  bool get hasActualReviews => totalReviews > 0 && actualReviews.isNotEmpty;

  List<BranchReviewItemModel> get actualReviews {
    if (totalReviews <= 0) return const [];
    return recentReviews.where((r) => !r.isDefaultPlaceholder).toList();
  }

  Map<String, dynamic> toJson() => {
        'average_rating': averageRating,
        'total_reviews': totalReviews,
        'distribution': distribution?.toJson(),
        'recent_reviews': recentReviews.map((r) => r.toJson()).toList(),
      };
}

class BranchDetailsData {
  final String id;
  final String branchId;
  final String providerId;
  final String categoryId;
  final String name;
  final String? legalName;
  final String? thumbnailUrl;
  final List<String> photos;
  final BranchLocationModel location;
  final BranchContactModel contact;
  final BranchTimingsModel timings;
  final BranchRatingSummaryModel ratingSummary;
  final BranchVerificationModel verification;
  final String about;
  final int experienceYears;
  final String customersServed;
  final List<String> paymentMethods;
  final List<BranchServiceOfferedModel> servicesOffered;
  final List<String> supportedVehicles;
  final List<String> supportedBrands;
  final Map<String, dynamic> categorySpecificData;
  final BranchReviewsPreviewModel reviewsPreview;
  final String? staffCount;

  const BranchDetailsData({
    required this.id,
    required this.branchId,
    required this.providerId,
    required this.categoryId,
    required this.name,
    this.legalName,
    this.thumbnailUrl,
    this.photos = const [],
    this.location = const BranchLocationModel(),
    this.contact = const BranchContactModel(),
    this.timings = const BranchTimingsModel(),
    this.ratingSummary = const BranchRatingSummaryModel(),
    this.verification = const BranchVerificationModel(),
    this.about = '',
    this.experienceYears = 0,
    this.customersServed = '0',
    this.paymentMethods = const [],
    this.servicesOffered = const [],
    this.supportedVehicles = const [],
    this.supportedBrands = const [],
    this.categorySpecificData = const {},
    this.reviewsPreview = const BranchReviewsPreviewModel(),
    this.staffCount,
  });

  factory BranchDetailsData.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photos'];
    final List<String> parsedPhotos;
    if (rawPhotos is List) {
      final seenPhotos = <String>{};
      parsedPhotos = rawPhotos
          .map((e) => normalizeImageUrl(e?.toString()))
          .whereType<String>()
          .where((url) => seenPhotos.add(url))
          .toList();
    } else {
      parsedPhotos = const [];
    }

    final cleanThumb = normalizeImageUrl(json['thumbnail_url']?.toString());

    final bId = json['branch_id']?.toString() ?? json['id']?.toString() ?? '';

    // Helper to parse either List<dynamic> or comma-separated String with deduplication
    List<String> parseStringList(dynamic raw) {
      if (raw == null) return const [];
      final List<String> list;
      if (raw is List) {
        list = raw
            .map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (raw is String) {
        list = raw
            .split(',')
            .map((e) => e.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      } else {
        return const [];
      }
      final seen = <String>{};
      return list.where((item) => seen.add(item.toLowerCase())).toList();
    }

    // Payment methods
    final List<String> parsedPaymentMethods = parseStringList(
      json['payment_methods'] ??
          json['category_specific_data']?['payment_methods'],
    );

    // Services offered with deduplication
    final List<BranchServiceOfferedModel> parsedServices = [];
    final seenServiceNames = <String>{};
    final rawServices = json['services_offered'] ??
        json['services'] ??
        json['category_specific_data']?['services_offered'] ??
        json['category_specific_data']?['services'];
    if (rawServices is List) {
      for (final s in rawServices) {
        if (s is Map<String, dynamic>) {
          final model = BranchServiceOfferedModel.fromJson(s);
          if (seenServiceNames.add(model.name.toLowerCase())) {
            parsedServices.add(model);
          }
        } else if (s is String && s.trim().isNotEmpty) {
          final trimmed = s.trim();
          if (seenServiceNames.add(trimmed.toLowerCase())) {
            parsedServices.add(BranchServiceOfferedModel(
              id: trimmed.toLowerCase().replaceAll(' ', '_'),
              name: trimmed,
            ));
          }
        }
      }
    }

    // Supported vehicles
    final List<String> parsedVehicles = parseStringList(
      json['supported_vehicles'] ??
          json['category_specific_data']?['vehicles_supported'] ??
          json['category_specific_data']?['supported_vehicles'],
    );

    // Supported brands
    final List<String> parsedBrands = parseStringList(
      json['supported_brands'] ??
          json['category_specific_data']?['brands_supported'] ??
          json['category_specific_data']?['supported_brands'],
    );

    // Category specific data (preserving root-level compatibility fields if omitted inside category_specific_data)
    final Map<String, dynamic> catData =
        json['category_specific_data'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(json['category_specific_data'] as Map)
            : <String, dynamic>{};

    const rootCompatKeys = [
      'available_car_types',
      'available_bike_types',
      'available_vehicle_types',
      'fleet_vehicles',
      'taxi_vehicles',
      'vehicles',
      'available_slots',
      'total_slots',
      'slots_text',
      'available_ev_slots',
      'total_ev_slots',
      'popular_cars',
      'popular_bikes',
      'popular_rental_cars',
      'popular_rental_bikes',
    ];
    for (final k in rootCompatKeys) {
      if (!catData.containsKey(k) && json[k] != null) {
        catData[k] = json[k];
      }
    }

    // Experience & customers
    final exp = (json['experience_years'] as num?)?.toInt() ??
        (catData['years_of_experience'] as num?)?.toInt() ??
        (catData['experience_years'] as num?)?.toInt() ??
        0;

    final customers = json['customers_served']?.toString().trim() ??
        catData['customers_served']?.toString().trim() ??
        '0';

    final aboutText = json['about']?.toString().trim() ??
        catData['about']?.toString().trim() ??
        '';

    // Staff count
    final rawStaff = json['staff_count'] ??
        json['staff_members'] ??
        json['staff'] ??
        json['no_of_staff'] ??
        json['no_of_staffs'] ??
        json['number_of_staff'] ??
        json['staff_strength'] ??
        json['mechanics_count'] ??
        json['mechanic_count'] ??
        json['mechanics'] ??
        json['workers_count'] ??
        json['workers'] ??
        json['expert_staff'] ??
        json['primary_count'] ??
        json['total_staff'] ??
        json['team_size'] ??
        json['technicians_count'] ??
        json['technicians'] ??
        catData['staff_count'] ??
        catData['staff_members'] ??
        catData['staff'] ??
        catData['no_of_staff'] ??
        catData['no_of_staffs'] ??
        catData['number_of_staff'] ??
        catData['staff_strength'] ??
        catData['mechanics_count'] ??
        catData['mechanic_count'] ??
        catData['mechanics'] ??
        catData['workers_count'] ??
        catData['workers'] ??
        catData['expert_staff'] ??
        catData['primary_count'] ??
        catData['total_staff'] ??
        catData['team_size'] ??
        catData['technicians_count'] ??
        catData['technicians'];

    final String? parsedStaff;
    if (rawStaff is List) {
      parsedStaff = '${rawStaff.length} Staff';
    } else if (rawStaff != null &&
        rawStaff.toString().trim().isNotEmpty &&
        rawStaff.toString().trim() != '0') {
      final s = rawStaff.toString().trim();
      if (s.toLowerCase().contains('staff') ||
          s.toLowerCase().contains('worker') ||
          s.toLowerCase().contains('mechanic') ||
          s.toLowerCase().contains('people') ||
          s.toLowerCase().contains('member')) {
        parsedStaff = s;
      } else {
        final parsed = int.tryParse(s);
        if (parsed != null && parsed > 0) {
          parsedStaff = '$parsed Staff';
        } else {
          parsedStaff = s;
        }
      }
    } else {
      final assigned = json['assigned_staff'] ?? catData['assigned_staff'];
      if (assigned is List && assigned.isNotEmpty) {
        parsedStaff = '${assigned.length} Staff';
      } else {
        parsedStaff = null;
      }
    }

    return BranchDetailsData(
      id: json['id']?.toString() ?? bId,
      branchId: bId,
      providerId: json['provider_id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      legalName: json['legal_name']?.toString(),
      thumbnailUrl: cleanThumb,
      photos: parsedPhotos,
      location: BranchLocationModel.fromJson(
        json['location'] as Map<String, dynamic>?,
      ),
      contact: () {
        final contactMap = json['contact'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(json['contact'] as Map)
            : <String, dynamic>{};
        if ((contactMap['website'] == null ||
                contactMap['website'].toString().isEmpty) &&
            json['website'] != null) {
          contactMap['website'] = json['website'];
        }
        return BranchContactModel.fromJson(contactMap);
      }(),
      timings: () {
        final timingsMap = json['timings'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(json['timings'] as Map)
            : <String, dynamic>{};
        final days = timingsMap['working_days'] ??
            timingsMap['working_days_text'] ??
            json['working_days'] ??
            json['working_days_text'] ??
            catData['working_days'] ??
            catData['working_days_text'];
        if (days != null && days.toString().trim().isNotEmpty) {
          timingsMap['working_days'] = days.toString().trim();
        }
        final hours = timingsMap['working_hours'] ??
            timingsMap['working_hours_text'] ??
            json['working_hours'] ??
            json['working_hours_text'] ??
            json['opening_hours'] ??
            catData['working_hours'] ??
            catData['working_hours_text'] ??
            catData['opening_hours'];
        if (hours != null && hours.toString().trim().isNotEmpty) {
          timingsMap['working_hours'] = hours.toString().trim();
        }
        final openNow = timingsMap['is_open_now'] ??
            json['is_open_now'] ??
            json['is_open'] ??
            catData['is_open_now'] ??
            catData['is_open'];
        if (openNow != null) {
          timingsMap['is_open_now'] = openNow;
        }
        final closesAt = timingsMap['closes_at_text'] ??
            json['closes_at_text'] ??
            catData['closes_at_text'];
        if (closesAt != null && closesAt.toString().trim().isNotEmpty) {
          timingsMap['closes_at_text'] = closesAt.toString().trim();
        }
        return BranchTimingsModel.fromJson(timingsMap);
      }(),
      ratingSummary: BranchRatingSummaryModel.fromJson(
        json['rating_summary'] as Map<String, dynamic>?,
      ),
      verification: BranchVerificationModel.fromJson(
        json['verification'] as Map<String, dynamic>?,
      ),
      about: aboutText,
      experienceYears: exp,
      customersServed: customers,
      paymentMethods: parsedPaymentMethods,
      servicesOffered: parsedServices,
      supportedVehicles: parsedVehicles,
      supportedBrands: parsedBrands,
      categorySpecificData: catData,
      reviewsPreview: BranchReviewsPreviewModel.fromJson(
        json['reviews_preview'] as Map<String, dynamic>?,
      ),
      staffCount: parsedStaff,
    );
  }

  String get displayName =>
      name.isNotEmpty ? name : (legalName ?? 'Branch Details');
  String get displayAddress => location.fullAddress;
  String get displayDistance =>
      location.distanceText.isNotEmpty ? location.distanceText : 'Nearby';
  String get displayEta => location.etaText;
  String get phone => contact.phone;
  String get whatsapp =>
      contact.whatsapp.isNotEmpty ? contact.whatsapp : contact.phone;
  String get email => contact.email;
  String get website => contact.website;
  bool get hasActualReviews => reviewsPreview.hasActualReviews;
  BranchReviewItemModel? get actualRecentReview =>
      reviewsPreview.actualReviews.isNotEmpty
          ? reviewsPreview.actualReviews.first
          : null;

  String get jobsCompleted {
    final raw = categorySpecificData['jobs_completed'] ??
        categorySpecificData['jobs_done'] ??
        categorySpecificData['total_jobs'];
    if (raw == null) return '';
    if (raw is num) {
      return raw.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    final s = raw.toString().trim();
    final parsed = int.tryParse(s.replaceAll(',', ''));
    if (parsed != null && parsed >= 1000) {
      return parsed.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    return s;
  }

  String get serviceRadius {
    final raw = categorySpecificData['service_radius'] ??
        categorySpecificData['radius'] ??
        categorySpecificData['service_area'];
    if (raw == null) return '';
    final s = raw.toString().trim();
    if (s.isEmpty) return '';
    if (RegExp(r'^\d+$').hasMatch(s)) {
      return '${s}km';
    }
    return s;
  }

  String get languagesKnown {
    final raw = categorySpecificData['languages_known'] ??
        categorySpecificData['languages'] ??
        categorySpecificData['languages_spoken'];
    if (raw == null) return '';
    if (raw is List) {
      return raw
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .join(', ');
    }
    return raw.toString().trim();
  }

  List<String> get supportedTyreBrands {
    final raw = categorySpecificData['supported_tyre_brands'] ??
        categorySpecificData['tyre_brands'] ??
        categorySpecificData['tyre_brands_supported'];
    if (raw == null) return const [];
    if (raw is List) {
      return raw
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (raw is String) {
      return raw
          .split(',')
          .map((e) => e.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return const [];
  }

  String get experienceText {
    if (experienceYears > 0) {
      return '$experienceYears ${experienceYears == 1 ? 'year' : 'years'}';
    }
    final raw = categorySpecificData['experience_text'] ??
        categorySpecificData['years_of_experience'];
    if (raw is num && raw > 0) {
      return '$raw ${raw == 1 ? 'year' : 'years'}';
    }
    if (raw != null && raw.toString().trim().isNotEmpty) {
      final s = raw.toString().trim();
      return s.toLowerCase().contains('year') ? s : '$s years';
    }
    return '';
  }

  String get staffMembers {
    if (staffCount != null && staffCount!.isNotEmpty) {
      return staffCount!;
    }
    final raw = categorySpecificData['staff_count'] ??
        categorySpecificData['staff_members'] ??
        categorySpecificData['staff'] ??
        categorySpecificData['no_of_staff'] ??
        categorySpecificData['no_of_staffs'] ??
        categorySpecificData['number_of_staff'] ??
        categorySpecificData['staff_strength'] ??
        categorySpecificData['mechanics_count'] ??
        categorySpecificData['mechanic_count'] ??
        categorySpecificData['mechanics'] ??
        categorySpecificData['workers_count'] ??
        categorySpecificData['workers'] ??
        categorySpecificData['expert_staff'] ??
        categorySpecificData['primary_count'] ??
        categorySpecificData['total_staff'] ??
        categorySpecificData['team_size'] ??
        categorySpecificData['technicians_count'] ??
        categorySpecificData['technicians'];

    if (raw is List) {
      return '${raw.length} Staff';
    }
    if (raw != null) {
      final s = raw.toString().trim();
      if (s.isNotEmpty && s != '0') {
        if (s.toLowerCase().contains('staff') ||
            s.toLowerCase().contains('worker') ||
            s.toLowerCase().contains('mechanic') ||
            s.toLowerCase().contains('people') ||
            s.toLowerCase().contains('member')) {
          return s;
        }
        final parsed = int.tryParse(s);
        if (parsed != null && parsed > 0) {
          return '$parsed Staff';
        }
        return s;
      }
    }

    final assigned = categorySpecificData['assigned_staff'];
    if (assigned is List && assigned.isNotEmpty) {
      return '${assigned.length} Staff';
    }

    return '';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'provider_id': providerId,
        'category_id': categoryId,
        'name': name,
        'legal_name': legalName,
        'thumbnail_url': thumbnailUrl,
        'photos': photos,
        'location': location.toJson(),
        'contact': contact.toJson(),
        'timings': timings.toJson(),
        'rating_summary': ratingSummary.toJson(),
        'verification': verification.toJson(),
        'about': about,
        'experience_years': experienceYears,
        'customers_served': customersServed,
        'payment_methods': paymentMethods,
        'services_offered': servicesOffered.map((s) => s.toJson()).toList(),
        'supported_vehicles': supportedVehicles,
        'supported_brands': supportedBrands,
        'category_specific_data': categorySpecificData,
        'reviews_preview': reviewsPreview.toJson(),
      };
}
