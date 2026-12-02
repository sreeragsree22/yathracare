import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class RecentlyViewedRecord {
  // Legacy / Direct access fields
  final String itemId;
  final String itemType;
  final DateTime visitedAt;

  // Dynamic API fields (GET /api/user/recently-viewed)
  final String id;
  final String branchId;
  final String title;
  final String name;
  final String categoryId;
  final String serviceType;
  final String rating;
  final String reviews;
  final List<String> location;
  final String locationText;
  final String photoUrl;
  final String imagePath;
  final String contactNumber;
  final DateTime? viewedAt;

  const RecentlyViewedRecord({
    required this.itemId,
    required this.itemType,
    required this.visitedAt,
    this.id = '',
    this.branchId = '',
    this.title = '',
    this.name = '',
    this.categoryId = '',
    this.serviceType = '',
    this.rating = '4.5',
    this.reviews = '',
    this.location = const [],
    this.locationText = '',
    this.photoUrl = '',
    this.imagePath = '',
    this.contactNumber = '',
    this.viewedAt,
  });

  String get effectiveId =>
      branchId.isNotEmpty ? branchId : (id.isNotEmpty ? id : itemId);

  String get effectiveTitle =>
      title.isNotEmpty ? title : (name.isNotEmpty ? name : 'Service Center');

  String get effectiveCategory => categoryId.isNotEmpty
      ? categoryId
      : (serviceType.isNotEmpty ? serviceType : itemType);

  String get effectiveLocation {
    if (locationText.isNotEmpty) return locationText;
    if (location.isNotEmpty) return location.join(', ');
    return '';
  }

  String get effectiveImage {
    final direct = photoUrl.isNotEmpty ? photoUrl : imagePath;
    return normalizeImageUrl(direct) ?? '';
  }

  String get effectivePhone => contactNumber;

  double get ratingValue => double.tryParse(rating) ?? 4.5;

  factory RecentlyViewedRecord.fromJson(Map<String, dynamic> json) {
    final idStr = json['id']?.toString() ?? '';
    final branchIdStr = json['branch_id']?.toString() ?? idStr;
    final titleStr = json['title']?.toString() ?? '';
    final nameStr = json['name']?.toString() ?? titleStr;
    final catIdStr = json['category_id']?.toString() ?? '';
    final sTypeStr = json['service_type']?.toString() ?? catIdStr;

    // Parse location (can be List or String)
    List<String> locList = [];
    if (json['location'] is List) {
      locList = (json['location'] as List)
          .map((e) => e?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (json['location'] is String) {
      locList = [json['location'] as String];
    }

    final locTextStr = json['location_text']?.toString() ??
        (locList.isNotEmpty ? locList.join(', ') : '');

    DateTime? vAt;
    if (json['viewed_at'] != null) {
      vAt = DateTime.tryParse(json['viewed_at'].toString());
    }

    final visitedTime = vAt ?? DateTime.now();

    return RecentlyViewedRecord(
      itemId: branchIdStr,
      itemType: catIdStr.isNotEmpty ? catIdStr : sTypeStr,
      visitedAt: visitedTime,
      id: idStr,
      branchId: branchIdStr,
      title: titleStr,
      name: nameStr,
      categoryId: catIdStr,
      serviceType: sTypeStr,
      rating: json['rating']?.toString() ?? '4.5',
      reviews: json['reviews']?.toString() ?? '',
      location: locList,
      locationText: locTextStr,
      photoUrl: json['photo_url']?.toString() ?? '',
      imagePath: json['image_path']?.toString() ?? '',
      contactNumber: json['contact_number']?.toString() ??
          json['phone']?.toString() ??
          json['phone_number']?.toString() ??
          '',
      viewedAt: vAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemType': itemType,
      'visitedAt': visitedAt.toIso8601String(),
      'id': id,
      'branch_id': branchId,
      'title': title,
      'name': name,
      'category_id': categoryId,
      'service_type': serviceType,
      'rating': rating,
      'reviews': reviews,
      'location': location,
      'location_text': locationText,
      'photo_url': photoUrl,
      'image_path': imagePath,
      'contact_number': contactNumber,
      'viewed_at': viewedAt?.toIso8601String(),
    };
  }

  factory RecentlyViewedRecord.fromMap(Map<String, dynamic> map) {
    return RecentlyViewedRecord.fromJson(map);
  }
}
