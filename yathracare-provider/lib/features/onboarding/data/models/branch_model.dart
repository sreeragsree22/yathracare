import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Represents a physical branch/location for a service provider.
///
/// Each branch has its own independent identity, physical address,
/// working hours, contact info, and the set of service categories
/// enabled at this location.
class BranchModel {
  final String id;
  final String name;
  final String address;
  final String landmark;
  final double? latitude;
  final double? longitude;
  final String contactNumber;
  final String whatsappNumber;
  final String workingDays;
  final String workingHours;
  final bool isPrimary;
  final Set<String> enabledServiceCategoryIds;
  final bool isDocumentVerified;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final bool isDraft;
  final String? imageUrl;

  const BranchModel({
    required this.id,
    this.name = '',
    this.address = '',
    this.landmark = '',
    this.latitude,
    this.longitude,
    this.contactNumber = '',
    this.whatsappNumber = '',
    this.workingDays = '',
    this.workingHours = '',
    this.isPrimary = false,
    this.enabledServiceCategoryIds = const {},
    this.isDocumentVerified = false,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isDraft = false,
    this.imageUrl,
  });

  /// True if this branch has been confirmed by the backend and possesses an authentic server ID.
  bool get isServerConfirmed =>
      !isDraft && id.isNotEmpty && !id.contains('draft');

  String get displayName {
    if (isPrimary) {
      return name.trim().isNotEmpty ? name : 'Main Branch';
    }
    if (name.trim().isNotEmpty && name.trim().toLowerCase() != 'main branch') {
      return name;
    }
    return 'Branch ${id.length > 8 ? id.substring(id.length - 4) : id}';
  }

  /// Checks whether this branch has enabled the specified service category.
  bool isCategoryEnabled(String categoryId) {
    if (enabledServiceCategoryIds.isEmpty) return false;
    final norm = ServiceIdentifiers.normalize(categoryId);
    return enabledServiceCategoryIds.any((c) {
      final cNorm = ServiceIdentifiers.normalize(c);
      return cNorm == norm;
    });
  }

  BranchModel copyWith({
    String? id,
    String? name,
    String? address,
    String? landmark,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
    String? contactNumber,
    String? whatsappNumber,
    String? workingDays,
    String? workingHours,
    bool? isPrimary,
    Set<String>? enabledServiceCategoryIds,
    bool? isDocumentVerified,
    String? status,
    String? createdAt,
    String? updatedAt,
    bool? isDraft,
    String? imageUrl,
  }) {
    return BranchModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      isPrimary: isPrimary ?? this.isPrimary,
      enabledServiceCategoryIds:
          enabledServiceCategoryIds ?? this.enabledServiceCategoryIds,
      isDocumentVerified: isDocumentVerified ?? this.isDocumentVerified,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDraft: isDraft ?? this.isDraft,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    final parsedName = (json['name'] != null && json['name'].toString().trim().isNotEmpty)
        ? json['name'].toString().trim()
        : ((json['branch_name'] != null && json['branch_name'].toString().trim().isNotEmpty)
            ? json['branch_name'].toString().trim()
            : '');

    final parsedId = (json['id'] != null && json['id'].toString().trim().isNotEmpty)
        ? json['id'].toString().trim()
        : ((json['branch_id'] != null && json['branch_id'].toString().trim().isNotEmpty)
            ? json['branch_id'].toString().trim()
            : '');

    final parsedImage = json['image_url']?.toString() ??
        json['image']?.toString() ??
        json['photo_url']?.toString() ??
        json['photo']?.toString() ??
        json['branch_image']?.toString();

    return BranchModel(
      id: parsedId,
      name: parsedName,
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      latitude: json['latitude'] is num
          ? (json['latitude'] as num).toDouble()
          : (json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null),
      longitude: json['longitude'] is num
          ? (json['longitude'] as num).toDouble()
          : (json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null),
      contactNumber: json['contact_number']?.toString() ?? '',
      whatsappNumber: json['whatsapp_number']?.toString() ?? '',
      workingDays: json['working_days'] is List
          ? (json['working_days'] as List).join(', ')
          : (json['working_days']?.toString() ?? ''),
      workingHours: json['working_hours'] is Map
          ? '${(json['working_hours'] as Map)['open']} - ${(json['working_hours'] as Map)['close']}'
          : (json['working_hours']?.toString() ?? ''),
      isPrimary: json['is_primary'] == true ||
          json['is_primary'] == 1 ||
          json['is_primary'] == '1',
      enabledServiceCategoryIds: () {
        final Set<String> parsedEnabled = {};
        void extract(dynamic item) {
          if (item == null) return;
          if (item is String) {
            final s = item.trim();
            if (s.isNotEmpty) parsedEnabled.add(s);
          } else if (item is Map) {
            final val = item['category_id'] ??
                item['category_slug'] ??
                item['slug'] ??
                item['id'] ??
                item['category'] ??
                item['service_category'] ??
                item['service_id'] ??
                item['name'];
            if (val != null) {
              final s = val.toString().trim();
              if (s.isNotEmpty) parsedEnabled.add(s);
            }
          }
        }

        final rawLists = [
          json['enabled_service_category_ids'],
          json['available_services'],
          json['services'],
          json['branch_services'],
          json['categories'],
          json['enabled_services'],
        ];

        for (final list in rawLists) {
          if (list is List) {
            for (final item in list) {
              extract(item);
            }
          }
        }
        return parsedEnabled;
      }(),
      isDocumentVerified: json['is_document_verified'] == true ||
          json['is_document_verified'] == 1 ||
          json['is_document_verified'] == '1',
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      isDraft: false,
      imageUrl: parsedImage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'landmark': landmark,
      'latitude': latitude,
      'longitude': longitude,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'working_days': workingDays,
      'working_hours': workingHours,
      'is_primary': isPrimary,
      'enabled_service_category_ids': enabledServiceCategoryIds.toList(),
      'is_document_verified': isDocumentVerified,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (imageUrl != null) 'image_url': imageUrl,
    };
  }

  /// Builds the exact payload expected by POST /api/provider/branches
  Map<String, dynamic> toCreatePayload() {
    return {
      'name': name,
      'address': address,
      'landmark': landmark,
      'latitude': latitude,
      'longitude': longitude,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'working_days': workingDays,
      'working_hours': workingHours,
      'is_primary': isPrimary,
      'enabled_service_category_ids': enabledServiceCategoryIds.toList(),
    };
  }

  /// Converts this canonical branch to a [LocationItemModel] for backwards
  /// compatibility with legacy location widgets and stubs.
  LocationItemModel toLocationItemModel() {
    return LocationItemModel(
      id: id,
      name: name,
      address: address,
      landmark: landmark,
      contactNumber: contactNumber,
      whatsappNumber: whatsappNumber,
      isPrimary: isPrimary,
      latitude: latitude,
      longitude: longitude,
      availableServices: enabledServiceCategoryIds.toList(),
      isDocumentVerified: isDocumentVerified,
    );
  }

  /// Constructs a [BranchModel] from an existing [LocationItemModel].
  factory BranchModel.fromLocationItemModel(
    LocationItemModel loc, {
    String? workingDays,
    String? workingHours,
    Set<String>? enabledServices,
  }) {
    return BranchModel(
      id: loc.id,
      name: loc.name,
      address: loc.address,
      landmark: loc.landmark,
      latitude: loc.latitude,
      longitude: loc.longitude,
      contactNumber: loc.contactNumber,
      whatsappNumber: loc.whatsappNumber,
      workingDays: workingDays ?? 'Mon-Sun',
      workingHours: workingHours ?? '09:00 AM - 09:00 PM',
      isPrimary: loc.isPrimary,
      enabledServiceCategoryIds:
          enabledServices ?? loc.availableServices.toSet(),
      isDocumentVerified: loc.isDocumentVerified,
    );
  }
}
