import 'package:yathracare_provider/features/service_details/data/models/brand_item_model.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_offered_item_model.dart';

final class ServiceDetailsModel {
  const ServiceDetailsModel({
    this.serviceId = 'srv_1',
    this.serviceName = '',
    this.category = '',
    this.categoryId = '',
    this.branchId = 'branch_1',
    this.branchName = 'Main Branch',
    this.heroBannerPath,
    this.description = '',
    this.locationText = '',
    this.statusText = '',
    this.isOpen = true,
    this.servicesOffered = const <ServiceOfferedItemModel>[],
    this.brands = const <BrandItemModel>[],
    this.photos = const <String>[],
    this.rating = 0.0,
    int reviewsCount = 0,
    int? ratingCount,
    this.supportsServicesOffered = true,
    this.supportedVehicles = const <String>[],
    this.yearsOfExperience,
    this.customersServed,
    this.languages = const <String>[],
    this.paymentMethods = const <String>[],
    this.price,
    this.categorySpecificFields = const <String, dynamic>{},
  }) : reviewsCount = ratingCount ?? reviewsCount;

  final String serviceId;
  final String serviceName;
  final String category;
  final String categoryId;
  final String branchId;
  final String branchName;
  final String? heroBannerPath;
  final String description;
  final String locationText;
  final String statusText;
  final bool isOpen;
  final List<ServiceOfferedItemModel> servicesOffered;
  final List<BrandItemModel> brands;
  final List<String> photos;
  final double rating;
  final int reviewsCount;
  final bool supportsServicesOffered;
  final List<String> supportedVehicles;
  final int? yearsOfExperience;
  final int? customersServed;
  final List<String> languages;
  final List<String> paymentMethods;
  final double? price;
  final Map<String, dynamic> categorySpecificFields;

  ServiceDetailsModel copyWith({
    String? serviceId,
    String? serviceName,
    String? category,
    String? categoryId,
    String? branchId,
    String? branchName,
    String? heroBannerPath,
    String? description,
    String? locationText,
    String? statusText,
    bool? isOpen,
    List<ServiceOfferedItemModel>? servicesOffered,
    List<BrandItemModel>? brands,
    List<String>? photos,
    double? rating,
    int? reviewsCount,
    bool? supportsServicesOffered,
    List<String>? supportedVehicles,
    int? yearsOfExperience,
    int? customersServed,
    List<String>? languages,
    List<String>? paymentMethods,
    double? price,
    Map<String, dynamic>? categorySpecificFields,
  }) {
    return ServiceDetailsModel(
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      heroBannerPath: heroBannerPath ?? this.heroBannerPath,
      description: description ?? this.description,
      locationText: locationText ?? this.locationText,
      statusText: statusText ?? this.statusText,
      isOpen: isOpen ?? this.isOpen,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      brands: brands ?? this.brands,
      photos: photos ?? this.photos,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      supportsServicesOffered:
          supportsServicesOffered ?? this.supportsServicesOffered,
      supportedVehicles: supportedVehicles ?? this.supportedVehicles,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      customersServed: customersServed ?? this.customersServed,
      languages: languages ?? this.languages,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      price: price ?? this.price,
      categorySpecificFields:
          categorySpecificFields ?? this.categorySpecificFields,
    );
  }
}
