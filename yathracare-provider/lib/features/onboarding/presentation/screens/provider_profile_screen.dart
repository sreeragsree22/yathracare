import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_staff_model.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/photos_gallery_tab.dart';

class ProviderProfileScreen extends ConsumerStatefulWidget {
  const ProviderProfileScreen({
    super.key,
    this.initialServiceCategory,
    this.initialBranchId,
    this.serviceId,
    this.showSubmitForApproval = false,
    this.isAddNewService = false,
  });

  final String? initialServiceCategory;
  final String? initialBranchId;
  final String? serviceId;
  final bool showSubmitForApproval;
  final bool isAddNewService;

  static OnboardingBusinessDetailModel? resolveBranchBusinessDetail({
    required Map<String, OnboardingBusinessDetailModel> businessDetails,
    required String branchId,
    required String categoryId,
    bool isPrimary = false,
  }) {
    return OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
      businessDetails: businessDetails,
      branchId: branchId,
      categoryId: categoryId,
      isPrimary: isPrimary,
    );
  }

  @override
  ConsumerState<ProviderProfileScreen> createState() =>
      _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends ConsumerState<ProviderProfileScreen> {
  late String _selectedCatId;
  final ScrollController _scrollController = ScrollController();
  bool _isSubmittingForApproval = false;
  bool _isLoadingCompleteSummary = false;
  Map<String, dynamic>? _onboardingSummary;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _selectedCatId = widget.initialServiceCategory != null &&
            widget.initialServiceCategory!.trim().isNotEmpty
        ? ServiceIdentifiers.normalize(widget.initialServiceCategory!)
        : 'workshop';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialServiceCategory != null &&
          widget.initialServiceCategory!.trim().isNotEmpty) {
        ref.read(activeServiceTabProvider.notifier).state = _selectedCatId;
      }
      if (widget.initialBranchId != null &&
          widget.initialBranchId!.trim().isNotEmpty) {
        ref.read(activeBranchTabProvider.notifier).state = widget.initialBranchId!;
      }
      if (widget.showSubmitForApproval) {
        _fetchOnboardingSummary();
      }
    });
  }

  Set<String> _getExistingSubmittedTypes({
    OnboardingCompleteData? serverData,
    List<ServiceItemModel>? dashServices,
  }) {
    final submittedSet = <String>{};
    final services =
        dashServices ?? ref.read(dashboardServicesProvider).value ?? const <ServiceItemModel>[];
    for (final item in services) {
      final slug = item.categorySlug.isNotEmpty
          ? ServiceIdentifiers.normalize(item.categorySlug)
          : ServiceIdentifiers.normalize(item.category);
      if (slug.isEmpty || slug == 'mechanic' || slug == 'driver') continue;
      if (item.isPartiallyFilled) continue;
      final badge = (item.statusBadge ?? '').toUpperCase();
      if (badge == 'DRAFT' ||
          badge == 'PARTIAL' ||
          badge == 'PARTIALLY_FILLED' ||
          badge == 'PARTIALLY FILLED' ||
          badge == 'INCOMPLETE') {
        continue;
      }
      submittedSet.add(slug);
    }
    final completeData = serverData ?? ref.read(onboardingCompleteDetailsProvider).value?.data;
    if (completeData != null) {
      for (final item in completeData.registeredBusinessTypes) {
        if (!item.isRegistered) continue;
        final norm = ServiceIdentifiers.normalize(item.categoryId);
        if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
          submittedSet.add(norm);
        }
      }
      if (submittedSet.isEmpty && completeData.submittedBusinessTypes.isNotEmpty) {
        for (final t in completeData.submittedBusinessTypes) {
          final norm = ServiceIdentifiers.normalize(t);
          if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
            submittedSet.add(norm);
          }
        }
      }
      for (final s in completeData.services) {
        String? cat;
        bool isPartial = false;
        String? badge;
        if (s is Map<String, dynamic>) {
          cat = s['category_slug']?.toString() ??
              s['category']?.toString() ??
              s['service_type']?.toString();
          isPartial = s['is_partially_filled'] == true || s['is_partially_filled'] == 1;
          badge = s['status']?.toString();
        } else if (s is ServiceItemModel) {
          cat = s.categorySlug.isNotEmpty ? s.categorySlug : s.category;
          isPartial = s.isPartiallyFilled;
          badge = s.statusBadge;
        }
        if (isPartial) continue;
        final upperBadge = (badge ?? '').toUpperCase();
        if (upperBadge == 'DRAFT' || upperBadge == 'PARTIAL' || upperBadge == 'INCOMPLETE') {
          continue;
        }
        if (cat != null && cat.isNotEmpty) {
          final norm = ServiceIdentifiers.normalize(cat);
          if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
            submittedSet.add(norm);
          }
        }
      }
    }
    final unsubmitted = ref.read(unsubmittedCategoriesProvider);
    submittedSet.removeAll(unsubmitted);
    return submittedSet;
  }

  Future<void> _fetchOnboardingSummary() async {
    if (_isLoadingCompleteSummary) return;
    setState(() => _isLoadingCompleteSummary = true);
    try {
      final repo = ref.read(onboardingRepositoryProvider);
      final summary = await repo.getOnboardingCompleteData();
      if (mounted) {
        setState(() {
          _onboardingSummary = summary;
          _isLoadingCompleteSummary = false;
        });
      }
    } catch (e) {
      debugPrint(
          '⚠️ [ProviderProfile] Error fetching onboarding complete summary: $e');
      if (mounted) {
        setState(() => _isLoadingCompleteSummary = false);
      }
    }
  }

  String _getCategoryTitle(String id) {
    return ServiceIdentifiers.getDisplayName(id);
  }

  String _formatPhoneNumber(String? phone) {
    if (phone == null || phone.trim().isEmpty) return 'Not provided';
    var trimmed = phone.trim();
    while (trimmed.startsWith('+91')) {
      trimmed = trimmed.substring(3).trim();
    }
    while (trimmed.startsWith('91') && trimmed.length > 10) {
      trimmed = trimmed.substring(2).trim();
    }
    if (trimmed.startsWith('+')) return trimmed;
    return '+91 $trimmed';
  }

  List<BranchModel> _getEligibleBranchesForCategory(
    List<BranchModel> branches,
    String catId, {
    List<RegisteredBusinessTypeModel>? registeredBusinessTypes,
    Map<String, OnboardingBusinessDetailModel>? serverBusinessDetails,
    OnboardingStaffAvailabilityModel? serverStaff,
    Map<String, dynamic>? serverPhotos,
    List<dynamic>? serverServices,
  }) {
    final norm = ServiceIdentifiers.normalize(catId);
    final localDetailsMap = ref.read(perServiceBusinessDetailsProvider);
    final localBranchServices = ref.read(branchServicesProvider);
    final completedBranchServices = ref.read(completedBranchServicesProvider);

    bool isBranchOfferingCategory(BranchModel b) {
      // 0. Authoritative backend registration contract check
      if (registeredBusinessTypes != null) {
        final reg = registeredBusinessTypes
            .where((r) =>
                r.isRegistered &&
                ServiceIdentifiers.normalize(r.categoryId) == norm)
            .firstOrNull;
        if (reg != null) {
          if (reg.branchIds.isNotEmpty) {
            return reg.branchIds.contains(b.id) ||
                (b.isPrimary &&
                    (reg.branchIds.contains('primary') ||
                        reg.branchIds.contains(b.id)));
          }
          // If reg.branchIds is empty, it means category is registered provider-wide
        }
      }

      // 1. Direct enablement check on the branch model
      if (b.isCategoryEnabled(norm) || b.isCategoryEnabled(catId)) return true;

      final keys = [
        '${b.id}:$norm',
        '${b.id}:$catId',
      ];

      // 2. Check server business details
      if (serverBusinessDetails != null) {
        if (keys.any(serverBusinessDetails.containsKey)) return true;
        final resolved = OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
          businessDetails: serverBusinessDetails,
          branchId: b.id,
          categoryId: catId,
          isPrimary: b.isPrimary,
        );
        if (resolved != null && resolved.isConfigured) return true;

        for (final d in serverBusinessDetails.values) {
          final dNorm = ServiceIdentifiers.normalize(d.categoryId);
          if (dNorm == norm || d.categoryId == catId) {
            if (d.branchId != null && d.branchId!.isNotEmpty) {
              if (d.branchId == b.id ||
                  b.id.contains(d.branchId!) ||
                  d.branchId!.contains(b.id)) {
                return true;
              }
            } else if (b.isPrimary) {
              return true;
            }
          }
        }
      }

      // 3. Check local business details map
      if (keys.any(localDetailsMap.containsKey)) return true;

      // 4. Check completed branch services
      if (completedBranchServices.contains('${b.id}:$catId') ||
          completedBranchServices.contains('${b.id}:$norm')) {
        return true;
      }

      // 5. Check staff availability
      if (serverStaff != null) {
        if (serverStaff.branchStaffAllocation.containsKey(b.id) &&
            (serverStaff.branchStaffAllocation[b.id] ?? 0) > 0) {
          return true;
        }
        for (final allocKey in serverStaff.branchStaffAllocation.keys) {
          if (allocKey == b.id || (b.id.contains(allocKey) && allocKey.length > 3)) {
            if ((serverStaff.branchStaffAllocation[allocKey] ?? 0) > 0) return true;
          }
        }
        if (serverStaff.assignedStaff.any((s) =>
            s['branch_id']?.toString() == b.id ||
            (b.isPrimary && s['branch_id'] == null))) {
          return true;
        }
      }

      // 6. Check server photos
      if (serverPhotos != null) {
        final mainSec = serverPhotos['main_photos'] ?? serverPhotos['all_main_photos'];
        final workSec = serverPhotos['work_photos'] ?? serverPhotos['all_work_photos'];
        for (final k in [
          '${b.id}:$norm',
          '${b.id}:$catId',
          '${b.id}_$norm',
          '${b.id}_$catId',
        ]) {
          if (mainSec is Map && mainSec.containsKey(k)) return true;
          if (workSec is Map && workSec.containsKey(k)) return true;
        }
      }

      // 7. Check server services catalog
      if (serverServices != null && serverServices.isNotEmpty) {
        final hasService = serverServices.any((s) {
          if (s == null) return false;
          final sBranchId = (s is Map ? (s['branch_id'] ?? s['location_id']) : null)?.toString();
          final sCatId = (s is Map ? (s['category_id'] ?? s['service_category'] ?? s['category']) : null)?.toString() ?? '';
          final matchesBranch = sBranchId == b.id || (sBranchId == null && b.isPrimary);
          final matchesCat = sCatId == catId || ServiceIdentifiers.normalize(sCatId) == norm;
          return matchesBranch && matchesCat;
        });
        if (hasService) return true;
      }

      // 8. Check local branch services
      final branchServices = localBranchServices[b.id];
      if (branchServices != null &&
          branchServices.any((s) =>
              s.isSelected &&
              (s.categoryId == catId ||
                  ServiceIdentifiers.normalize(s.categoryId) == norm))) {
        return true;
      }

      return false;
    }

    final matched = branches.where(isBranchOfferingCategory).toList();
    if (matched.isNotEmpty) {
      return matched;
    }

    // Fallback: If no branches matched anywhere, allow primary branch if it has unconfigured services
    return branches.where((b) => b.isPrimary).toList();
  }

  Future<void> _handleEditBranch({
    required BranchModel branch,
    required String categoryId,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.store_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Edit Branch',
                  style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                      .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          content: Text(
            'Do you want to edit details for "${branch.displayName.isNotEmpty ? branch.displayName : (branch.name.isNotEmpty ? branch.name : 'Branch')}"?',
            style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                .copyWith(fontSize: 13),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      if (categoryId.isNotEmpty) {
        ref.read(activeServiceTabProvider.notifier).state = categoryId;
      }
      ref.read(activeBranchTabProvider.notifier).state = branch.id;

      try {
        final branchDetails = await ref
            .read(branchRepositoryProvider)
            .getBranchDetails(branch.id);
        if (branchDetails != null && mounted) {
          ref.read(branchesProvider.notifier).updateBranch(
            branch.copyWith(
              name: branchDetails.name.isNotEmpty ? branchDetails.name : branch.name,
              address: branchDetails.address.isNotEmpty ? branchDetails.address : branch.address,
              contactNumber: branchDetails.contactNumber.isNotEmpty ? branchDetails.contactNumber : branch.contactNumber,
              whatsappNumber: branchDetails.whatsappNumber.isNotEmpty ? branchDetails.whatsappNumber : branch.whatsappNumber,
              workingDays: branchDetails.workingDays.isNotEmpty ? branchDetails.workingDays : branch.workingDays,
              workingHours: branchDetails.workingHours.isNotEmpty ? branchDetails.workingHours : branch.workingHours,
            ),
          );
        }
      } catch (e) {
        debugPrint('Could not fetch branch details: $e');
      }

      if (!mounted) return;
      if (!mounted) return;
      await Navigator.of(context).pushNamed(
        AppRouter.businessDetails,
        arguments: {
          'fromProfile': true,
          'initialServiceCategory': categoryId,
          'initialBranchId': branch.id,
        },
      );

      if (mounted) {
        ref.invalidate(onboardingCompleteDetailsProvider);
        if (widget.showSubmitForApproval) {
          _fetchOnboardingSummary();
        }
      }
    }
  }

  Future<void> _handleEditSection({
    required String sectionTitle,
    required String routeName,
    String? categoryId,
    String? branchId,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Edit $sectionTitle',
                  style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                      .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          content: Text(
            'Do you want to edit your $sectionTitle details?',
            style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                .copyWith(fontSize: 13),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      final activeBranchId = (branchId != null && branchId.isNotEmpty)
          ? branchId
          : ref.read(activeBranchTabProvider);
      if (activeBranchId.isNotEmpty) {
        ref.read(activeBranchTabProvider.notifier).state = activeBranchId;
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        ref.read(activeServiceTabProvider.notifier).state = categoryId;
      }
      final serverData = ref.read(onboardingCompleteDetailsProvider).value?.data;
      if (serverData != null) {
        if (serverData.businessTypes.isNotEmpty) {
          ref.read(selectedBusinessTypesProvider.notifier).state =
              Set<String>.from(serverData.businessTypes);
        }
        if (serverData.branches.isNotEmpty) {
          ref.read(branchesProvider.notifier).syncServerBranches(serverData.branches);
        }
        if (serverData.provider != null) {
          final p = serverData.provider!;
          ref.read(sharedBusinessDetailsProvider.notifier).updateFromCommonFields(
            businessName: p.businessName.isNotEmpty ? p.businessName : null,
            ownerName: p.ownerName.isNotEmpty ? p.ownerName : null,
            email: p.email.isNotEmpty ? p.email : null,
            workingDays: p.workingDays.isNotEmpty ? p.workingDays : null,
            workingHours: p.workingHours.isNotEmpty ? p.workingHours : null,
            contactNumber: p.contactNumber.isNotEmpty ? p.contactNumber : null,
            whatsappNumber: p.whatsappNumber.isNotEmpty ? p.whatsappNumber : null,
          );
        }
        if (serverData.businessDetails.isNotEmpty) {
          serverData.businessDetails.forEach((key, bDetail) {
            final model = bDetail.toServiceBusinessDetailsModel(
              categoryTitle: _getCategoryTitle(bDetail.categoryId),
            );
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(key, model);
          });
        }
      }

      // Pre-load category business details from repository if available
      if (categoryId != null && categoryId.isNotEmpty && activeBranchId.isNotEmpty) {
        try {
          final fetched = await ref.read(onboardingRepositoryProvider).fetchCategoryBusinessDetails(
            categoryId: categoryId,
            branchId: activeBranchId,
          );
          if (fetched != null) {
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
              categoryId,
              fetched,
              branchId: activeBranchId,
              isManuallyEdited: true,
            );
          }
        } catch (_) {}
      }

      if (!mounted) return;
      await Navigator.of(context).pushNamed(
        routeName,
        arguments: {
          'fromProfile': true,
          'initialServiceCategory': categoryId,
          'initialBranchId': activeBranchId,
        },
      );
      // Refresh profile data upon return from editing
      if (mounted) {
        ref.invalidate(onboardingCompleteDetailsProvider);
        if (categoryId != null && categoryId.isNotEmpty && activeBranchId.isNotEmpty) {
          ref.invalidate(categoryBusinessDetailsProvider(CategoryBusinessDetailsArgs(
            categoryId: categoryId,
            branchId: activeBranchId,
          )));
        }
        if (widget.showSubmitForApproval) {
          _fetchOnboardingSummary();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(onboardingUpdateProvider, (prev, next) {
      if (next.asData?.value?.success == true && widget.showSubmitForApproval) {
        _fetchOnboardingSummary();
      }
    });

    final completeDetailsAsync = ref.watch(onboardingCompleteDetailsProvider);

    // 1. Loading State
    if (completeDetailsAsync.isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7FAFF),
        body: SafeArea(
          top: true,
          bottom: true,
          child: Column(
            children: [
              const AppHeader(),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: AppColors.primary),
                      const SizedBox(height: 16),
                      Text(
                        'Loading onboarding details...',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textSecondary)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 2. Error State with Retry
    if (completeDetailsAsync.hasError) {
      final isOffline =
          NetworkErrorHandler.isNoInternetError(completeDetailsAsync.error);
      final errorMsg =
          NetworkErrorHandler.extractErrorMessage(completeDetailsAsync.error);
      return Scaffold(
        backgroundColor: const Color(0xFFF7FAFF),
        body: SafeArea(
          top: true,
          bottom: true,
          child: Column(
            children: [
              const AppHeader(),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isOffline
                              ? Icons.wifi_off_rounded
                              : Icons.error_outline_rounded,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isOffline
                              ? 'Connection Error'
                              : 'Failed to load onboarding details',
                          style: AppTextStyles.headingMedium(
                              color: AppColors.textPrimary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          errorMsg,
                          style: AppTextStyles.caption(
                              color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () =>
                              ref.refresh(onboardingCompleteDetailsProvider),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final serverData = completeDetailsAsync.value?.data;

    // Collect active services/categories:
    // If during onboarding review (showSubmitForApproval): use currently selected categories
    // Otherwise in provider profile: derive from submitted services (not business_types)
    final selectedTypes = ref.watch(selectedBusinessTypesProvider);
    final dashboardServicesAsync = ref.watch(dashboardServicesProvider);

    final List<String> activeCategories = [];
    if (widget.showSubmitForApproval) {
      final args = ModalRoute.of(context)?.settings.arguments;
      List<String>? passedCats;
      if (args is Map && args['selectedServiceCategories'] is List) {
        passedCats = (args['selectedServiceCategories'] as List)
            .map((e) => ServiceIdentifiers.normalize(e.toString()))
            .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
            .toList();
      }

      if (passedCats != null && passedCats.isNotEmpty) {
        activeCategories.addAll(passedCats);
      } else {
        final selectedList = selectedTypes
            .where((b) => b != 'mechanic' && b != 'driver')
            .map((b) => ServiceIdentifiers.normalize(b))
            .where((b) => b.isNotEmpty)
            .toList();
        if (selectedList.isNotEmpty) {
          activeCategories.addAll(selectedList);
        } else if (widget.initialServiceCategory != null &&
            widget.initialServiceCategory!.isNotEmpty) {
          activeCategories.add(ServiceIdentifiers.normalize(widget.initialServiceCategory!));
        }
      }

      // Exclude services that are pre-filled and awaiting admin approval or already active
      final existingSubmitted = _getExistingSubmittedTypes(
        serverData: serverData,
        dashServices: dashboardServicesAsync.value,
      );
      if (widget.isAddNewService || existingSubmitted.isNotEmpty) {
        final unsubmitted = ref.watch(unsubmittedCategoriesProvider);
        activeCategories.removeWhere((cat) {
          if (unsubmitted.contains(cat)) return false;
          if (passedCats != null && passedCats.contains(cat)) return false;
          return existingSubmitted.contains(cat);
        });
      }
    } else {
      dashboardServicesAsync.whenData((services) {
        for (final s in services) {
          final cat = s.categorySlug.isNotEmpty
              ? ServiceIdentifiers.normalize(s.categorySlug)
              : ServiceIdentifiers.normalize(s.category);
          if (cat.isNotEmpty &&
              cat != 'mechanic' &&
              cat != 'driver' &&
              !activeCategories.contains(cat)) {
            activeCategories.add(cat);
          }
        }
      });
      if (activeCategories.isEmpty &&
          serverData != null &&
          serverData.services.isNotEmpty) {
        for (final s in serverData.services) {
          if (s is Map<String, dynamic>) {
            final rawCat = s['category_id']?.toString() ??
                s['category_slug']?.toString() ??
                s['category']?.toString() ??
                '';
            final cat = ServiceIdentifiers.normalize(rawCat);
            if (cat.isNotEmpty &&
                cat != 'mechanic' &&
                cat != 'driver' &&
                !activeCategories.contains(cat)) {
              activeCategories.add(cat);
            }
          }
        }
      }
    }

    final initialCat = widget.initialServiceCategory != null &&
            widget.initialServiceCategory!.trim().isNotEmpty
        ? ServiceIdentifiers.normalize(widget.initialServiceCategory!)
        : null;
    if (initialCat != null && !activeCategories.contains(initialCat)) {
      activeCategories.insert(0, initialCat);
    }

    if (activeCategories.isEmpty && selectedTypes.isNotEmpty) {
      activeCategories.addAll(
        selectedTypes
            .where((b) => b != 'mechanic' && b != 'driver')
            .map((b) => ServiceIdentifiers.normalize(b)),
      );
    }
    if (activeCategories.isEmpty && !widget.showSubmitForApproval &&
        serverData != null &&
        serverData.businessTypes.isNotEmpty) {
      activeCategories.addAll(
        serverData.businessTypes
            .where((b) => b != 'mechanic' && b != 'driver')
            .map((b) => ServiceIdentifiers.normalize(b)),
      );
    }
    if (activeCategories.isEmpty) {
      activeCategories.add(ServiceIdentifiers.workshop);
    }

    if (!activeCategories.contains(_selectedCatId)) {
      final matching = activeCategories.where((c) =>
          c == _selectedCatId ||
          ServiceIdentifiers.normalize(c) == ServiceIdentifiers.normalize(_selectedCatId));
      if (matching.isNotEmpty) {
        _selectedCatId = matching.first;
      } else if (activeCategories.isNotEmpty) {
        _selectedCatId = activeCategories.first;
      }
    }

    final catId = _selectedCatId;
    final catTitle = _getCategoryTitle(catId);
    final normCat = ServiceIdentifiers.normalize(catId);

    // Branches: when reviewing during onboarding (showSubmitForApproval), local user-added branches take precedence if multiple branches exist; otherwise use server branches with local fallback.
    final localBranches = ref.watch(branchesProvider);
    final rawBranches = (widget.showSubmitForApproval &&
            localBranches.length > (serverData?.branches.length ?? 0))
        ? localBranches
        : (serverData != null && serverData.branches.isNotEmpty)
            ? serverData.branches
            : localBranches;
    final seenBranchIds = <String>{};
    final branches = rawBranches.where((b) => seenBranchIds.add(b.id)).toList();

    final eligibleBranches = _getEligibleBranchesForCategory(
      branches,
      catId,
      registeredBusinessTypes: serverData?.registeredBusinessTypes,
      serverBusinessDetails: serverData?.businessDetails,
      serverStaff: serverData?.staffAvailability[catId],
      serverPhotos: serverData?.rawPhotos,
      serverServices: serverData?.services,
    );

    final primaryBranch = branches.firstWhere(
      (b) => b.isPrimary,
      orElse: () => branches.isNotEmpty
          ? branches.first
          : const BranchModel(
              id: 'branch_1',
              name: 'Main Branch',
              address: '',
            ),
    );

    final activeBranchId = ref.watch(activeBranchTabProvider);
    final targetBranch = eligibleBranches.isNotEmpty
        ? eligibleBranches.firstWhere(
            (b) => b.id == activeBranchId,
            orElse: () => eligibleBranches.firstWhere(
              (b) => b.isPrimary,
              orElse: () => eligibleBranches.first,
            ),
          )
        : branches.firstWhere(
            (b) => b.id == activeBranchId,
            orElse: () => primaryBranch,
          );

    // Current service data: resolve strictly for target branch
    final perServiceDetailsMap = ref.watch(perServiceBusinessDetailsProvider);

    ServiceBusinessDetailsModel? resolveBusinessDetails(String branchId) {
      final keys = [
        '$branchId:$catId',
        '$branchId:$normCat',
      ];
      if (targetBranch.isPrimary || branches.length <= 1) {
        keys.add(catId);
        keys.add(normCat);
      }
      for (final k in keys) {
        if (perServiceDetailsMap.containsKey(k)) {
          return perServiceDetailsMap[k];
        }
        if (serverData?.businessDetails.containsKey(k) == true) {
          final detail = serverData!.businessDetails[k]!;
          if (detail.branchId == null ||
              detail.branchId!.isEmpty ||
              detail.branchId == branchId ||
              (targetBranch.isPrimary && detail.branchId == 'branch_1')) {
            return detail.toServiceBusinessDetailsModel(
              categoryTitle: catTitle,
            );
          }
        }
      }
      return null;
    }

    final localDetails = resolveBusinessDetails(targetBranch.id);

    final categoryDetailsAsync = ref.watch(
      categoryBusinessDetailsProvider(
        CategoryBusinessDetailsArgs(
          categoryId: catId,
          branchId: targetBranch.id,
        ),
      ),
    );

    final serverBusinessDetail = OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
      businessDetails: serverData?.businessDetails ?? const {},
      branchId: targetBranch.id,
      categoryId: catId,
      isPrimary: targetBranch.isPrimary,
    );

    final details = categoryDetailsAsync.valueOrNull ??
        localDetails ??
        serverBusinessDetail?.toServiceBusinessDetailsModel(
          categoryTitle: catTitle,
        );

    debugPrint(
        '📱 [ProviderProfileDiagnostic] Stage 7 - UI received details for category=$catId (branch: ${targetBranch.id}): businessName=${details?.businessName}, totalSlots=${details?.totalSlots}, availableSlots=${details?.availableSlots}, vehicles=${details?.supportedVehicleTypes}, brands=${details?.brands}, amenities=${details?.amenities}');

    final perServiceStaffMap = ref.watch(perServiceStaffProvider);
    final localStaff = perServiceStaffMap[catId];
    final serverStaff = serverData?.staffAvailability[catId];
    final staff = serverStaff?.toServiceStaffModel() ?? localStaff;

    final perServiceDocsMap = ref.watch(perServiceDocumentsProvider);
    final localDocs = perServiceDocsMap[catId] ?? [];
    final serverDocs = serverData?.documents ?? [];

    final selectedServicesList = ref.watch(selectedServicesProvider);
    final services = selectedServicesList
        .where((s) =>
            s.isSelected && (s.categoryId == catId || s.categoryId == 'custom'))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header with Logo and Need Help
              const AppHeader(),
              const SizedBox(height: 12),

              // Title & Multi-Service Selector Bar with Back Arrow to Dashboard
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            } else {
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                AppRouter.dashboard,
                                (route) => false,
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Service Profile',
                            style: AppTextStyles.headingMedium(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (activeCategories.length > 1) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${activeCategories.length} Services Listed',
                      style: AppTextStyles.caption(color: AppColors.primary)
                          .copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              if (widget.showSubmitForApproval &&
                  (_onboardingSummary != null ||
                      completeDetailsAsync.value?.message != null)) ...[
                Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: AppColors.primary, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _onboardingSummary?['message']?.toString() ??
                              completeDetailsAsync.value?.message ??
                              'Onboarding summary verified. Please review all details below before submitting for approval.',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),

              // Multi-Service Tabs (Handles multiple services)
              if (activeCategories.length > 1) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final id in activeCategories) ...[
                        GestureDetector(
                          onTap: () {
                            setState(() => _selectedCatId = id);
                            ref.read(activeServiceTabProvider.notifier).state =
                                id;
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8.0),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14.0, vertical: 7.0),
                            decoration: BoxDecoration(
                              color: _selectedCatId == id
                                  ? AppColors.primary
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _selectedCatId == id
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              boxShadow: [
                                if (_selectedCatId == id)
                                  const BoxShadow(
                                    color: Color(0x330045D5),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                              ],
                            ),
                            child: Text(
                              _getCategoryTitle(id),
                              style: AppTextStyles.caption(
                                color: _selectedCatId == id
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ).copyWith(
                                fontWeight: _selectedCatId == id
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // CARD 1: Business Details (Matching Figma Frame 123)
              _buildBusinessDetailsCard(
                context,
                ref,
                catId,
                catTitle,
                details,
                branches,
                providerInfo: serverData?.provider,
                serverBusinessDetail: serverBusinessDetail,
                targetBranch: targetBranch,
                isLoadingDetails: categoryDetailsAsync.isLoading && details == null,
                eligibleBranchesCount: eligibleBranches.length,
              ),
              const SizedBox(height: 16),

              // CARD 1B: Configured Branches (Multi-Branch Details)
              _buildConfiguredBranchesCard(
                context,
                ref,
                branches,
                catId,
                catTitle,
                registeredBusinessTypes: serverData?.registeredBusinessTypes,
                serverBusinessDetails: serverData?.businessDetails,
                serverStaff: serverData?.staffAvailability[catId],
                serverPhotos: serverData?.rawPhotos,
                serverServices: serverData?.services,
              ),
              const SizedBox(height: 16),

              // CARD 2: Services & Photos (Matching Figma Frame 124)
              _buildServicesAndPhotosCard(
                context,
                ref,
                catId,
                services,
                registeredBusinessTypes: serverData?.registeredBusinessTypes,
                serverBusinessDetail: serverBusinessDetail,
                serverBusinessDetails: serverData?.businessDetails,
                providerInfo: serverData?.provider,
                serverServices: serverData?.services,
                serverPhotos: serverData?.rawPhotos,
                serverStaff: serverData?.staffAvailability[catId],
                branches: branches,
                catTitle: catTitle,
              ),
              const SizedBox(height: 16),

              // CARD 3: Technical staff Count (Matching Figma Frame 327)
              _buildTechnicalStaffCard(
                context,
                ref,
                catId,
                staff,
                registeredBusinessTypes: serverData?.registeredBusinessTypes,
                serverStaff: serverStaff,
                serverBusinessDetails: serverData?.businessDetails,
                serverPhotos: serverData?.rawPhotos,
                serverServices: serverData?.services,
                branches: branches,
                providerInfo: serverData?.provider,
              ),

              // CARD 4: Document Verification (Matching Figma Frame 328)
              _buildDocumentVerificationCard(
                context,
                ref,
                catId,
                localDocs,
                registeredBusinessTypes: serverData?.registeredBusinessTypes,
                serverDocs: serverDocs,
                branches: branches,
              ),

              // Bottom Section: Submit for Approval Button (Only shown during onboarding review, NOT when clicking Profile)
              if (widget.showSubmitForApproval) ...[
                const SizedBox(height: 20),
                _buildSubmitForApprovalButton(context, activeCategories: activeCategories),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Bottom Submit for Approval Button
  Widget _buildSubmitForApprovalButton(
    BuildContext context, {
    required List<String> activeCategories,
  }) {
    final currentCatIndex = activeCategories.indexOf(_selectedCatId);
    final hasNextService = activeCategories.length > 1 &&
        currentCatIndex >= 0 &&
        currentCatIndex < activeCategories.length - 1;
    final nextCatTitle =
        hasNextService ? _getCategoryTitle(activeCategories[currentCatIndex + 1]) : '';

    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            Color(0xFF0038A8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330045D5),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSubmittingForApproval
            ? null
            : () => _handleSubmitForApproval(context, activeCategories: activeCategories),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isSubmittingForApproval
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    hasNextService ? Icons.arrow_forward_rounded : Icons.send_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasNextService
                        ? 'Next Service: $nextCatTitle'
                        : 'Submit for Approval',
                    style:
                        AppTextStyles.buttonText(color: Colors.white).copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _handleSubmitForApproval(
    BuildContext context, {
    required List<String> activeCategories,
  }) async {
    if (_isSubmittingForApproval) return;

    // Validate minimum requirements before submission
    final serverData = ref.read(onboardingCompleteDetailsProvider).value?.data;
    final localBranches = ref.read(branchesProvider);
    final allBranches = (serverData != null && serverData.branches.isNotEmpty)
        ? serverData.branches
        : localBranches;

    if (allBranches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please configure at least one branch before submitting.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Step to next service if multiple services were selected
    final currentCatIndex = activeCategories.indexOf(_selectedCatId);
    if (activeCategories.length > 1 &&
        currentCatIndex >= 0 &&
        currentCatIndex < activeCategories.length - 1) {
      final nextCat = activeCategories[currentCatIndex + 1];
      setState(() {
        _selectedCatId = nextCat;
      });
      ref.read(activeServiceTabProvider.notifier).state = nextCat;
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reviewing details for ${_getCategoryTitle(nextCat)}'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSubmittingForApproval = true);

    try {
      final repo = ref.read(onboardingRepositoryProvider);
      final success = await repo.completeOnboarding();

      if (!context.mounted) return;

      if (success) {
        // Update Riverpod state + persisted session to reflect UNDER_REVIEW
        await ref
            .read(authNotifierProvider.notifier)
            .updateProviderStatus('UNDER_REVIEW');

        // Clear repository level caches so next fetch makes fresh HTTP GET request
        ref.read(dashboardRepositoryProvider).clearCache();

        // Clear any unsubmitted draft category markers since application has been formally submitted
        ref.read(unsubmittedCategoriesProvider.notifier).state = {};
        ref.read(completedBranchServicesProvider.notifier).reset();
        ref.read(selectedBusinessTypesProvider.notifier).state = {};

        // Invalidate provider dashboard so it fetches fresh UNDER_REVIEW status & metrics
        ref.invalidate(dashboardServicesProvider);
        ref.invalidate(dashboardResponseProvider);
        ref.invalidate(branchesProvider);
        ref.invalidate(onboardingCompleteDetailsProvider);

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile submitted for approval successfully!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.dashboard,
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Failed to submit profile for approval. Please try again.'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An unexpected error occurred: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmittingForApproval = false);
      }
    }
  }

  // 1. Business Details Card (Frame 123)
  Widget _buildBusinessDetailsCard(
    BuildContext context,
    WidgetRef ref,
    String catId,
    String catTitle,
    ServiceBusinessDetailsModel? details,
    List<BranchModel> branches, {
    OnboardingProviderModel? providerInfo,
    OnboardingBusinessDetailModel? serverBusinessDetail,
    BranchModel? targetBranch,
    bool isLoadingDetails = false,
    int? eligibleBranchesCount,
  }) {
    final activeBranchId = ref.watch(activeBranchTabProvider);
    final currentBranch = targetBranch ??
        branches.firstWhere(
          (b) => b.id == activeBranchId,
          orElse: () => branches.firstWhere(
            (b) => b.isPrimary,
            orElse: () => branches.isNotEmpty
                ? branches.first
                : const BranchModel(
                    id: 'branch_1',
                    name: 'Main Branch',
                    address: '',
                  ),
          ),
        );
    final bool isServerAddrKm = serverBusinessDetail?.address.toLowerCase().endsWith('km') == true;
    final bool isDetailsAddrKm = details?.address.toLowerCase().endsWith('km') == true;

    final effectiveAddress = (serverBusinessDetail?.address.isNotEmpty == true && !isServerAddrKm)
        ? serverBusinessDetail!.address
        : (details?.address.isNotEmpty == true && !isDetailsAddrKm
            ? details!.address
            : (currentBranch.address.isNotEmpty && !currentBranch.address.toLowerCase().endsWith('km')
                ? currentBranch.address
                : ''));
    final effectiveServiceArea = serverBusinessDetail?.serviceArea?.isNotEmpty == true
        ? serverBusinessDetail!.serviceArea!
        : (isServerAddrKm
            ? serverBusinessDetail!.address
            : (details?.serviceArea.isNotEmpty == true
                ? details!.serviceArea
                : (isDetailsAddrKm ? details!.address : '')));
    final effectiveWorkingHours = serverBusinessDetail != null &&
            serverBusinessDetail.workingHours.isNotEmpty
        ? '${serverBusinessDetail.workingDays.isNotEmpty ? "${serverBusinessDetail.workingDays}  " : ""}${serverBusinessDetail.workingHours}'
        : (currentBranch.workingDays.isNotEmpty || currentBranch.workingHours.isNotEmpty
            ? '${currentBranch.workingDays.isNotEmpty ? "${currentBranch.workingDays}  " : ""}${currentBranch.workingHours}'
            : (details?.workingHours.isNotEmpty == true
                ? details!.workingHours
                : 'Not specified'));
    final effectiveContact = serverBusinessDetail?.contactNumber.isNotEmpty == true
        ? serverBusinessDetail!.contactNumber
        : (currentBranch.contactNumber.isNotEmpty
            ? currentBranch.contactNumber
            : (details?.contactNumber.isNotEmpty == true
                ? details!.contactNumber
                : (currentBranch.isPrimary ? (providerInfo?.contactNumber ?? '') : '')));
    final effectiveWhatsapp = serverBusinessDetail?.whatsappNumber.isNotEmpty == true
        ? serverBusinessDetail!.whatsappNumber
        : (currentBranch.whatsappNumber.isNotEmpty
            ? currentBranch.whatsappNumber
            : (details?.whatsappNumber.isNotEmpty == true
                ? details!.whatsappNumber
                : (currentBranch.isPrimary ? (providerInfo?.whatsappNumber ?? '') : '')));

    final effectiveOwnerName = serverBusinessDetail?.ownerName.isNotEmpty == true &&
            serverBusinessDetail!.ownerName.trim().toLowerCase() != 'pending'
        ? serverBusinessDetail.ownerName
        : (details?.ownerName.isNotEmpty == true &&
                details!.ownerName.trim().toLowerCase() != 'pending'
            ? details.ownerName
            : (currentBranch.isPrimary &&
                    providerInfo?.ownerName.isNotEmpty == true &&
                    providerInfo!.ownerName.trim().toLowerCase() != 'pending'
                ? providerInfo!.ownerName
                : (serverBusinessDetail?.ownerName.isNotEmpty == true
                    ? serverBusinessDetail!.ownerName
                    : (details?.ownerName.isNotEmpty == true
                        ? details!.ownerName
                        : ''))));

    final effectiveBusinessName = (serverBusinessDetail?.businessName.isNotEmpty == true &&
            serverBusinessDetail!.businessName.trim().toLowerCase() != 'pending')
        ? serverBusinessDetail.businessName
        : (details?.businessName.isNotEmpty == true &&
                details!.businessName.trim().toLowerCase() != 'pending'
            ? details.businessName
            : (currentBranch.name.isNotEmpty &&
                    currentBranch.name.trim().toLowerCase() != 'pending' &&
                    currentBranch.name.trim().toLowerCase() != 'main branch'
                ? currentBranch.name
                : (currentBranch.isPrimary &&
                        providerInfo?.businessName.isNotEmpty == true &&
                        providerInfo!.businessName.trim().toLowerCase() != 'pending'
                    ? providerInfo!.businessName
                    : (currentBranch.name.isNotEmpty ? currentBranch.name : 'Pending'))));

    final effectiveEmail = serverBusinessDetail?.email.isNotEmpty == true &&
            serverBusinessDetail!.email.trim().toLowerCase() != 'pending'
        ? serverBusinessDetail.email
        : (details?.email.isNotEmpty == true &&
                details!.email.trim().toLowerCase() != 'pending'
            ? details.email
            : (currentBranch.isPrimary &&
                    providerInfo?.email.isNotEmpty == true &&
                    providerInfo!.email.trim().toLowerCase() != 'pending'
                ? providerInfo!.email
                : ''));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E2F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Icon, Title, and Edit Pencil Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_outline_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Business Details',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.textPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _handleEditSection(
                  sectionTitle: 'Business Details',
                  routeName: AppRouter.businessDetails,
                  categoryId: catId,
                  branchId: currentBranch.id,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE8EEF5), height: 1),
          const SizedBox(height: 12),

          _buildFieldRow('Service Name', catTitle),
          _buildFieldRow('Owner Name', effectiveOwnerName.isNotEmpty ? effectiveOwnerName : 'Not provided'),
          _buildFieldRow('Business Name', effectiveBusinessName.isNotEmpty ? effectiveBusinessName : 'Not provided'),
          _buildFieldRow('Email', effectiveEmail.isNotEmpty ? effectiveEmail : 'Not provided'),
          _buildFieldRow('Address', effectiveAddress.isNotEmpty ? effectiveAddress : 'Not provided'),
          if (effectiveServiceArea.isNotEmpty)
            _buildFieldRow('Service Area', effectiveServiceArea),
          _buildFieldRow('Working Hours', effectiveWorkingHours),
          _buildFieldRow('Contact No', _formatPhoneNumber(effectiveContact)),
          _buildFieldRow('Whatsapp No', _formatPhoneNumber(effectiveWhatsapp)),
          _buildFieldRow('Configured Branches',
              '${eligibleBranchesCount ?? branches.length} ${(eligibleBranchesCount ?? branches.length) == 1 ? "Branch" : "Branches"}'),
          if (details != null && details.isConfigured) ...[
            if (details.supportedVehicleTypes.isNotEmpty)
              _buildFieldRow('Supported Vehicles', details.supportedVehicleTypes.join(', ')),
            if (details.brands.isNotEmpty)
              _buildFieldRow('Supported Brands', details.brands.join(', ')),
            if (details.supportedTyreBrands.isNotEmpty)
              _buildFieldRow('Tyre Brands', details.supportedTyreBrands.join(', ')),
            if (details.totalSlots != null)
              _buildFieldRow('Total Parking Slots', '${details.totalSlots} Slots'),
            if (details.availableSlots != null)
              _buildFieldRow('Available Slots', '${details.availableSlots} Slots'),
            if (details.totalEvSlots != null)
              _buildFieldRow('Total EV Slots', '${details.totalEvSlots} Slots'),
            if (details.availableEvSlots != null)
              _buildFieldRow('Available EV Slots', '${details.availableEvSlots} Slots'),
            if (details.amenities.isNotEmpty)
              _buildFieldRow('Amenities', details.amenities.join(', ')),
            if (details.stationHighlights.isNotEmpty)
              _buildFieldRow('Station Highlights', details.stationHighlights.join(', ')),
            if (details.availableFuelTypes.isNotEmpty)
              _buildFieldRow('Available Fuel Types', details.availableFuelTypes.join(', ')),
            if (details.yearsOfExperience != null && details.yearsOfExperience! > 0)
              _buildFieldRow('Experience', '${details.yearsOfExperience}+ Years'),
            if (details.customersServed != null && details.customersServed! > 0)
              _buildFieldRow('Customers Served', '${details.customersServed}+ Customers'),
            if (ServiceIdentifiers.supportsPaymentMethods(catId) &&
                details.paymentMethods.isNotEmpty)
              _buildFieldRow('Payment Methods', details.paymentMethods.join(', ')),
            if (details.languages.isNotEmpty)
              _buildFieldRow('Languages', details.languages.join(', ')),
            if (details.isLicensed)
              _buildFieldRow('Commercial License', 'Verified / Active'),
            if (details.isInsured)
              _buildFieldRow('Transit Insurance', 'Fully Insured'),
            if (details.has24x7LiveSupport)
              _buildFieldRow('24x7 Support', 'Available'),
            if (details.isRegistered)
              _buildFieldRow('Government Facility', 'Registered'),
          ] else if (isLoadingDetails) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ] else ...[
            _buildFieldRow('Service Details', 'Not configured for this branch'),
          ],
        ],
      ),
    );
  }

  // 1B. Configured Branches Card (Multi-Branch Overview)
  Widget _buildConfiguredBranchesCard(
    BuildContext context,
    WidgetRef ref,
    List<BranchModel> branches,
    String activeCatId,
    String activeCatTitle, {
    List<RegisteredBusinessTypeModel>? registeredBusinessTypes,
    Map<String, OnboardingBusinessDetailModel>? serverBusinessDetails,
    OnboardingStaffAvailabilityModel? serverStaff,
    Map<String, dynamic>? serverPhotos,
    List<dynamic>? serverServices,
  }) {
    final normTarget = ServiceIdentifiers.normalize(activeCatId);
    final eligibleBranches = _getEligibleBranchesForCategory(
      branches,
      activeCatId,
      registeredBusinessTypes: registeredBusinessTypes,
      serverBusinessDetails: serverBusinessDetails,
      serverStaff: serverStaff,
      serverPhotos: serverPhotos,
      serverServices: serverServices,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E2F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.apartment_rounded,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Configured Branches (${eligibleBranches.length})',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.textPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _handleEditSection(
                  sectionTitle: 'Business Details',
                  routeName: AppRouter.businessDetails,
                  categoryId: activeCatId,
                  branchId: ref.read(activeBranchTabProvider),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE8EEF5), height: 1),
          const SizedBox(height: 12),
          if (eligibleBranches.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Text(
                'No branches currently configured for $activeCatTitle.',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          for (int i = 0; i < eligibleBranches.length; i++) ...[
            Builder(
              builder: (context) {
                final branch = eligibleBranches[i];
                final offersActiveCat =
                    branch.isCategoryEnabled(activeCatId) ||
                        (branch.isPrimary &&
                            branch.enabledServiceCategoryIds.isEmpty);

                return Container(
                  margin:
                      EdgeInsets.only(bottom: i < eligibleBranches.length - 1 ? 12 : 0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: branch.isPrimary
                          ? AppColors.primary.withAlpha(100)
                          : const Color(0xFFDCE6F5),
                      width: 1.1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: branch.isPrimary
                                  ? AppColors.primary
                                  : const Color(0xFF334E68),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              branch.isPrimary
                                  ? 'PRIMARY BRANCH (HQ)'
                                  : branch.name.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          if (offersActiveCat)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(4),
                                border:
                                    Border.all(color: const Color(0xFF86EFAC)),
                              ),
                              child: Text(
                                'Offers $activeCatTitle',
                                style: const TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                                border:
                                    Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: const Text(
                                'Not offered at this branch',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          Text(
                            branch.isDocumentVerified ? 'Verified' : 'Pending',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: branch.isDocumentVerified
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              branch.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                size: 16, color: AppColors.textSecondary),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _handleEditBranch(
                              branch: branch,
                              categoryId: activeCatId,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              branch.address.isNotEmpty
                                  ? (branch.landmark.isNotEmpty
                                      ? (branch.landmark.toLowerCase().startsWith('near')
                                          ? '${branch.address} (${branch.landmark})'
                                          : '${branch.address} (Near ${branch.landmark})')
                                      : branch.address)
                                  : 'Address not entered',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              branch.contactNumber.isNotEmpty
                                  ? '+91 ${branch.contactNumber}'
                                  : 'Not provided',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${branch.workingDays}: ${branch.workingHours}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final sId in branch.enabledServiceCategoryIds)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border:
                                    Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Text(
                                _getCategoryTitle(sId),
                                style: const TextStyle(
                                    fontSize: 9.5,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                        ],
                      ),
                      if (!branch.isPrimary) ...[
                        Builder(builder: (context) {
                          final localMap = ref.watch(perServiceBusinessDetailsProvider);
                          final keys = [
                            '${branch.id}:$activeCatId',
                            '${branch.id}:$normTarget',
                          ];
                          String? bName;
                          String? bContact;
                          for (final k in keys) {
                            if (serverBusinessDetails != null &&
                                serverBusinessDetails.containsKey(k)) {
                              final d = serverBusinessDetails[k]!;
                              if (d.businessName.isNotEmpty) {
                                bName = d.businessName;
                                bContact = d.contactNumber;
                                break;
                              }
                            }
                            if (localMap.containsKey(k)) {
                              final d = localMap[k]!;
                              if (d.businessName.isNotEmpty) {
                                bName = d.businessName;
                                bContact = d.contactNumber;
                                break;
                              }
                            }
                          }
                          if (bName != null && bName.isNotEmpty) {
                            final lowerName = bName.toLowerCase();
                            final isCrossServiceLeak = (activeCatId != ServiceIdentifiers.vehicleDetailing &&
                                    lowerName.contains('detailing')) ||
                                (activeCatId != ServiceIdentifiers.vehicleCare &&
                                    lowerName.contains('vehicle care'));
                            if (isCrossServiceLeak) {
                              bName = '${branch.name} - $activeCatTitle';
                            }
                          } else {
                            if (!branch.isPrimary) {
                              bName = '${branch.name} - $activeCatTitle';
                              bContact = branch.contactNumber;
                            } else {
                              return const SizedBox.shrink();
                            }
                          }
                          final effectiveContact = (bContact != null && bContact.isNotEmpty)
                              ? bContact
                              : branch.contactNumber;
                          return Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: const Color(0xFFDBEAFE)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.storefront_outlined,
                                    size: 12, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '$bName${effectiveContact.isNotEmpty ? " • +91 $effectiveContact" : ""}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // 2. Services & Photos Card (Frame 124)
  Widget _buildServicesAndPhotosCard(
    BuildContext context,
    WidgetRef ref,
    String catId,
    List<dynamic> services, {
    List<RegisteredBusinessTypeModel>? registeredBusinessTypes,
    OnboardingBusinessDetailModel? serverBusinessDetail,
    Map<String, OnboardingBusinessDetailModel>? serverBusinessDetails,
    OnboardingProviderModel? providerInfo,
    List<dynamic>? serverServices,
    Map<String, dynamic>? serverPhotos,
    OnboardingStaffAvailabilityModel? serverStaff,
    List<BranchModel>? branches,
    String? catTitle,
  }) {
    final eligibleBranches = _getEligibleBranchesForCategory(
      branches ?? [],
      catId,
      registeredBusinessTypes: registeredBusinessTypes,
      serverBusinessDetails: serverBusinessDetails ??
          (serverBusinessDetail != null
              ? {'${serverBusinessDetail.branchId}:$catId': serverBusinessDetail}
              : null),
      serverStaff: serverStaff,
      serverPhotos: serverPhotos,
      serverServices: serverServices,
    );

    final effectiveBranches = eligibleBranches.isNotEmpty
        ? eligibleBranches
        : (branches != null && branches.isNotEmpty
            ? [branches.firstWhere((b) => b.isPrimary, orElse: () => branches.first)]
            : const <BranchModel>[]);
    final displayCatTitle = catTitle ?? _getCategoryTitle(catId);
    final catNorm = ServiceIdentifiers.normalize(catId);
    final localWork = ref.watch(businessWorkPhotoPathsProvider);
    final localMain = ref.watch(businessMainPhotoPathsProvider);
    final localBranchServicesMap = ref.watch(branchServicesProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E2F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Icon, Title, and Edit Pencil Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.build_circle_outlined,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Services & Photos',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.textPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _handleEditSection(
                  sectionTitle: 'Services & Photos',
                  routeName: AppRouter.servicesPhotos,
                  categoryId: catId,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // For each branch, render branch card matching Image A
          for (int i = 0; i < effectiveBranches.length; i++) ...[
            Builder(
              builder: (context) {
                final branch = effectiveBranches[i];
                final branchLabel = 'Branch ${i + 1}';
                final branchTitle = (branch.isPrimary || i == 0) &&
                        (providerInfo?.businessName.trim().isNotEmpty == true)
                    ? providerInfo!.businessName.trim()
                    : (branch.name.trim().isNotEmpty && branch.name != 'Main Branch'
                        ? branch.name.trim()
                        : ((providerInfo?.businessName.trim().isNotEmpty == true)
                            ? providerInfo!.businessName.trim()
                            : branchLabel));

                // 1. Determine services offered at this branch
                List<String> branchServicesList = [];
                final branchApiData =
                    ref.watch(branchServicesPhotosProvider(branch.id)).valueOrNull?.data;

                final localBranchServices = localBranchServicesMap[branch.id];
                if (localBranchServices != null && localBranchServices.isNotEmpty) {
                  branchServicesList = localBranchServices
                      .where((s) =>
                          s.isSelected &&
                          (s.categoryId == catId ||
                              ServiceIdentifiers.normalize(s.categoryId) == catNorm ||
                              s.categoryId == 'custom' ||
                              s.categoryId.isEmpty))
                      .map((s) => s.title.toString().trim())
                      .where((t) => t.isNotEmpty)
                      .toSet()
                      .toList();
                }

                if (branchServicesList.isEmpty &&
                    branchApiData != null &&
                    branchApiData.services.isNotEmpty) {
                  branchServicesList = branchApiData.services
                      .where((s) {
                        if (s == null) return false;
                        final sCatId = (s is Map
                                ? (s['category_id'] ??
                                    s['service_category'] ??
                                    s['category'])
                                : null)
                            ?.toString() ??
                            '';
                        return sCatId.isEmpty ||
                            sCatId == catId ||
                            ServiceIdentifiers.normalize(sCatId) == catNorm;
                      })
                      .map((s) {
                        if (s is Map) {
                          final svc = s['service'];
                          if (svc is Map && svc['name'] != null) {
                            return svc['name'].toString().trim();
                          }
                          return (s['name'] ?? s['title'] ?? '').toString().trim();
                        }
                        return '';
                      })
                      .where((t) => t.isNotEmpty)
                      .toSet()
                      .toList();
                }

                if (branchServicesList.isEmpty &&
                    serverServices != null &&
                    serverServices.isNotEmpty) {
                  branchServicesList = serverServices
                      .where((s) {
                        if (s == null) return false;
                        final sBranchId = (s is Map
                                ? (s['branch_id'] ?? s['location_id'])
                                : null)
                            ?.toString();
                        final sCatId = (s is Map
                                ? (s['category_id'] ??
                                    s['service_category'] ??
                                    s['category'])
                                : null)
                            ?.toString() ??
                            '';
                        final matchesBranch = sBranchId == branch.id ||
                            (sBranchId == null && branch.isPrimary) ||
                            (effectiveBranches.length == 1);
                        final matchesCat = sCatId == catId ||
                            ServiceIdentifiers.normalize(sCatId) == catNorm;
                        return matchesBranch && matchesCat;
                      })
                      .map((s) {
                        if (s is Map) {
                          final svc = s['service'];
                          if (svc is Map && svc['name'] != null) {
                            return svc['name'].toString().trim();
                          }
                          return (s['name'] ?? s['title'] ?? '').toString().trim();
                        }
                        return '';
                      })
                      .where((t) => t.isNotEmpty)
                      .toSet()
                      .toList();
                }

                if (branchServicesList.isEmpty && services.isNotEmpty) {
                  if (branch.isPrimary && effectiveBranches.length == 1) {
                    branchServicesList = services
                        .map((s) => s.title.toString().trim())
                        .where((t) => t.isNotEmpty)
                        .toSet()
                        .toList();
                  }
                }

                // If no individual catalog services are returned, but the category is registered
                // at this branch (or branch details are configured), emit the category-level service representation
                if (branchServicesList.isEmpty) {
                  final reg = registeredBusinessTypes
                      ?.where((r) =>
                          r.isRegistered &&
                          ServiceIdentifiers.normalize(r.categoryId) == catNorm)
                      .firstOrNull;

                  final bool isRegisteredAtBranch;
                  if (reg != null && reg.branchIds.isNotEmpty) {
                    isRegisteredAtBranch = reg.branchIds.contains(branch.id) ||
                        (branch.isPrimary &&
                            (reg.branchIds.contains('primary') ||
                                reg.branchIds.contains(branch.id)));
                  } else {
                    isRegisteredAtBranch = (reg != null && reg.isRegistered) ||
                        (serverBusinessDetails != null &&
                            OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
                                  businessDetails: serverBusinessDetails,
                                  branchId: branch.id,
                                  categoryId: catId,
                                  isPrimary: branch.isPrimary,
                                )?.isConfigured ==
                                true) ||
                        branch.isCategoryEnabled(catNorm) ||
                        branch.isCategoryEnabled(catId);
                  }

                  if (isRegisteredAtBranch) {
                    branchServicesList = [displayCatTitle];
                  }
                }

                // 2. Determine uploaded photos for this branch (Main & Work Photos separated)

                String normalizePhotoKey(String path) {
                  var p = path.trim();
                  if (p.contains('?')) {
                    p = p.split('?').first;
                  }
                  final storageIdx = p.indexOf('/storage/');
                  if (storageIdx != -1) {
                    return p.substring(storageIdx + 9).toLowerCase();
                  }
                  final provIdx = p.indexOf('provider_photos/');
                  if (provIdx != -1) {
                    return p.substring(provIdx).toLowerCase();
                  }
                  return p.split(RegExp(r'[/\\]')).last.toLowerCase();
                }

                bool isValidPhoto(String path) {
                  final clean = path.trim();
                  if (clean.isEmpty) return false;
                  final lower = clean.toLowerCase();
                  if (lower.startsWith('photo ') ||
                      lower == 'photo' ||
                      lower == 'null' ||
                      lower == '[]' ||
                      lower == '{}' ||
                      lower == 'undefined' ||
                      lower.contains('placeholder')) {
                    return false;
                  }
                  return true;
                }

                final branchMainPhotos = <String>{};
                final branchWorkPhotos = <String>{};

                void addMainPhoto(String? path) {
                  if (path == null) return;
                  final clean = path.trim();
                  if (!isValidPhoto(clean)) return;
                  branchMainPhotos.add(clean);
                }

                void addWorkPhoto(String? path) {
                  if (path == null) return;
                  final clean = path.trim();
                  if (!isValidPhoto(clean)) return;
                  if (!branchMainPhotos.contains(clean)) {
                    branchWorkPhotos.add(clean);
                  }
                }

                final catAliases = [
                  catId,
                  if (catNorm != catId) catNorm,
                ];

                bool hasServerPhotosForBranch = false;

                // 1. Check branchApiData from GET /branches/{id}/services-photos
                if (branchApiData != null) {
                  for (final alias in catAliases) {
                    final k = '${branch.id}:$alias';
                    final mainVal = branchApiData.mainPhotos[k] ??
                        (branch.isPrimary ? branchApiData.mainPhotos[alias] : null);
                    if (mainVal is String && isValidPhoto(mainVal)) {
                      addMainPhoto(mainVal);
                      hasServerPhotosForBranch = true;
                    }
                    final workVal = branchApiData.workPhotos[k] ??
                        (branch.isPrimary ? branchApiData.workPhotos[alias] : null);
                    if (workVal is List) {
                      for (final it in workVal) {
                        final raw = it is Map ? (it['url'] ?? it['path']) : it;
                        if (raw != null && isValidPhoto(raw.toString())) {
                          addWorkPhoto(raw.toString());
                          hasServerPhotosForBranch = true;
                        }
                      }
                    } else if (workVal is String && isValidPhoto(workVal)) {
                      addWorkPhoto(workVal);
                      hasServerPhotosForBranch = true;
                    }
                  }
                }

                // 2. Check serverPhotos from GET /onboarding/complete if not already provided
                if (!hasServerPhotosForBranch && serverPhotos != null) {
                  final mainSec = serverPhotos['main_photos'] ?? serverPhotos['all_main_photos'];
                  final workSec = serverPhotos['work_photos'] ?? serverPhotos['all_work_photos'];

                  if (mainSec is Map) {
                    for (final alias in catAliases) {
                      final k1 = '${branch.id}:$alias';
                      final k2 = '${branch.id}_$alias';
                      final val = mainSec[k1] ?? mainSec[k2] ?? (branch.isPrimary ? mainSec[alias] : null);
                      if (val != null) {
                        final raw = val is Map ? (val['url'] ?? val['path']) : val;
                        if (raw != null && isValidPhoto(raw.toString())) {
                          addMainPhoto(raw.toString());
                          hasServerPhotosForBranch = true;
                          break;
                        }
                      }
                    }
                  }

                  if (workSec is Map) {
                    for (final alias in catAliases) {
                      final k1 = '${branch.id}:$alias';
                      final k2 = '${branch.id}_$alias';
                      final val = workSec[k1] ?? workSec[k2] ?? (branch.isPrimary ? workSec[alias] : null);
                      if (val is List) {
                        for (final item in val) {
                          final raw = item is Map ? (item['url'] ?? item['path']) : item;
                          if (raw != null && isValidPhoto(raw.toString())) {
                            addWorkPhoto(raw.toString());
                            hasServerPhotosForBranch = true;
                          }
                        }
                      } else if (val != null) {
                        final raw = val is Map ? (val['url'] ?? val['path']) : val;
                        if (raw != null && isValidPhoto(raw.toString())) {
                          addWorkPhoto(raw.toString());
                          hasServerPhotosForBranch = true;
                        }
                      }
                    }
                  }
                }

                // 3. Fallback to local photos strictly ONLY if no server photos exist for this branch
                if (!hasServerPhotosForBranch) {
                  for (final alias in catAliases) {
                    final k1 = '${branch.id}:$alias';
                    final k2 = '${branch.id}_$alias';
                    if (localMain.containsKey(k1) && isValidPhoto(localMain[k1]!)) {
                      addMainPhoto(localMain[k1]);
                    } else if (localMain.containsKey(k2) && isValidPhoto(localMain[k2]!)) {
                      addMainPhoto(localMain[k2]);
                    } else if (branch.isPrimary && localMain.containsKey(alias) && isValidPhoto(localMain[alias]!)) {
                      addMainPhoto(localMain[alias]);
                    }

                    if (localWork.containsKey(k1)) {
                      for (final p in localWork[k1]!) {
                        if (isValidPhoto(p)) addWorkPhoto(p);
                      }
                    } else if (localWork.containsKey(k2)) {
                      for (final p in localWork[k2]!) {
                        if (isValidPhoto(p)) addWorkPhoto(p);
                      }
                    } else if (branch.isPrimary && localWork.containsKey(alias)) {
                      for (final p in localWork[alias]!) {
                        if (isValidPhoto(p)) addWorkPhoto(p);
                      }
                    }
                  }
                }

                return Container(
                  margin: EdgeInsets.only(
                      bottom: i < effectiveBranches.length - 1 ? 14 : 0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Branch Name & Category Subtitle on Left, Mint Green Pill Badge on Right
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  branchTitle,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  displayCatTitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              branchLabel,
                              style: const TextStyle(
                                color: Color(0xFF166534),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Services offered section
                      const Text(
                        'Services offered',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (branchServicesList.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final sTitle in branchServicesList)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  sTitle,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                          ],
                        )
                      else
                        const Text(
                          'No services offered at this branch',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF64748B),
                          ),
                        ),

                      const SizedBox(height: 14),

                      // Main Photos section
                      const Text(
                        'Main Photo',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (branchMainPhotos.isNotEmpty)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final p in branchMainPhotos)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: GestureDetector(
                                    onTap: () =>
                                        _showPhotoPreviewDialog(context, p),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        width: 76,
                                        height: 76,
                                        child: _buildProfilePhotoItem(p, catId),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        )
                      else
                        const Text(
                          'No main photo uploaded for this branch',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF64748B),
                          ),
                        ),

                      const SizedBox(height: 14),

                      // Work Photos section
                      const Text(
                        'Work Photos',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (branchWorkPhotos.isNotEmpty)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final p in branchWorkPhotos)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: GestureDetector(
                                    onTap: () =>
                                        _showPhotoPreviewDialog(context, p),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        width: 76,
                                        height: 76,
                                        child: _buildProfilePhotoItem(p, catId),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        )
                      else
                        const Text(
                          'No work photos uploaded for this branch',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  void _showPhotoPreviewDialog(BuildContext context, String pathOrUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1.2,
                  child: _buildProfilePhotoItem(pathOrUrl, _selectedCatId),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(dialogCtx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePhotoItem(String pathOrUrl, String catId) {
    if (pathOrUrl.trim().isEmpty) {
      return Container(
        color: const Color(0xFFE2E8F0),
        child: const Icon(Icons.photo, size: 20, color: AppColors.textSecondary),
      );
    }
    return GalleryPhotoItem(photoPath: pathOrUrl);
  }

  // 3. Technical staff Count Card (Frame 327)
  Widget _buildTechnicalStaffCard(
    BuildContext context,
    WidgetRef ref,
    String catId,
    ServiceStaffModel? staff, {
    List<RegisteredBusinessTypeModel>? registeredBusinessTypes,
    OnboardingStaffAvailabilityModel? serverStaff,
    Map<String, OnboardingBusinessDetailModel>? serverBusinessDetails,
    Map<String, dynamic>? serverPhotos,
    List<dynamic>? serverServices,
    List<BranchModel>? branches,
    OnboardingProviderModel? providerInfo,
  }) {
    final eligibleBranches = _getEligibleBranchesForCategory(
      branches ?? [],
      catId,
      registeredBusinessTypes: registeredBusinessTypes,
      serverBusinessDetails: serverBusinessDetails,
      serverStaff: serverStaff,
      serverPhotos: serverPhotos,
      serverServices: serverServices,
    );

    final effectiveBranches = eligibleBranches.isNotEmpty
        ? eligibleBranches
        : (branches != null && branches.isNotEmpty
            ? [branches.firstWhere((b) => b.isPrimary, orElse: () => branches.first)]
            : const <BranchModel>[]);

    final fallbackStaff = ref
        .read(perServiceStaffProvider.notifier)
        .getStaff(catId, _getCategoryTitle(catId));

    final primaryRoleLabel = serverStaff?.primaryRole.isNotEmpty == true
        ? serverStaff!.primaryRole
        : (staff?.primaryRole.isNotEmpty == true
            ? staff!.primaryRole
            : fallbackStaff.primaryRole);

    final primaryCountVal =
        serverStaff?.primaryCount ?? (staff?.primaryCount ?? fallbackStaff.primaryCount);

    final secondaryRoleLabel = serverStaff?.secondaryRole.isNotEmpty == true
        ? serverStaff!.secondaryRole
        : (staff?.secondaryRole.isNotEmpty == true
            ? staff!.secondaryRole
            : fallbackStaff.secondaryRole);

    final secondaryCountVal =
        serverStaff?.secondaryCount ?? (staff?.secondaryCount ?? fallbackStaff.secondaryCount);

    final is24x7 =
        serverStaff?.is24x7Available ?? (staff?.is24x7Available ?? true);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E2F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Icon, Title, and Edit Pencil Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.engineering_outlined,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Technical Staff Count',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.textPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _handleEditSection(
                  sectionTitle: 'Staff & Availability',
                  routeName: AppRouter.staffAvailability,
                  categoryId: catId,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // For each branch, render branch card matching Image B
          for (int i = 0; i < effectiveBranches.length; i++) ...[
            Builder(
              builder: (context) {
                final branch = effectiveBranches[i];
                final branchLabel = 'Branch ${i + 1}';
                final branchTitle = (branch.isPrimary || i == 0) &&
                        (providerInfo?.businessName.trim().isNotEmpty == true)
                    ? providerInfo!.businessName.trim()
                    : (branch.name.trim().isNotEmpty && branch.name != 'Main Branch'
                        ? branch.name.trim()
                        : ((providerInfo?.businessName.trim().isNotEmpty == true)
                            ? providerInfo!.businessName.trim()
                            : branchLabel));

                // Determine allocated count and role breakdown for this branch strictly isolated
                int branchPrimaryCount = 0;
                int branchSecondaryCount = 0;
                int branchStaffTotal = 0;

                // Priority 1: Backend authoritative serverStaff allocation
                if (serverStaff != null && serverStaff.branchStaffAllocation.isNotEmpty) {
                  final int? allocated = serverStaff.branchStaffAllocation[branch.id];
                  if (allocated != null) {
                    branchStaffTotal = allocated;
                    if (allocated == 0) {
                      branchPrimaryCount = 0;
                      branchSecondaryCount = 0;
                    } else if (secondaryRoleLabel.isEmpty || secondaryCountVal == 0) {
                      branchPrimaryCount = allocated;
                      branchSecondaryCount = 0;
                    } else {
                      final int totalStaff = primaryCountVal + secondaryCountVal;
                      if (totalStaff > 0) {
                        branchPrimaryCount = ((allocated * primaryCountVal) / totalStaff).round();
                        if (branchPrimaryCount >= allocated && secondaryCountVal > 0 && allocated > 1) {
                          branchPrimaryCount = allocated - 1;
                        }
                        branchSecondaryCount = allocated - branchPrimaryCount;
                      } else {
                        branchPrimaryCount = allocated;
                        branchSecondaryCount = 0;
                      }
                    }
                  } else {
                    // Branch is explicitly not allocated in serverStaff.branchStaffAllocation
                    branchStaffTotal = 0;
                    branchPrimaryCount = 0;
                    branchSecondaryCount = 0;
                  }
                } else if (serverStaff != null && effectiveBranches.length == 1 && branch.isPrimary) {
                  // Single primary branch takes total staff if no branch-level map was provided
                  branchPrimaryCount = primaryCountVal;
                  branchSecondaryCount = secondaryCountVal;
                  branchStaffTotal = branchPrimaryCount + branchSecondaryCount;
                } else {
                  // Priority 2: Check in-memory/wizard staff if specifically saved for this branch
                  final perServiceStaffMap = ref.read(perServiceStaffProvider);
                  final branchStaffKey = '$catId:${branch.id}';
                  if (perServiceStaffMap.containsKey(branchStaffKey)) {
                    final bStaff = perServiceStaffMap[branchStaffKey]!;
                    branchPrimaryCount = bStaff.primaryCount;
                    branchSecondaryCount = bStaff.secondaryCount;
                    branchStaffTotal = branchPrimaryCount + branchSecondaryCount;
                  } else if (staff != null && staff.branchStaffAllocation.containsKey(branch.id)) {
                    final int? allocated = staff.branchStaffAllocation[branch.id];
                    if (allocated != null) {
                      branchStaffTotal = allocated;
                      if (allocated == 0) {
                        branchPrimaryCount = 0;
                        branchSecondaryCount = 0;
                      } else if (secondaryRoleLabel.isEmpty || secondaryCountVal == 0) {
                        branchPrimaryCount = allocated;
                        branchSecondaryCount = 0;
                      } else {
                        final int totalStaff = primaryCountVal + secondaryCountVal;
                        if (totalStaff > 0) {
                          branchPrimaryCount = ((allocated * primaryCountVal) / totalStaff).round();
                          if (branchPrimaryCount >= allocated && secondaryCountVal > 0 && allocated > 1) {
                            branchPrimaryCount = allocated - 1;
                          }
                          branchSecondaryCount = allocated - branchPrimaryCount;
                        } else {
                          branchPrimaryCount = allocated;
                          branchSecondaryCount = 0;
                        }
                      }
                    }
                  } else if (effectiveBranches.length == 1 && branch.isPrimary) {
                    branchPrimaryCount = primaryCountVal;
                    branchSecondaryCount = secondaryCountVal;
                    branchStaffTotal = branchPrimaryCount + branchSecondaryCount;
                  } else {
                    // Unallocated branch
                    branchPrimaryCount = 0;
                    branchSecondaryCount = 0;
                    branchStaffTotal = 0;
                  }
                }

                return Container(
                  margin: EdgeInsets.only(
                      bottom: i < effectiveBranches.length - 1 ? 14 : 0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Branch Name on Left, Grey Pill on Right
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              branchTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              branchLabel,
                              style: const TextStyle(
                                color: Color(0xFF166534),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Table Header: Staff role vs Count
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Staff role',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            'Count',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Divider(color: Color(0xFFF1F5F9), height: 1),
                      const SizedBox(height: 10),

                      // Primary Role Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              primaryRoleLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$branchPrimaryCount',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),

                      // Secondary Role Row (if secondary role exists)
                      if (secondaryRoleLabel.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                secondaryRoleLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF334155),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$branchSecondaryCount',
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 14),

                      // Total allocated Section
                      const Text(
                        'Total allocated',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Big Green Staff Count
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$branchStaffTotal',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF15803D),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'staff',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      if (i == 0) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '24/7 availability: ${is24x7 ? "Yes" : "No"} (category-level setting)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFCBD5E1),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_downward,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // 4. Document Verification Card (Frame 328)
  Widget _buildDocumentVerificationCard(
    BuildContext context,
    WidgetRef ref,
    String catId,
    List<dynamic> docs, {
    List<RegisteredBusinessTypeModel>? registeredBusinessTypes,
    List<OnboardingDocumentModel>? serverDocs,
    Map<String, OnboardingBusinessDetailModel>? serverBusinessDetails,
    OnboardingStaffAvailabilityModel? serverStaff,
    Map<String, dynamic>? serverPhotos,
    List<dynamic>? serverServices,
    List<BranchModel>? branches,
  }) {
    final perServiceDocsMap = ref.watch(perServiceDocumentsProvider);
    final List<_UploadedDocItem> uploadedDocs = [];
    final Set<String> seenKeys = {};

    final normTarget = ServiceIdentifiers.normalize(catId);
    final eligibleBranches = _getEligibleBranchesForCategory(
      branches ?? [],
      catId,
      registeredBusinessTypes: registeredBusinessTypes,
      serverBusinessDetails: serverBusinessDetails,
      serverStaff: serverStaff,
      serverPhotos: serverPhotos,
      serverServices: serverServices,
    );
    final eligibleBranchIds = eligibleBranches.map((b) => b.id).toSet();

    final isDriverOrMechanic = ServiceIdentifiers.isDriver(catId) ||
        ServiceIdentifiers.isMechanic(catId);

    bool isDocValidForService(String docIdOrType, String docTitle, bool isBranchDoc) {
      final normType = docIdOrType.toLowerCase().replaceAll('-', '_').trim();
      final normTitle = docTitle.toLowerCase().trim();

      if (isBranchDoc) {
        // Driver and Mechanic are individual freelance services and do not have branch documents
        if (isDriverOrMechanic) {
          return false;
        }
        return true;
      }

      // Owner-level document
      if (isDriverOrMechanic) {
        // Driver & Mechanic allow aadhar, license, experience, technical, workshop_proof
        return normType == 'aadhar' ||
            normType == 'license' ||
            normType == 'driving_license' ||
            normType == 'experience' ||
            normType == 'experience_certificate' ||
            normType == 'technical' ||
            normType == 'technical_certificate' ||
            normType == 'workshop_proof' ||
            normType == 'workshop_association_proof' ||
            normTitle.contains('aadhaar') ||
            normTitle.contains('aadhar') ||
            normTitle.contains('driving') ||
            normTitle.contains('experience') ||
            normTitle.contains('technical') ||
            normTitle.contains('workshop');
      } else {
        // For all 17 business services (e.g. Service Station, Workshop, Fuel, etc.):
        // Under no circumstances should unrelated documents (experience certificate,
        // technical certificate, workshop association proof) be displayed.
        if (normType == 'experience' ||
            normType == 'experience_certificate' ||
            normType == 'technical' ||
            normType == 'technical_certificate' ||
            normType == 'workshop_proof' ||
            normType == 'workshop_association_proof' ||
            normTitle.contains('experience') ||
            normTitle.contains('technical') ||
            normTitle.contains('workshop')) {
          return false;
        }

        return normType == 'aadhar' ||
            normType == 'license' ||
            normType == 'driving_license' ||
            normTitle.contains('aadhaar') ||
            normTitle.contains('aadhar') ||
            normTitle.contains('driving');
      }
    }

    // 1. Process serverDocs
    if (serverDocs != null) {
      for (final sDoc in serverDocs) {
        if (sDoc.status.toUpperCase() == 'UNUPLOADED') continue;
        final isBranchDoc = sDoc.branchId != null && sDoc.branchId!.isNotEmpty;
        if (isBranchDoc && eligibleBranchIds.isNotEmpty && !eligibleBranchIds.contains(sDoc.branchId)) {
          continue;
        }
        if (!isDocValidForService(sDoc.documentType, sDoc.title, isBranchDoc)) {
          continue;
        }
        final key = '${sDoc.branchId ?? "owner"}_${sDoc.title.toLowerCase().trim()}';
        if (seenKeys.add(key)) {
          uploadedDocs.add(_UploadedDocItem(
            title: sDoc.title,
            branchId: sDoc.branchId,
            status: sDoc.status.isNotEmpty ? sDoc.status : 'UPLOADED',
            fileUrl: sDoc.fileUrl,
            filePath: sDoc.filePath,
          ));
        }
      }
    }

    // 2. Process localDocs: strictly scoped to catId and its eligible branch keys
    final allLocalDocs = <DocumentItemModel>[
      ...docs.whereType<DocumentItemModel>(),
    ];
    for (final entry in perServiceDocsMap.entries) {
      if (entry.key == catId || entry.key == normTarget) {
        for (final doc in entry.value) {
          if (!allLocalDocs.any((d) => d.id == doc.id && d.branchId == doc.branchId)) {
            allLocalDocs.add(doc);
          }
        }
      } else if (entry.key.startsWith('$normTarget:') || entry.key.startsWith('$catId:')) {
        final bId = entry.key.split(':').last;
        if (eligibleBranchIds.isEmpty || eligibleBranchIds.contains(bId)) {
          for (final doc in entry.value) {
            if (!allLocalDocs.any((d) => d.id == doc.id && d.branchId == doc.branchId)) {
              allLocalDocs.add(doc);
            }
          }
        }
      }
    }

    for (final lDoc in allLocalDocs) {
      if (!lDoc.isUploaded) continue;
      final isBranchDoc = lDoc.branchId != null && lDoc.branchId!.isNotEmpty;
      if (isBranchDoc && eligibleBranchIds.isNotEmpty && !eligibleBranchIds.contains(lDoc.branchId)) {
        continue;
      }
      if (!isDocValidForService(lDoc.id, lDoc.title, isBranchDoc)) {
        continue;
      }
      final key = '${lDoc.branchId ?? "owner"}_${lDoc.title.toLowerCase().trim()}';
      if (seenKeys.add(key)) {
        uploadedDocs.add(_UploadedDocItem(
          title: lDoc.title,
          branchId: lDoc.branchId,
          status: 'UPLOADED',
          filePath: lDoc.remoteFilePath,
          localFilePath: lDoc.localFilePath,
        ));
      } else {
        final idx = uploadedDocs.indexWhere((u) =>
            '${u.branchId ?? "owner"}_${u.title.toLowerCase().trim()}' == key);
        if (idx != -1 && uploadedDocs[idx].localFilePath == null && lDoc.localFilePath != null) {
          uploadedDocs[idx] = _UploadedDocItem(
            title: uploadedDocs[idx].title,
            branchId: uploadedDocs[idx].branchId,
            status: uploadedDocs[idx].status,
            fileUrl: uploadedDocs[idx].fileUrl,
            filePath: uploadedDocs[idx].filePath,
            localFilePath: lDoc.localFilePath,
          );
        }
      }
    }

    final ownerDocs = uploadedDocs.where((d) => d.branchId == null).toList();
    final branchDocs = uploadedDocs
        .where((d) =>
            d.branchId != null &&
            (eligibleBranchIds.isEmpty || eligibleBranchIds.contains(d.branchId)))
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E2F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Icon, Title, and Edit Pencil Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.verified_outlined,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        uploadedDocs.isNotEmpty
                            ? 'Document Verification (${uploadedDocs.length})'
                            : 'Document Verification',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.textPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _handleEditSection(
                  sectionTitle: 'Document Verification',
                  routeName: AppRouter.documentVerification,
                  categoryId: catId,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE8EEF5), height: 1),
          const SizedBox(height: 12),

          if (uploadedDocs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.folder_open_outlined,
                      size: 32,
                      color: AppColors.textSecondary.withAlpha(120),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No documents uploaded yet',
                      style: AppTextStyles.caption(color: AppColors.textSecondary)
                          .copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // 1. Owner Documents Section
            if (ownerDocs.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Owner Documents',
                      style: AppTextStyles.bodyMedium(
                              color: AppColors.textPrimary)
                          .copyWith(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              for (final doc in ownerDocs) ...[
                _buildUploadedDocRow(context, doc),
                const Divider(color: Color(0xFFF1F5F9), height: 1),
              ],
            ],

            // 2. Branch Documents Section (Grouped by branch)
            if (branchDocs.isNotEmpty) ...[
              () {
                final branchGroups = <String, List<_UploadedDocItem>>{};
                for (final bDoc in branchDocs) {
                  final bId = bDoc.branchId!;
                  branchGroups.putIfAbsent(bId, () => []).add(bDoc);
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final entry in branchGroups.entries) ...[
                      Builder(builder: (context) {
                        final bId = entry.key;
                        final branchName = branches?.firstWhere(
                              (b) => b.id == bId,
                              orElse: () => BranchModel(id: bId, name: bId),
                            ).name ??
                            'Branch $bId';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 8, bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.storefront_outlined,
                                      size: 15, color: AppColors.primary),
                                  const SizedBox(width: 6),
                                  Text(
                                    branchName,
                                    style: AppTextStyles.bodyMedium(
                                            color: AppColors.textPrimary)
                                        .copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            for (final doc in entry.value) ...[
                              _buildUploadedDocRow(context, doc),
                              const Divider(
                                  color: Color(0xFFF1F5F9), height: 1),
                            ],
                          ],
                        );
                      }),
                    ],
                  ],
                );
              }(),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildUploadedDocRow(
    BuildContext context,
    _UploadedDocItem doc,
  ) {
    final isVerified = doc.status.toUpperCase() == 'VERIFIED';
    final hasLocalFile = doc.localFilePath != null &&
        doc.localFilePath!.isNotEmpty &&
        File(doc.localFilePath!).existsSync();
    final rawRemoteUrl = doc.fileUrl ?? doc.filePath;
    final effectiveUrl = (rawRemoteUrl != null && rawRemoteUrl.isNotEmpty)
        ? ApiEndpoints.storageUrl(rawRemoteUrl)
        : '';

    return InkWell(
      onTap: () => _showUploadedDocPreviewDialog(context, doc),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    style: AppTextStyles.caption(color: AppColors.textPrimary)
                        .copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isVerified
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          doc.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isVerified
                                ? const Color(0xFF15803D)
                                : const Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 44,
                height: 34,
                color: const Color(0xFFF1F5F9),
                child: doc.isImage
                    ? (hasLocalFile
                        ? Image.file(
                            File(doc.localFilePath!),
                            width: 44,
                            height: 34,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          )
                        : (effectiveUrl.isNotEmpty
                            ? Image.network(
                                effectiveUrl,
                                width: 44,
                                height: 34,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.image_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Icon(
                                Icons.image_outlined,
                                size: 18,
                                color: AppColors.primary,
                              )))
                    : const Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 20,
                        color: Color(0xFFDC2626),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadedDocPreviewDialog(
    BuildContext context,
    _UploadedDocItem doc,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final hasLocalFile = doc.localFilePath != null &&
            doc.localFilePath!.isNotEmpty &&
            File(doc.localFilePath!).existsSync();
        final rawRemoteUrl = doc.fileUrl ?? doc.filePath;
        final hasRemoteUrl = rawRemoteUrl != null && rawRemoteUrl.isNotEmpty;
        final effectiveUrl =
            hasRemoteUrl ? ApiEndpoints.storageUrl(rawRemoteUrl) : '';
        final isImage = doc.isImage;

        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBar(
                title: Text(
                  doc.title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              Container(
                constraints:
                    const BoxConstraints(maxHeight: 360, maxWidth: 360),
                color: isImage ? Colors.black : const Color(0xFFF8FAFC),
                padding: isImage ? EdgeInsets.zero : const EdgeInsets.all(20),
                child: Center(
                  child: isImage
                      ? InteractiveViewer(
                          child: hasLocalFile
                              ? Image.file(
                                  File(doc.localFilePath!),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.broken_image,
                                    color: Colors.white54,
                                    size: 48,
                                  ),
                                )
                              : (effectiveUrl.isNotEmpty
                                  ? Image.network(
                                      effectiveUrl,
                                      fit: BoxFit.contain,
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) =>
                                          const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.broken_image,
                                            color: Colors.white54,
                                            size: 48,
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'Preview not available',
                                            style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    )
                                  : const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white54,
                                      size: 48,
                                    )),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.picture_as_pdf,
                                color: Color(0xFFDC2626),
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              doc.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: doc.status.toUpperCase() == 'VERIFIED'
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                doc.status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: doc.status.toUpperCase() == 'VERIFIED'
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFFD97706),
                                ),
                              ),
                            ),
                            if (effectiveUrl.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                effectiveUrl.split('/').last,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFieldRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppTextStyles.caption(color: const Color(0xFF5A5A5A))
                  .copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadedDocItem {
  final String title;
  final String? branchId;
  final String status;
  final String? fileUrl;
  final String? filePath;
  final String? localFilePath;

  const _UploadedDocItem({
    required this.title,
    this.branchId,
    this.status = 'UPLOADED',
    this.fileUrl,
    this.filePath,
    this.localFilePath,
  });

  bool get isPdf {
    final path = (fileUrl ?? filePath ?? localFilePath ?? '').toLowerCase();
    return path.endsWith('.pdf');
  }

  bool get isImage {
    final path = (fileUrl ?? filePath ?? localFilePath ?? '').toLowerCase();
    return path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png') ||
        path.endsWith('.webp');
  }
}
