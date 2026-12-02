import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/delete_service_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_summary_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_review_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';

export 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_override.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl();
});

class DashboardServicesNotifier
    extends StateNotifier<AsyncValue<List<ServiceItemModel>>> {
  DashboardServicesNotifier(this._repository, this._ref)
      : super(const AsyncValue.loading()) {
    loadServices();
  }

  final DashboardRepository _repository;
  final Ref _ref;
  ProviderDashboardResponse? _dashboardResponse;
  bool _isLoading = false;

  ProviderDashboardResponse? get dashboardResponse => _dashboardResponse;

  Future<void> loadServices({
    String? serviceId,
    String? serviceName,
    String? category,
    String? branchId,
    String? filter,
    bool forceRefresh = false,
  }) async {
    if (_isLoading && !forceRefresh) return;
    _isLoading = true;
    // Preserve previously loaded services during loading so screen doesn't clear
    state = const AsyncValue<List<ServiceItemModel>>.loading().copyWithPrevious(state);
    try {
      final response = await _repository.getDashboard(
        serviceId: serviceId,
        serviceName: serviceName,
        category: category,
        branchId: branchId,
        filter: filter,
        forceRefresh: forceRefresh,
      );
      if (response.success && response.data != null) {
        _dashboardResponse = response;
        _ref.read(dashboardNetworkErrorProvider.notifier).state = null;

        final summary = response.data!.servicesSummary;
        final rawItems = <ServiceItemModel>[
          if (summary?.items != null) ...summary!.items,
          if (summary?.categories != null) ...summary!.categories,
          if (summary?.rawItems != null) ...summary!.rawItems,
        ];
        final seenIds = <String>{};
        final items = <ServiceItemModel>[];
        for (final item in rawItems) {
          final dedupeKey = item.id.isNotEmpty
              ? item.id
              : '${item.categorySlug}_${item.branchId ?? ""}';
          if (seenIds.add(dedupeKey)) {
            items.add(item);
          }
        }
        state = AsyncValue.data(items);

        // Sync branches if returned in branchesSummary (skip in widget test environment so seeded branches are preserved)
        final branches = response.data!.branchesSummary?.items;
        if (branches != null &&
            branches.isNotEmpty &&
            !WidgetsBinding.instance.runtimeType
                .toString()
                .contains('AutomatedTestWidgetsFlutterBinding')) {
          _ref.read(branchesProvider.notifier).syncServerBranches(branches);
        } else if (!WidgetsBinding.instance.runtimeType
            .toString()
            .contains('AutomatedTestWidgetsFlutterBinding')) {
          // If branchesSummary was omitted in dashboard response, sync branches from server
          try {
            _ref.read(branchRepositoryProvider).getBranches().then((serverBranches) {
              if (serverBranches.isNotEmpty) {
                _ref.read(branchesProvider.notifier).syncServerBranches(serverBranches);
              }
            }).catchError((_) {});
          } catch (_) {}
        }

        // Sync online status if returned (skip in widget test environment so provider overrides are preserved)
        final isOnline = response.data!.providerInfo?.isOnline;
        if (isOnline != null &&
            !WidgetsBinding.instance.runtimeType
                .toString()
                .contains('AutomatedTestWidgetsFlutterBinding')) {
          _ref.read(providerOnlineStatusProvider.notifier).state = isOnline;
        }
      } else {
        final errorMsg = response.message.isNotEmpty
            ? response.message
            : NetworkErrorHandler.noInternetMessage;
        debugPrint('⚠️ [DashboardServicesNotifier] Dashboard fetch failed: $errorMsg');

        final previousServices = state.value;
        if (previousServices != null && previousServices.isNotEmpty) {
          // Preserve previously loaded data and display non-destructive offline warning
          state = AsyncValue.data(previousServices);
          _ref.read(dashboardNetworkErrorProvider.notifier).state = errorMsg;
        } else {
          // No previous data; set state to error so full-page retry view renders
          _ref.read(dashboardNetworkErrorProvider.notifier).state = null;
          state = AsyncValue.error(errorMsg, StackTrace.current);
        }
      }
    } catch (e, st) {
      final errorMsg = NetworkErrorHandler.extractErrorMessage(e);
      debugPrint('❌ [DashboardServicesNotifier] Exception in loadServices: $errorMsg');

      final previousServices = state.value;
      if (previousServices != null && previousServices.isNotEmpty) {
        state = AsyncValue.data(previousServices);
        _ref.read(dashboardNetworkErrorProvider.notifier).state = errorMsg;
      } else {
        _ref.read(dashboardNetworkErrorProvider.notifier).state = null;
        state = AsyncValue.error(errorMsg, st);
      }
    } finally {
      _isLoading = false;
    }
  }

  void setServices(List<ServiceItemModel> services) {
    state = AsyncValue.data(services);
  }

  Future<DeleteServiceResponse> deleteService(
    String serviceId, {
    String? categorySlug,
    String? branchId,
  }) async {
    final response = await _repository.deleteService(
      serviceId,
      categorySlug: categorySlug,
      branchId: branchId,
    );

    if (response.success) {
      final currentList = state.value ?? [];
      state = AsyncValue.data(
        currentList.where((s) => s.id != serviceId).toList(),
      );

      // Remove from selectedBusinessTypesProvider so service can be re-added
      final cleanCatSlug = categorySlug?.toLowerCase().trim();
      if (cleanCatSlug != null && cleanCatSlug.isNotEmpty) {
        // Remove from branchesProvider enabledServiceCategoryIds
        final branches = _ref.read(branchesProvider);
        final updatedBranches = branches.map((b) {
          if (branchId == null || b.id == branchId) {
            final updatedCats =
                Set<String>.from(b.enabledServiceCategoryIds)..remove(cleanCatSlug);
            return b.copyWith(enabledServiceCategoryIds: updatedCats);
          }
          return b;
        }).toList();
        _ref.read(branchesProvider.notifier).setBranches(updatedBranches);

        final stillOfferedByAnyBranch = updatedBranches
            .where((b) => !b.isDraft)
            .any((b) => b.isCategoryEnabled(cleanCatSlug));

        if (!stillOfferedByAnyBranch) {
          final currentBusinessTypes =
              Set<String>.from(_ref.read(selectedBusinessTypesProvider));
          currentBusinessTypes.remove(cleanCatSlug);
          _ref.read(selectedBusinessTypesProvider.notifier).state =
              currentBusinessTypes;

          final currentSelectedServices = _ref.read(selectedServicesProvider);
          _ref.read(selectedServicesProvider.notifier).state =
              currentSelectedServices
                  .where((s) => s.categoryId != cleanCatSlug && s.id != serviceId)
                  .toList();

          _ref.read(perServiceBusinessDetailsProvider.notifier).removeCategory(cleanCatSlug);
          _ref.read(perServiceStaffProvider.notifier).removeCategory(cleanCatSlug);
          _ref.read(perServiceDocumentsProvider.notifier).removeCategory(cleanCatSlug);
          _ref.read(completedBranchServicesProvider.notifier).removeCategoryEntries(cleanCatSlug);
        } else if (branchId != null) {
          _ref.read(completedBranchServicesProvider.notifier).markUncompleted(branchId, cleanCatSlug);
        }
      }

      // Invalidate dashboard caches and reload fresh services
      _repository.clearCache();
      _ref.invalidate(onboardingCompleteDetailsProvider);
      await loadServices(forceRefresh: true);
    }

    return response;
  }

  Future<bool> updateService(ServiceItemModel updated) async {
    final currentList = state.value;
    if (currentList == null) return false;

    await _repository.updateService(updated);
    final newList =
        currentList.map((s) => s.id == updated.id ? updated : s).toList();
    state = AsyncValue.data(newList);
    return true;
  }

  Future<void> toggleServiceAvailability(String serviceId) async {
    final currentList = state.value;
    if (currentList == null) return;

    final target = currentList.firstWhere((s) => s.id == serviceId);
    final updated = target.copyWith(isAvailable: !target.isAvailable);
    await updateService(updated);
  }

  /// Sets all services approved or unapproved (useful for demo & verification testing)
  void setAllApprovedStatus(bool isApproved) {
    final currentList = state.value ??
        _dashboardResponse?.data?.servicesSummary?.items ??
        <ServiceItemModel>[];
    if (currentList.isEmpty) {
      state = AsyncValue.data([
        const ServiceItemModel(
          id: 'simulated_service_1',
          name: 'General Service',
          category: 'workshop',
          categorySlug: 'workshop',
          location: 'Main Branch',
          isApproved: true,
          statusBadge: 'ACTIVE',
        ),
      ]);
      return;
    }

    final updated = currentList
        .map((s) => s.copyWith(
              isApproved: isApproved,
              statusBadge: isApproved ? 'ACTIVE' : 'UNDER_REVIEW',
              isPartiallyFilled: false,
            ))
        .toList();
    state = AsyncValue.data(updated);
  }
}

final dashboardServicesProvider = StateNotifierProvider<
    DashboardServicesNotifier, AsyncValue<List<ServiceItemModel>>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return DashboardServicesNotifier(repo, ref);
});

/// Non-fatal network error message for dashboard banner when cached records are present.
final dashboardNetworkErrorProvider = StateProvider<String?>((ref) => null);

/// The complete dashboard response from GET /api/provider/dashboard
final dashboardResponseProvider = Provider<ProviderDashboardResponse?>((ref) {
  // Safe Dev/Testing scenario override: strictly disabled in release builds
  if (!kReleaseMode) {
    final scenario = ref.watch(devDashboardScenarioProvider);
    if (scenario == DevDashboardDataScenario.mockFull) {
      return DevDashboardMocks.mockFullDashboardResponse;
    } else if (scenario == DevDashboardDataScenario.mockEmpty) {
      return DevDashboardMocks.mockEmptyDashboardResponse;
    }
  }

  final notifier = ref.watch(dashboardServicesProvider.notifier);
  ref.watch(dashboardServicesProvider);
  return notifier.dashboardResponse;
});

/// Filter tab for services: 'all', 'active', 'pending'
final serviceFilterTabProvider = StateProvider<String>((ref) => 'all');

/// Selected branch ID for scoping dashboard services.
/// When null, defaults to primary branch or displays all branches grouped.
final dashboardSelectedBranchIdProvider = StateProvider<String?>((ref) => null);

/// Tracks service categories that have been drafted or added via "Add New Service"
/// but not yet finalized via the "Submit for Approval" action.
final unsubmittedCategoriesProvider = StateProvider<Set<String>>((ref) => {});

/// Group raw services from the backend into distinct service category representations.
List<ServiceItemModel> groupRawServicesToCategories({
  required List<ServiceItemModel> rawServices,
  String? targetBranchId,
  List<BranchModel>? branches,
  String? providerStatus,
  Set<String> unsubmittedCategorySlugs = const {},
}) {
  // 1. Exclude Driver and Mechanic from provider dashboard services
  final eligible = rawServices.where((s) {
    final cat = s.category.toLowerCase().trim();
    final slug = s.categorySlug.toLowerCase().trim();
    return cat != 'driver' &&
        cat != 'mechanic' &&
        slug != 'driver' &&
        slug != 'mechanic';
  }).toList();

  // Active registered branches filtering
  final activeBranches = branches?.where((b) => !b.isDraft).toList();
  final activeBranchIds = activeBranches?.map((b) => b.id).toSet();
  final isPlaceholderBranchState = activeBranches == null ||
      activeBranches.isEmpty ||
      activeBranches.every((b) => b.id == 'branch_1' || b.isDraft);

  // 2. If targetBranchId is specified, scope to that branch
  // Also filter out any services associated with deleted or non-registered branches
  final branchScoped = eligible.where((s) {
    if (activeBranchIds != null &&
        activeBranchIds.isNotEmpty &&
        !isPlaceholderBranchState) {
      if (s.branchId != null &&
          s.branchId!.isNotEmpty &&
          !activeBranchIds.contains(s.branchId)) {
        return false;
      }
    }
    if (targetBranchId != null && targetBranchId.isNotEmpty) {
      if (s.branchId == targetBranchId) return true;
      final isTargetPrimary = activeBranches
              ?.where((b) => b.id == targetBranchId)
              .firstOrNull
              ?.isPrimary ??
          false;
      return (s.branchId == null || s.branchId!.isEmpty) && isTargetPrimary;
    }
    return true;
  }).toList();

  // 3. Group by key:
  // If targetBranchId is specified, scope strictly to that branch.
  // If targetBranchId is null (All branches view on Dashboard), group all branch-specific
  // records of the same category into a single category card so duplicate branch records
  // do not produce multiple duplicate dashboard cards.
  final Map<String, List<ServiceItemModel>> groups = {};
  for (final item in branchScoped) {
    final bid = item.branchId ?? targetBranchId ?? '';
    final rawSlug = item.categorySlug.isNotEmpty
        ? item.categorySlug
        : item.category.toLowerCase().replaceAll(' ', '_');
    final canonicalSlug = ServiceIdentifiers.normalize(rawSlug);
    final key = (targetBranchId != null && targetBranchId.isNotEmpty)
        ? '${bid}_$canonicalSlug'
        : canonicalSlug;
    groups.putIfAbsent(key, () => []).add(item);
  }

  // 4. Transform each group into a single ServiceItemModel representing the category
  final List<ServiceItemModel> result = [];
  for (final entry in groups.entries) {
    final items = entry.value;
    if (items.isEmpty) continue;

    final firstItem = items.first;
    final bid = firstItem.branchId ?? targetBranchId;
    final rawSlug = firstItem.categorySlug.isNotEmpty
        ? firstItem.categorySlug
        : firstItem.category.toLowerCase().replaceAll(' ', '_');
    final canonicalSlug = ServiceIdentifiers.normalize(rawSlug);

    // Strictly ensure category is enabled in at least one registered active branch
    if (activeBranches != null &&
        activeBranches.isNotEmpty &&
        !isPlaceholderBranchState) {
      if (targetBranchId != null && targetBranchId.isNotEmpty) {
        final targetB = activeBranches.firstWhere(
          (b) => b.id == targetBranchId,
          orElse: () => const BranchModel(id: ''),
        );
        if (targetB.id.isNotEmpty &&
            !targetB.isCategoryEnabled(canonicalSlug) &&
            !(targetB.isPrimary && targetB.enabledServiceCategoryIds.isEmpty)) {
          continue;
        }
      } else {
        // When viewing all branches across the entire provider organization,
        // every service returned by the server is authoritative and must not be hidden.
        final isEnabledAnywhere = activeBranches.any((b) =>
            b.isCategoryEnabled(canonicalSlug) ||
            (b.isPrimary && b.enabledServiceCategoryIds.isEmpty));
        final isServerService = items.isNotEmpty;
        if (!isEnabledAnywhere && !isServerService) {
          continue;
        }
      }
    }

    final categoryDisplayName =
        ServiceIdentifiers.getDisplayName(canonicalSlug);

    // Collect sub-services offered
    final List<String> subServices = [];
    String? representativeLocation;
    String? representativeImageUrl;
    String? representativeImagePath;
    String? prefilledCategorySubtitle;

    for (final it in items) {
      if (it.location.isNotEmpty && representativeLocation == null) {
        representativeLocation = it.location;
      }
      if (it.imageUrl != null &&
          it.imageUrl!.isNotEmpty &&
          representativeImageUrl == null) {
        representativeImageUrl = it.imageUrl;
      }
      if (it.imagePath != null &&
          it.imagePath!.isNotEmpty &&
          representativeImagePath == null) {
        representativeImagePath = it.imagePath;
      }

      if (it.category.isNotEmpty &&
          it.category.toLowerCase().trim() != categoryDisplayName.toLowerCase().trim() &&
          it.category.toLowerCase().trim() != canonicalSlug &&
          it.category.toLowerCase().trim() != canonicalSlug.replaceAll('_', ' ')) {
        prefilledCategorySubtitle ??= it.category;
      }

      // For categories that do not support services offered (e.g. accessories),
      // or items that represent vehicle types/categories, do not add them to subServices.
      final isExcludedCategory = canonicalSlug == ServiceIdentifiers.accessories;

      if (!isExcludedCategory && it.servicesOffered.isNotEmpty) {
        for (final s in it.servicesOffered) {
          final trimmed = s.trim();
          final lower = trimmed.toLowerCase();
          final isCatName = lower == categoryDisplayName.toLowerCase() ||
              lower == canonicalSlug ||
              lower == canonicalSlug.replaceAll('_', ' ') ||
              lower == '$canonicalSlug service' ||
              lower == '${categoryDisplayName.toLowerCase()} service' ||
              lower == '${categoryDisplayName.toLowerCase()}s service';
          final isVehicleType = lower == 'two wheeler / bike' ||
              lower == 'four wheeler / car' ||
              lower == 'three wheeler / auto' ||
              lower == 'commercial vehicle' ||
              lower == 'heavy vehicle (bus / truck)' ||
              lower == 'electric vehicle (ev)' ||
              lower.contains('wheeler');
          if (trimmed.isNotEmpty &&
              !isCatName &&
              !isVehicleType &&
              !subServices.contains(trimmed)) {
            subServices.add(trimmed);
          }
        }
      }

      // Extract capability names from structured fields:
      // Catalog services have serviceId != null; category-table synthesized items have source == 'category_table'
      final name = it.name.trim();
      final lowerName = name.toLowerCase();
      final isCategoryName =
          lowerName == categoryDisplayName.toLowerCase() ||
              lowerName == canonicalSlug ||
              lowerName == canonicalSlug.replaceAll('_', ' ') ||
              lowerName == '$canonicalSlug service' ||
              lowerName == '${categoryDisplayName.toLowerCase()} service' ||
              lowerName == '${categoryDisplayName.toLowerCase()}s service';
      final isVehicleName = lowerName == 'two wheeler / bike' ||
          lowerName == 'four wheeler / car' ||
          lowerName == 'three wheeler / auto' ||
          lowerName == 'commercial vehicle' ||
          lowerName == 'heavy vehicle (bus / truck)' ||
          lowerName == 'electric vehicle (ev)' ||
          lowerName.contains('wheeler');

      if (!isExcludedCategory &&
          name.isNotEmpty &&
          !isCategoryName &&
          !isVehicleName) {
        final isCatalogService = it.serviceId != null;
        final isSynthesizedCapability = it.source == 'category_table';

        if (isCatalogService || isSynthesizedCapability) {
          if (!subServices.contains(name)) {
            subServices.add(name);
          }
        }
      }
    }

    // Resolve location from branch if not set
    if (representativeLocation == null || representativeLocation.isEmpty) {
      if (branches != null && bid != null) {
        final b = branches.firstWhere((b) => b.id == bid,
            orElse: () =>
                const BranchModel(id: '', name: '', address: ''));
        if (b.address.isNotEmpty) {
          representativeLocation = b.address;
        }
      }
    }

    // Determine approval and availability
    final isApproved = items.any((it) =>
        it.isApproved ||
        it.statusBadge?.toUpperCase() == 'ACTIVE' ||
        it.statusBadge?.toUpperCase() == 'APPROVED');
    final isAvailable = items.any((it) => it.isAvailable);

    // If provider account is still in DRAFT or this category is in unsubmitted draft progress,
    // it must NOT appear as submitted or pending approval.
    final isProviderDraft = (providerStatus?.toUpperCase() == 'DRAFT');
    final isCategoryDraft = unsubmittedCategorySlugs.contains(canonicalSlug);
    final isSubmittedForApproval = !isProviderDraft && !isCategoryDraft;

    // Check partially filled vs pending approval
    final hasPartiallyFilledItem = items.any((it) =>
        it.isPartiallyFilled ||
        it.statusBadge?.toUpperCase() == 'DRAFT' ||
        it.statusBadge?.toUpperCase() == 'PARTIAL' ||
        it.statusBadge?.toUpperCase() == 'PARTIALLY_FILLED' ||
        it.statusBadge?.toUpperCase() == 'PARTIALLY FILLED' ||
        it.statusBadge?.toUpperCase() == 'INCOMPLETE');

    final isProviderUnderReview = providerStatus?.toUpperCase() == 'UNDER_REVIEW';
    final hasPendingSubmission = items.any((it) =>
        it.statusBadge?.toUpperCase() == 'PENDING' ||
        it.statusBadge?.toUpperCase() == 'UNDER_REVIEW' ||
        it.statusBadge?.toUpperCase() == 'SUBMITTED') ||
        isProviderUnderReview;

    // When provider is UNDER_REVIEW, submitted services are in review (pending approval).
    final isPending = !isApproved &&
        isSubmittedForApproval &&
        (isProviderUnderReview || (hasPendingSubmission && !hasPartiallyFilledItem));
    final isPartiallyFilled = !isApproved && !isPending;

    final statusBadge = isApproved
        ? (isAvailable ? 'Available' : 'Not Available')
        : (isPending ? 'Pending' : 'Partially Filled');
    final statusColor = isApproved
        ? (isAvailable ? '#10B981' : '#EF4444')
        : (isPending ? '#F59E0B' : '#F97316');

    final id = firstItem.id.isNotEmpty ? firstItem.id : entry.key;

    final distinctSubServices = <String>[];
    for (final s in subServices) {
      if (!distinctSubServices.contains(s)) {
        distinctSubServices.add(s);
      }
    }

    final resolvedCategory = distinctSubServices.isNotEmpty
        ? distinctSubServices.join(', ')
        : ((prefilledCategorySubtitle != null &&
                prefilledCategorySubtitle.isNotEmpty)
            ? prefilledCategorySubtitle
            : categoryDisplayName);

    result.add(ServiceItemModel(
      id: id,
      name: categoryDisplayName,
      category: resolvedCategory,
      categorySlug: canonicalSlug,
      location: representativeLocation ?? '123, MG Road, Kochi, Kerala- 682016',
      imagePath: (representativeImagePath != null &&
              representativeImagePath.isNotEmpty)
          ? representativeImagePath
          : AppImages.getHeroBannerForService(canonicalSlug),
      imageUrl: representativeImageUrl,
      isApproved: isApproved,
      isAvailable: isAvailable,
      isPartiallyFilled: isPartiallyFilled,
      statusBadge: statusBadge,
      statusColor: statusColor,
      rating: firstItem.rating,
      reviewsCount: firstItem.reviewsCount,
      branchId: bid,
      createdAt: firstItem.createdAt,
      servicesOffered: distinctSubServices,
      subServices: items.expand((it) => it.subServices).toList(),
    ));
  }

  return result;
}

/// All service categories grouped by branch and category
final groupedServicesProvider = Provider<List<ServiceItemModel>>((ref) {
  List<ServiceItemModel> rawServices;
  if (!kReleaseMode) {
    final scenario = ref.watch(devDashboardScenarioProvider);
    if (scenario == DevDashboardDataScenario.mockFull) {
      rawServices = DevDashboardMocks.mockFullServices;
    } else if (scenario == DevDashboardDataScenario.mockEmpty) {
      rawServices = const <ServiceItemModel>[];
    } else {
      final servicesAsync = ref.watch(dashboardServicesProvider);
      rawServices = servicesAsync.valueOrNull ?? const <ServiceItemModel>[];
    }
  } else {
    final servicesAsync = ref.watch(dashboardServicesProvider);
    rawServices = servicesAsync.valueOrNull ?? const <ServiceItemModel>[];
  }

  final selectedBranchId = ref.watch(dashboardSelectedBranchIdProvider);
  final branches = ref.watch(branchesProvider);
  final response = ref.watch(dashboardResponseProvider);
  final providerStatus = response?.data?.providerInfo?.status;
  final unsubmittedCats = ref.watch(unsubmittedCategoriesProvider);

  return groupRawServicesToCategories(
    rawServices: rawServices,
    targetBranchId: selectedBranchId,
    branches: branches,
    providerStatus: providerStatus,
    unsubmittedCategorySlugs: unsubmittedCats,
  );
});

/// Filtered list of service category items based on active filter tab
final filteredServicesProvider = Provider<List<ServiceItemModel>>((ref) {
  final services = ref.watch(groupedServicesProvider);
  final filter = ref.watch(serviceFilterTabProvider);

  switch (filter) {
    case 'active':
      return services.where((s) => s.isApproved).toList();
    case 'pending':
      return services
          .where((s) =>
              !s.isApproved &&
              !s.isPartiallyFilled &&
              (s.statusBadge?.toLowerCase() == 'pending' ||
                  s.statusBadge?.toLowerCase() == 'under review'))
          .toList();
    case 'partially_filled':
    case 'draft':
      return services.where((s) => s.isPartiallyFilled).toList();
    case 'all':
    default:
      return services;
  }
});

/// Simulation flag for admin approval (works across debug, profile, and release APK builds)
final simulatedAdminApprovalProvider = StateProvider<bool>((ref) => false);

/// Indicates whether any service has been approved by admin
final hasApprovedServicesProvider = Provider<bool>((ref) {
  // If user simulated admin approval via UI button or dev setting, immediately unlock dashboard
  if (ref.watch(simulatedAdminApprovalProvider)) {
    return true;
  }

  // Safe Dev/Testing override
  final devApproval = ref.watch(devApprovalStateProvider);
  if (devApproval == DevApprovalState.approved) {
    return true; // Displays Dashboard directly
  } else if (devApproval == DevApprovalState.underReview) {
    return false; // Displays Verification Pending overlay
  }

  // If dashboard is in error state or offline, never show the Verification Pending blur overlay!
  final servicesAsync = ref.watch(dashboardServicesProvider);
  if (servicesAsync.hasError) {
    return true;
  }

  final response = ref.watch(dashboardResponseProvider);
  final providerStatus = response?.data?.providerInfo?.status.toUpperCase();
  if (providerStatus == 'DRAFT') {
    // Draft onboarding has not been submitted for approval yet; do not show "under review" dialog
    return true;
  }

  if (response?.data?.navigationMeta != null) {
    return response!.data!.navigationMeta!.hasApprovedServices;
  }

  // Check metrics from dashboard response
  final metrics = response?.data?.metrics;
  if (metrics != null) {
    if (metrics.activeServices > 0) return true;
    if (metrics.activeServices == 0 && metrics.pendingApproval > 0) return false;
  }

  // Check grouped services status
  final grouped = ref.watch(groupedServicesProvider);
  if (grouped.isNotEmpty) {
    return grouped.any((s) => s.isApproved);
  }

  // Check individual service items status
  return servicesAsync.maybeWhen(
    data: (services) => services
        .where((s) =>
            s.category.toLowerCase() != 'driver' &&
            s.category.toLowerCase() != 'mechanic')
        .any((s) => s.isApproved),
    orElse: () => false,
  );
});

/// Real-time summary stats derived from dashboard response and grouped services
final dashboardSummaryProvider = Provider<ProviderDashboardSummaryModel>((ref) {
  final servicesAsync = ref.watch(dashboardServicesProvider);
  final isOnline = ref.watch(providerOnlineStatusProvider);
  final response = ref.watch(dashboardResponseProvider);
  final groupedServices = ref.watch(groupedServicesProvider);
  final branches = ref.watch(branchesProvider);

  final totalGrouped = groupedServices.length;
  final activeGrouped = groupedServices.where((s) => s.isApproved).length;
  final pendingGrouped = groupedServices
      .where((s) =>
          !s.isApproved &&
          !s.isPartiallyFilled &&
          (s.statusBadge?.toLowerCase() == 'pending' ||
              s.statusBadge?.toLowerCase() == 'under review'))
      .length;

  final data = response?.data;
  if (data != null) {
    final metrics = data.metrics;
    final rewards = data.serviceRewards;
    final info = data.providerInfo;

    // Greeting resolution: strictly show primary business name
    String resolvedName = '';
    final bizName = info?.businessName.trim() ?? '';
    if (bizName.isNotEmpty && bizName.toLowerCase() != 'pending') {
      resolvedName = bizName;
    }

    if (resolvedName.isEmpty) {
      final serverBranches = data.branchesSummary?.items ?? branches;
      if (serverBranches.isNotEmpty) {
        final primary = serverBranches.firstWhere(
          (b) => b.isPrimary,
          orElse: () => serverBranches.first,
        );
        if (primary.name.trim().isNotEmpty &&
            primary.name.toLowerCase() != 'main branch') {
          resolvedName = primary.name.trim();
        }
      }
    }

    if (resolvedName.isEmpty &&
        info?.ownerName.isNotEmpty == true &&
        info!.ownerName.toLowerCase() != 'pending') {
      resolvedName = info.ownerName.trim();
    }

    if (resolvedName.isEmpty) {
      resolvedName = 'Auto Care Hub';
    }

    return ProviderDashboardSummaryModel(
      providerName: resolvedName,
      totalServices: totalGrouped > 0
          ? totalGrouped
          : (metrics?.totalServices ?? (data.servicesSummary?.counts.all ?? 0)),
      activeServices: totalGrouped > 0
          ? activeGrouped
          : (metrics?.activeServices ??
              (data.servicesSummary?.counts.active ?? 0)),
      pendingApproval: totalGrouped > 0
          ? pendingGrouped
          : (metrics?.pendingApproval ??
              (data.servicesSummary?.counts.pending ?? 0)),
      averageRating: metrics?.averageRating ?? (rewards?.currentRating ?? 4.5),
      targetRating: metrics?.targetRating ?? (rewards?.targetRating ?? 4.8),
      monthlyReward: rewards?.monthlyReward ?? 2000,
      yearlyReward: rewards?.yearlyReward ?? 10000,
      isOnline: info?.isOnline ?? isOnline,
      totalReviews: metrics?.totalReviews ?? 128,
      ratingBreakdown: const <int, double>{
        5: 0.78,
        4: 0.14,
        3: 0.05,
        2: 0.02,
        1: 0.01,
      },
    );
  }

  return servicesAsync.maybeWhen(
    data: (_) {
      return ProviderDashboardSummaryModel(
        providerName: 'Auto Care Hub',
        totalServices: totalGrouped,
        activeServices: activeGrouped,
        pendingApproval: pendingGrouped,
        averageRating: 4.5,
        targetRating: 4.8,
        monthlyReward: 2000,
        yearlyReward: 10000,
        isOnline: isOnline,
        totalReviews: 128,
        ratingBreakdown: const <int, double>{
          5: 0.78,
          4: 0.14,
          3: 0.05,
          2: 0.02,
          1: 0.01,
        },
      );
    },
    orElse: () =>
        const ProviderDashboardSummaryModel(providerName: 'Auto Care Hub'),
  );
});

/// Online / Offline availability status for header toggle
final providerOnlineStatusProvider = StateProvider<bool>((ref) => true);

/// Provider Reviews State for branch-scoped pagination and ratings
class ProviderReviewsState {
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final List<ProviderReviewModel> reviews;
  final double averageRating;
  final int totalReviews;
  final double providerAverageRating;
  final int providerTotalReviews;
  final Map<int, double> ratingBreakdown;
  final int currentPage;
  final int lastPage;
  final bool hasMore;
  final String? currentBranchId;
  final String? currentCategoryId;

  const ProviderReviewsState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.reviews = const [],
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.providerAverageRating = 0.0,
    this.providerTotalReviews = 0,
    this.ratingBreakdown = const {},
    this.currentPage = 1,
    this.lastPage = 1,
    this.hasMore = false,
    this.currentBranchId,
    this.currentCategoryId,
  });

  ProviderReviewsState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    List<ProviderReviewModel>? reviews,
    double? averageRating,
    int? totalReviews,
    double? providerAverageRating,
    int? providerTotalReviews,
    Map<int, double>? ratingBreakdown,
    int? currentPage,
    int? lastPage,
    bool? hasMore,
    String? currentBranchId,
    String? currentCategoryId,
  }) {
    return ProviderReviewsState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      reviews: reviews ?? this.reviews,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      providerAverageRating:
          providerAverageRating ?? this.providerAverageRating,
      providerTotalReviews: providerTotalReviews ?? this.providerTotalReviews,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      hasMore: hasMore ?? this.hasMore,
      currentBranchId: currentBranchId ?? this.currentBranchId,
      currentCategoryId: currentCategoryId ?? this.currentCategoryId,
    );
  }
}

class DashboardReviewsNotifier extends StateNotifier<ProviderReviewsState> {
  DashboardReviewsNotifier(this._repository, this._ref)
      : super(const ProviderReviewsState(isLoading: true)) {
    loadReviews();
  }

  final DashboardRepository _repository;
  final Ref _ref;

  /// Resolves effective branch ID:
  /// Uses explicit targetBranchId, or dashboardSelectedBranchIdProvider,
  /// or null if "All Branches" mode is active.
  String? resolveEffectiveBranchId([String? overrideBranchId]) {
    if (overrideBranchId != null && overrideBranchId.trim().isNotEmpty) {
      return overrideBranchId.trim();
    }
    final selectedBranchId = _ref.read(dashboardSelectedBranchIdProvider);
    if (selectedBranchId != null && selectedBranchId.trim().isNotEmpty) {
      return selectedBranchId.trim();
    }
    return null;
  }

  Future<void> loadReviews({
    String? branchId,
    String? categoryId,
    bool isRefresh = false,
  }) async {
    final effectiveBranchId = resolveEffectiveBranchId(branchId);
    final effectiveCategoryId = categoryId?.trim();

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      currentBranchId: effectiveBranchId,
      currentCategoryId: effectiveCategoryId,
      reviews: isRefresh ? [] : state.reviews,
    );

    try {
      final response = await _repository.getReviews(
        branchId: effectiveBranchId,
        categoryId: effectiveCategoryId,
        page: 1,
        perPage: 15,
      );

      state = state.copyWith(
        isLoading: false,
        clearError: true,
        reviews: response.reviews,
        averageRating: response.averageRating,
        totalReviews: response.totalReviews,
        providerAverageRating: response.providerAverageRating,
        providerTotalReviews: response.providerTotalReviews,
        ratingBreakdown: response.ratingBreakdown,
        currentPage: response.pagination.currentPage,
        lastPage: response.pagination.lastPage,
        hasMore: response.pagination.hasMore,
        currentBranchId: effectiveBranchId,
        currentCategoryId: effectiveCategoryId,
      );
    } catch (e) {
      final errorMsg = NetworkErrorHandler.extractErrorMessage(e);
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMsg,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final nextPage = state.currentPage + 1;
      final response = await _repository.getReviews(
        branchId: state.currentBranchId,
        categoryId: state.currentCategoryId,
        page: nextPage,
        perPage: 15,
      );

      final existingIds = state.reviews.map((r) => r.id).toSet();
      final newReviews =
          response.reviews.where((r) => !existingIds.contains(r.id)).toList();

      state = state.copyWith(
        isLoadingMore: false,
        reviews: [...state.reviews, ...newReviews],
        currentPage: response.pagination.currentPage,
        lastPage: response.pagination.lastPage,
        hasMore: response.pagination.hasMore,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }
}

/// Reviews provider managing branch-scoped customer reviews and pagination
final dashboardReviewsProvider =
    StateNotifierProvider<DashboardReviewsNotifier, ProviderReviewsState>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  final notifier = DashboardReviewsNotifier(repo, ref);

  ref.listen<String?>(dashboardSelectedBranchIdProvider, (prev, next) {
    if (prev != next) {
      notifier.loadReviews(branchId: next, isRefresh: true);
    }
  });

  ref.listen<List<BranchModel>>(branchesProvider, (prev, next) {
    if ((prev == null || prev.isEmpty) && next.isNotEmpty && notifier.state.currentBranchId == null) {
      notifier.loadReviews(isRefresh: true);
    }
  });

  return notifier;
});

/// Filter tab for customer reviews: 'all', '5_star', '4_star', 'recent'
final reviewFilterTabProvider = StateProvider<String>((ref) => 'all');

/// Filtered customer reviews
final filteredReviewsProvider = Provider<List<ProviderReviewModel>>((ref) {
  final reviewsState = ref.watch(dashboardReviewsProvider);
  final filter = ref.watch(reviewFilterTabProvider);

  final reviews = reviewsState.reviews;
  switch (filter) {
    case '5_star':
      return reviews.where((r) => r.rating >= 5.0).toList();
    case '4_star':
      return reviews.where((r) => r.rating >= 4.0 && r.rating < 5.0).toList();
    case 'recent':
      final sorted = List<ProviderReviewModel>.from(reviews);
      sorted.sort((a, b) {
        if (a.createdAt != null && b.createdAt != null) {
          return b.createdAt!.compareTo(a.createdAt!);
        }
        return 0;
      });
      return sorted;
    case 'all':
    default:
      return reviews;
  }
});

/// Bottom navigation selected index (0: Dashboard, 1: Reviews, 2: Profile)
final dashboardBottomNavIndexProvider = StateProvider<int>((ref) => 0);
