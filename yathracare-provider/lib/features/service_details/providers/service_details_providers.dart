import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_details_model.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';

final serviceDetailsRepositoryProvider = Provider<ServiceDetailsRepository>((ref) {
  return const ApiServiceDetailsRepository();
});

/// Thrown when a category is not enabled or available on the selected branch,
/// or when the backend returns data contradicting the requested category.
class BranchServiceMismatchException implements Exception {
  final String categoryId;
  final String branchId;
  final String branchName;
  final String? details;

  const BranchServiceMismatchException({
    required this.categoryId,
    required this.branchId,
    required this.branchName,
    this.details,
  });

  @override
  String toString() =>
      details ??
      'Service "${ServiceIdentifiers.getDisplayName(categoryId)}" is not enabled for branch "$branchName".';
}

/// Tracks the active tab in Service Details Screen (0: About, 1: Photos, 2: Review)
final serviceDetailsTabProvider = StateProvider<int>((ref) => 0);

/// Tracks the currently selected branch ID in Service Details
final activeServiceDetailsBranchIdProvider = StateProvider<String>((ref) => 'branch_1');

class ServiceDetailsArgs {
  const ServiceDetailsArgs({
    required this.serviceId,
    this.serviceItem,
    this.categoryId,
    this.branchId,
  });

  final String serviceId;
  final ServiceItemModel? serviceItem;
  final String? categoryId;
  final String? branchId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceDetailsArgs &&
          other.serviceId == serviceId &&
          other.branchId == branchId &&
          other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(serviceId, branchId, categoryId);
}

/// Asynchronously loads and binds Service Details for a specific service and branch
final serviceDetailsProvider =
    FutureProvider.family<ServiceDetailsModel, ServiceDetailsArgs>(
        (ref, args) async {
  final repo = ref.watch(serviceDetailsRepositoryProvider);
  final branches = ref.watch(branchesProvider);
  final detailsMap = ref.watch(perServiceBusinessDetailsProvider);
  final onboardingRepo = ref.watch(onboardingRepositoryProvider);
  final inMemoryMain = ref.watch(businessMainPhotoPathsProvider);
  final inMemoryWork = ref.watch(businessWorkPhotoPathsProvider);

  final String effectiveBranchId =
      args.branchId ?? ref.watch(activeServiceDetailsBranchIdProvider);

  // 1. Determine normalized category ID
  final effectiveCatId = args.categoryId != null && args.categoryId!.isNotEmpty
      ? ServiceIdentifiers.normalize(args.categoryId!)
      : (args.serviceItem != null
          ? (args.serviceItem!.categorySlug.isNotEmpty
              ? ServiceIdentifiers.normalize(args.serviceItem!.categorySlug)
              : ServiceIdentifiers.normalize(args.serviceItem!.category))
          : ServiceIdentifiers.workshop);

  // 2. Fetch independent data concurrently: branch details, category details, and photos.
  // All provider futures/dependencies are watched synchronously upfront before any await.
  final branchFuture =
      ref.watch(branchDetailsProvider(effectiveBranchId).future);
  final photosFuture = ref
      .watch(branchServicesPhotosProvider(effectiveBranchId).future)
      .then<ServicesPhotosData?>((res) => res.data)
      .catchError((e) {
        debugPrint('ℹ️ [ServiceDetails] branchServicesPhotosProvider error: $e');
        return null;
      });
  final completeFuture =
      ref.watch(onboardingCompleteDetailsProvider.future);
  final categoryFuture = onboardingRepo
      .fetchCategoryBusinessDetails(
        categoryId: effectiveCatId,
        branchId: effectiveBranchId,
      )
      .then<ServiceBusinessDetailsModel?>((v) => v)
      .catchError((e) {
        debugPrint('ℹ️ [ServiceDetails] fetchCategoryBusinessDetails error: $e');
        return null;
      });

  final concurrentResults = await Future.wait([
    branchFuture,
    categoryFuture,
    photosFuture,
  ]);

  final effectiveBranch = concurrentResults[0] as BranchModel;
  ServiceBusinessDetailsModel? onboardingDetails =
      concurrentResults[1] as ServiceBusinessDetailsModel?;
  final pData = concurrentResults[2] as ServicesPhotosData?;

  // 3. Secondary Source: In-memory onboarding wizard details
  if (onboardingDetails == null) {
    final directKey = '$effectiveBranchId:$effectiveCatId';
    if (detailsMap.containsKey(directKey)) {
      onboardingDetails = detailsMap[directKey];
    } else if (detailsMap.containsKey(effectiveCatId) &&
        effectiveBranch.isPrimary) {
      onboardingDetails = detailsMap[effectiveCatId];
    }
  }

  // 4. Tertiary Source: Fallback to GET /api/onboarding/complete only if needed (pure Future await, zero ref calls)
  OnboardingCompleteData? completeData;
  if (onboardingDetails == null) {
    try {
      final completeRes = await completeFuture;
      completeData = completeRes.data;
    } catch (e) {
      debugPrint('ℹ️ [ServiceDetails] GET /api/onboarding/complete error: $e');
    }

    if (completeData != null && completeData.businessDetails.isNotEmpty) {
      final resolvedDetail =
          OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
        businessDetails: completeData.businessDetails,
        branchId: effectiveBranchId,
        categoryId: effectiveCatId,
        isPrimary: effectiveBranch.isPrimary,
      );
      if (resolvedDetail != null) {
        onboardingDetails = resolvedDetail.toServiceBusinessDetailsModel(
          categoryTitle: ServiceIdentifiers.getDisplayName(effectiveCatId),
        );
      }
    }
  }

  // 4.5 Branch & Category Eligibility Check (Strict validation, no fallback assuming support)
  final bool isBranchOfferingCategory = effectiveBranch.isCategoryEnabled(effectiveCatId) ||
      (completeData != null &&
          completeData.registeredBusinessTypes.any((r) =>
              r.isRegistered &&
              ServiceIdentifiers.normalize(r.categoryId) == effectiveCatId &&
              (r.branchIds.isEmpty ||
                  r.branchIds.contains(effectiveBranchId) ||
                  (effectiveBranch.isPrimary &&
                      (r.branchIds.contains('primary') ||
                          r.branchIds.contains(effectiveBranchId)))))) ||
      (onboardingDetails != null &&
          (onboardingDetails.branchId == effectiveBranchId ||
              (effectiveBranch.isPrimary &&
                  (onboardingDetails.branchId == null ||
                      onboardingDetails.branchId!.isEmpty))));

  if (!isBranchOfferingCategory) {
    throw BranchServiceMismatchException(
      categoryId: effectiveCatId,
      branchId: effectiveBranchId,
      branchName: effectiveBranch.name,
    );
  }

  if (onboardingDetails != null &&
      onboardingDetails.categoryId.isNotEmpty &&
      ServiceIdentifiers.normalize(onboardingDetails.categoryId) != effectiveCatId) {
    debugPrint(
        '⚠️ [ServiceDetails] Category mismatch: requested $effectiveCatId but API response returned ${onboardingDetails.categoryId}');
    throw BranchServiceMismatchException(
      categoryId: effectiveCatId,
      branchId: effectiveBranchId,
      branchName: effectiveBranch.name,
      details:
          'Service category mismatch: Expected ${ServiceIdentifiers.getDisplayName(effectiveCatId)} but received ${onboardingDetails.categoryId}.',
    );
  }

  // 5. Extract actual uploaded photos for this branch and category
  final List<String> realPhotos = [];
  if (pData != null) {
    for (final section in [pData.workPhotos, pData.mainPhotos]) {
      section.forEach((key, val) {
        if (_isPhotoKeyMatch(
          key: key,
          branchId: effectiveBranchId,
          isPrimary: effectiveBranch.isPrimary,
          categoryId: effectiveCatId,
        )) {
          _collectPhotoUrls(val, realPhotos);
        }
      });
    }
  }

  // Fallback to completeData for photos only if realPhotos is empty (pure Future await, zero ref calls)
  if (realPhotos.isEmpty && completeData == null) {
    try {
      final completeRes = await completeFuture;
      completeData = completeRes.data;
    } catch (_) {}
  }
  if (completeData != null) {
    final rawPhotos = completeData.rawPhotos;
    for (final sectionKey in [
      'work_photos',
      'all_work_photos',
      'main_photos',
      'all_main_photos'
    ]) {
      final section = rawPhotos[sectionKey];
      if (section is Map<String, dynamic>) {
        section.forEach((key, val) {
          if (_isPhotoKeyMatch(
            key: key,
            branchId: effectiveBranchId,
            isPrimary: effectiveBranch.isPrimary,
            categoryId: effectiveCatId,
          )) {
            _collectPhotoUrls(val, realPhotos);
          }
        });
      }
    }
  }

  // Merge in-memory picked photos (watched upfront before await)
  for (final section in [inMemoryMain, inMemoryWork]) {
    section.forEach((key, val) {
      if (_isPhotoKeyMatch(
        key: key,
        branchId: effectiveBranchId,
        isPrimary: effectiveBranch.isPrimary,
        categoryId: effectiveCatId,
      )) {
        _collectPhotoUrls(val, realPhotos);
      }
    });
  }


  final model = await repo.getServiceDetails(
    serviceId: args.serviceId,
    categoryId: effectiveCatId,
    branchId: effectiveBranchId,
    serviceItem: args.serviceItem,
    onboardingDetails: onboardingDetails,
    branch: effectiveBranch,
    allBranches: branches,
    photos: realPhotos,
  );

  debugPrint(
      '📱 [ServiceEditDiagnostic] Stage 7 - UI received ServiceDetailsModel for category=$effectiveCatId, branch=$effectiveBranchId: serviceName=${model.serviceName}, brands=${model.brands.map((b) => b.name).toList()}, supportedVehicles=${model.supportedVehicles}, categoryFields=${model.categorySpecificFields}');

  return model;
});

bool _isPhotoKeyMatch({
  required String key,
  required String branchId,
  required bool isPrimary,
  required String categoryId,
}) {
  final normKey = key.trim().toLowerCase();
  final normCat = ServiceIdentifiers.normalize(categoryId);

  // Check branch match
  bool branchMatch = false;
  if (normKey.startsWith('${branchId.toLowerCase()}:')) {
    branchMatch = true;
  } else if (isPrimary && (normKey.startsWith('branch_1:') || !normKey.contains(':'))) {
    branchMatch = true;
  }
  if (!branchMatch) return false;

  // Extract category part after branch prefix
  final catPartWithIndex = normKey.contains(':')
      ? normKey.substring(normKey.indexOf(':') + 1)
      : normKey;
  // Strip trailing indices like _0, _1, _2
  final catPart = catPartWithIndex.replaceAll(RegExp(r'_\d+$'), '');

  // Match canonical or alias category
  if (catPart == normCat) return true;
  if (normCat == ServiceIdentifiers.workshop &&
      (catPart == 'repair' || catPart == 'workshop')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.tyreRepair &&
      (catPart == 'tyre' || catPart == 'tyre_repair')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.taxiService &&
      (catPart == 'taxi' || catPart == 'call_taxi')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.marketplace &&
      (catPart == 'marketplace' || catPart == 'marketing_place')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.doorstepService &&
      (catPart == 'doorstep')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.vehicleDetailing &&
      (catPart == 'detailing' || catPart == 'vehicledetailing' || catPart == 'vehicle_detailing')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.vehicleCare &&
      (catPart == 'vehiclecare' || catPart == 'vehicle_care')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.vehicleScrap &&
      (catPart == 'scrap')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.rental &&
      (catPart == 'rentals')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.serviceStation &&
      (catPart == 'servicestation')) {
    return true;
  }
  if (normCat == ServiceIdentifiers.pollutionCheck &&
      (catPart == 'pollution')) {
    return true;
  }

  return false;
}

void _collectPhotoUrls(dynamic item, List<String> target) {
  if (item is List) {
    for (final i in item) {
      _collectPhotoUrls(i, target);
    }
  } else if (item is Map) {
    final rawUrl = item['url']?.toString() ??
        item['file_path']?.toString() ??
        item['path']?.toString();
    if (rawUrl != null && rawUrl.isNotEmpty) {
      final cleanUrl = _normalizePhotoUrl(rawUrl);
      if (cleanUrl != null && !target.contains(cleanUrl)) {
        target.add(cleanUrl);
      }
    }
  } else if (item is String) {
    final cleanUrl = _normalizePhotoUrl(item);
    if (cleanUrl != null && !target.contains(cleanUrl)) {
      target.add(cleanUrl);
    }
  }
}

String? _normalizePhotoUrl(String pathOrUrl) {
  final trimmed = pathOrUrl.trim();
  if (trimmed.isEmpty ||
      trimmed.toLowerCase().startsWith('photo ') ||
      trimmed.toLowerCase() == 'photo') {
    return null;
  }
  // If already a local file path on the device, verify that it actually exists
  try {
    final file = File(trimmed.replaceFirst('file://', ''));
    if (file.existsSync()) return trimmed;
  } catch (_) {}
  if (trimmed.startsWith('/data/') ||
      trimmed.startsWith('/storage/emulated/') ||
      trimmed.startsWith('file://') ||
      trimmed.startsWith('content://') ||
      RegExp(r'^[a-zA-Z]:[/\\]').hasMatch(trimmed)) {
    // If local file does not exist on this device, skip it to avoid broken image cards
    return null;
  }
  return ApiEndpoints.storageUrl(trimmed);
}
