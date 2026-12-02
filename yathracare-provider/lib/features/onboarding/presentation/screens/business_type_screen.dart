import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_partner_banner.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_type_grid.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/stepper_header.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class BusinessTypeScreen extends ConsumerStatefulWidget {
  const BusinessTypeScreen({super.key});

  @override
  ConsumerState<BusinessTypeScreen> createState() => _BusinessTypeScreenState();
}

class _BusinessTypeScreenState extends ConsumerState<BusinessTypeScreen> {
  bool _isNavigating = false;

  bool _checkIsAddNew() {
    final args = ModalRoute.of(context)?.settings.arguments;
    return (args is Map && args['isAddNewService'] == true) || _isExistingProvider();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final bool isAddNew = _checkIsAddNew();
      if (!isAddNew) {
        _prefillExistingBusinessTypes();
      } else {
        // In Add New Service mode, start with empty selection so previously added services are not preselected
        ref.read(selectedBusinessTypesProvider.notifier).state = const {};
      }
      try {
        final res = await ref.read(onboardingCompleteDetailsProvider.future);
        if (mounted && res.data != null) {
          if (!isAddNew) {
            _prefillExistingBusinessTypes();
          } else {
            setState(() {});
          }
        }
      } catch (_) {}
    });
  }

  bool _isExistingProvider() {
    final authProvider = ref.read(authNotifierProvider).provider;
    if (authProvider != null &&
        (authProvider.status == 'UNDER_REVIEW' ||
            authProvider.status == 'ACTIVE' ||
            authProvider.status == 'APPROVED')) {
      return true;
    }
    final completeData = ref.read(onboardingCompleteDetailsProvider).value?.data;
    if (completeData?.provider != null &&
        (completeData!.provider!.status == 'UNDER_REVIEW' ||
            completeData.provider!.status == 'ACTIVE' ||
            completeData.provider!.status == 'APPROVED')) {
      return true;
    }
    final dashServices = ref.read(dashboardServicesProvider).value;
    if (dashServices != null && dashServices.isNotEmpty) {
      return true;
    }
    return false;
  }

  Set<String> _getExistingSubmittedTypes({List<BusinessTypeModel>? allItems}) {
    final submittedSet = <String>{};

    // 1. Authoritative registered categories from Dashboard (GET /api/provider/dashboard)
    final Set<String> dashboardRegisteredSet = {};
    final dashServices =
        ref.watch(dashboardServicesProvider).value ?? const <ServiceItemModel>[];
    for (final item in dashServices) {
      final slug = item.categorySlug.isNotEmpty
          ? ServiceIdentifiers.normalize(item.categorySlug)
          : ServiceIdentifiers.normalize(item.category);
      if (slug.isEmpty || slug == 'mechanic' || slug == 'driver') continue;

      if (item.isPartiallyFilled) continue;

      final badge = item.statusBadge?.trim().toUpperCase() ?? '';
      if (badge == 'REJECTED' ||
          badge == 'DECLINED' ||
          badge == 'DRAFT' ||
          badge == 'PARTIAL' ||
          badge == 'PARTIALLY_FILLED' ||
          badge == 'PARTIALLY FILLED' ||
          badge == 'INCOMPLETE') {
        continue;
      }
      dashboardRegisteredSet.add(slug);
    }

    // 2. Authoritative registered categories from Complete Onboarding (GET /api/onboarding/complete)
    // Synchronized by backend formatFullOnboardingData to strictly contain active registered categories.
    final Set<String> providerRegisteredSet = {};
    final completeData = ref.watch(onboardingCompleteDetailsProvider).value?.data;
    if (completeData != null) {
      // 2a. Explicit registered_business_types from backend payload
      for (final item in completeData.registeredBusinessTypes) {
        if (!item.isRegistered) continue;
        final norm = ServiceIdentifiers.normalize(item.categoryId);
        if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
          providerRegisteredSet.add(norm);
        }
      }
      // Backward-compatible string array fallback
      if (providerRegisteredSet.isEmpty && completeData.submittedBusinessTypes.isNotEmpty) {
        for (final t in completeData.submittedBusinessTypes) {
          final norm = ServiceIdentifiers.normalize(t);
          if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
            providerRegisteredSet.add(norm);
          }
        }
      }
      // 2b. Registered services list if present (excluding draft / partial services)
      if (completeData.services.isNotEmpty) {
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
              providerRegisteredSet.add(norm);
            }
          }
        }
      }
      // 2c. Registered categories from business details (handles services without service catalog list)
      for (final detail in completeData.businessDetails.values) {
        if (detail.isConfigured) {
          final norm = ServiceIdentifiers.normalize(detail.categoryId);
          if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
            providerRegisteredSet.add(norm);
          }
        }
      }
    }

    // Combine authoritative backend registration contracts
    final authoritativeRegistered = {...dashboardRegisteredSet, ...providerRegisteredSet};

    // 3. Inspect active branches for diagnostic checking
    final activeBranches = ref.watch(branchesProvider).where((b) => !b.isDraft).toList();
    final Set<String> branchEnabledSet = {};
    for (final b in activeBranches) {
      for (final cat in b.enabledServiceCategoryIds) {
        final norm = ServiceIdentifiers.normalize(cat);
        if (norm.isNotEmpty) branchEnabledSet.add(norm);
      }
    }
    if (completeData != null) {
      for (final b in completeData.branches) {
        if (!b.isDraft) {
          for (final cat in b.enabledServiceCategoryIds) {
            final norm = ServiceIdentifiers.normalize(cat);
            if (norm.isNotEmpty) branchEnabledSet.add(norm);
          }
        }
      }
    }

    // As per Constraint 3: Branch enablement alone MUST NOT be used as proof of registration
    // unless confirmed by the backend contract (authoritativeRegistered).
    // Historical branch toggles or draft business details without registration are ignored.
    if (authoritativeRegistered.isNotEmpty) {
      submittedSet.addAll(authoritativeRegistered);
    }

    // 4. Exclude categories currently selected/being configured in unsubmitted Add Service flow
    final unsubmitted = ref.watch(unsubmittedCategoriesProvider);
    submittedSet.removeAll(unsubmitted);

    // 5. Diagnostic logging for all categories
    final catalog = allItems?.map((e) => e.id).toSet() ?? ServiceIdentifiers.allServices.toSet();
    for (final catId in catalog) {
      final norm = ServiceIdentifiers.normalize(catId);
      final isProvReg = providerRegisteredSet.contains(norm);
      final isDashReg = dashboardRegisteredSet.contains(norm);
      final isBranchEn = branchEnabledSet.contains(norm);
      final isSelectedInFlow = unsubmitted.contains(norm) ||
          ref.read(selectedBusinessTypesProvider).contains(norm);
      final isAdded = submittedSet.contains(norm);
      final isSubmitted = isAdded;

      String reason;
      if (isAdded) {
        reason = 'Registered service confirmed by backend contract (dashboard / complete API)';
      } else if (isSelectedInFlow) {
        reason = 'Category currently being configured in Add Service flow; not yet submitted for approval';
      } else if (norm == 'mechanic' || norm == 'driver') {
        reason = 'Individual registration required; cannot be bundled with standard provider business';
      } else if (isBranchEn) {
        reason = 'Branch enablement exists but category is not confirmed by backend registration contract; ignored';
      } else {
        reason = 'Unregistered master category available for selection';
      }

      debugPrint(
        '[BUSINESS_TYPE_ADDED_CHECK]\n'
        'category_id=$norm\n'
        'provider_registered=$isProvReg\n'
        'branch_enabled=$isBranchEn\n'
        'dashboard_registered=$isDashReg\n'
        'cached_existing=false\n'
        'selected_in_current_flow=$isSelectedInFlow\n'
        'submitted=$isSubmitted\n'
        'final_is_added=$isAdded\n'
        'reason=$reason',
      );
    }

    return submittedSet;
  }

  String _getServiceApprovalStatus(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    final existing = _getExistingSubmittedTypes();
    if (!existing.contains(norm)) return '';

    final dashServices =
        ref.watch(dashboardServicesProvider).value ?? const <ServiceItemModel>[];
    for (final item in dashServices) {
      final slug = item.categorySlug.isNotEmpty
          ? ServiceIdentifiers.normalize(item.categorySlug)
          : ServiceIdentifiers.normalize(item.category);
      if (slug == norm) {
        if (item.isApproved ||
            item.statusBadge?.toUpperCase() == 'ACTIVE' ||
            item.statusBadge?.toUpperCase() == 'AVAILABLE' ||
            item.statusBadge?.toUpperCase() == 'APPROVED') {
          return 'APPROVED';
        }
        if (item.isPartiallyFilled ||
            item.statusBadge?.toUpperCase() == 'DRAFT' ||
            item.statusBadge?.toUpperCase() == 'PARTIALLY FILLED') {
          return 'DRAFT';
        }
        return 'PENDING';
      }
    }
    return 'PENDING';
  }

  void _prefillExistingBusinessTypes() {
    // When adding a new service, do NOT preselect existing categories
    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew =
        (args is Map && args['isAddNewService'] == true) || _isExistingProvider();
    if (isAddNew) {
      ref.read(selectedBusinessTypesProvider.notifier).state = const <String>{};
      return;
    }

    final existingSet =
        Set<String>.from(ref.read(selectedBusinessTypesProvider));
    existingSet.addAll(_getExistingSubmittedTypes());
    final completeData = ref.read(onboardingCompleteDetailsProvider).value?.data;
    if (completeData != null && completeData.businessTypes.isNotEmpty) {
      for (final bt in completeData.businessTypes) {
        final norm = ServiceIdentifiers.normalize(bt);
        if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
          existingSet.add(norm);
        }
      }
    }

    if (existingSet.isNotEmpty) {
      ref.read(selectedBusinessTypesProvider.notifier).state = existingSet;
      reconcileSelectedBusinessTypes(ref, existingSet);
    }
  }

  Future<void> _proceedWithServices(Set<String> categoryIds) async {
    if (_isNavigating) return;
    final normalizedIds = categoryIds
        .map((c) => ServiceIdentifiers.normalize(c))
        .where((c) => c.isNotEmpty)
        .toSet();
    if (normalizedIds.isEmpty) return;

    setState(() => _isNavigating = true);

    try {
      ref.read(selectedBusinessTypesProvider.notifier).state = normalizedIds;
      ref.read(activeServiceTabProvider.notifier).state = normalizedIds.first;
      ref.read(unsubmittedCategoriesProvider.notifier).state = {
        ...ref.read(unsubmittedCategoriesProvider),
        ...normalizedIds,
      };

      if (normalizedIds.contains('mechanic')) {
        await Navigator.of(context).pushNamed(AppRouter.mechanicPersonalInfo);
        return;
      }

      if (normalizedIds.contains('driver')) {
        await Navigator.of(context).pushNamed(AppRouter.driverPersonalInfo);
        return;
      }

      final branches = ref.read(branchesProvider);
      final activeBranch = branches.firstWhere(
        (b) => b.isPrimary,
        orElse: () => branches.isNotEmpty
            ? branches.first
            : const BranchModel(id: 'branch_1', name: 'Main Branch'),
      );
      final updatedBranches = branches.map((b) {
        if (b.id == activeBranch.id || b.isPrimary || branches.length == 1) {
          final newCategories = Set<String>.from(b.enabledServiceCategoryIds)
            ..addAll(normalizedIds);
          return b.copyWith(enabledServiceCategoryIds: newCategories);
        }
        return b;
      }).toList();
      ref.read(branchesProvider.notifier).setBranches(updatedBranches);

      try {
        final existingSubmitted = _getExistingSubmittedTypes();
        final allTypes = {...existingSubmitted, ...normalizedIds}.toList();
        await ref
            .read(selectBusinessTypeNotifierProvider.notifier)
            .selectBusinessTypes(allTypes);
      } catch (e) {
        debugPrint('⚠️ [BusinessTypeScreen] selectBusinessTypes error: $e');
      }

      if (!mounted) return;

      await Navigator.of(context).pushNamed(
        AppRouter.businessDetails,
        arguments: <String, dynamic>{
          'isAddNewService': true,
          'initialServiceCategory': normalizedIds.first,
          'selectedServiceCategories': normalizedIds.toList(),
          'initialBranchId': activeBranch.id,
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    }
  }

  Future<void> _onContinuePressed(Set<String> selectedIds) async {
    if (_isNavigating) return;
    if (selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one business type to proceed'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_checkIsAddNew()) {
      await _proceedWithServices(selectedIds);
      return;
    }

    setState(() => _isNavigating = true);

    try {
      final notifier = ref.read(selectBusinessTypeNotifierProvider.notifier);
      final isSubmitted =
          await notifier.selectBusinessTypes(selectedIds.toList());

      if (!mounted) return;

      if (isSubmitted) {
        final state = ref.read(selectBusinessTypeNotifierProvider);
        if (state.successMessage != null && state.successMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.success,
            ),
          );
        }

        if (selectedIds.contains('mechanic')) {
          await Navigator.of(context).pushNamed(AppRouter.mechanicPersonalInfo);
          return;
        }

        if (selectedIds.contains('driver')) {
          await Navigator.of(context).pushNamed(AppRouter.driverPersonalInfo);
          return;
        }

        final activeCats = selectedIds
            .where((id) => id != 'mechanic' && id != 'driver')
            .toList();
        if (activeCats.isNotEmpty) {
          ref.read(activeServiceTabProvider.notifier).state = activeCats.first;
          ref.read(unsubmittedCategoriesProvider.notifier).state = {
            ...ref.read(unsubmittedCategoriesProvider),
            ...activeCats.map((c) => ServiceIdentifiers.normalize(c)),
          };
        }

        final branches = ref.read(branchesProvider);
        final activeBranch = branches.firstWhere(
          (b) => b.isPrimary,
          orElse: () => branches.isNotEmpty
              ? branches.first
              : const BranchModel(id: 'branch_1', name: 'Main Branch'),
        );

        await Navigator.of(context).pushNamed(
          AppRouter.businessDetails,
          arguments: <String, dynamic>{
            'isAddNewService': false,
            'initialServiceCategory':
                activeCats.isNotEmpty ? activeCats.first : null,
            'selectedServiceCategories': activeCats,
            'initialBranchId': activeBranch.id,
          },
        );
      } else {
        final state = ref.read(selectBusinessTypeNotifierProvider);
        final errorMsg = state.errorMessage ??
            'Failed to select business type. Please try again.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final businessTypesAsync = ref.watch(businessTypesProvider);
    final selectedIds = ref.watch(selectedBusinessTypesProvider);
    final selectState = ref.watch(selectBusinessTypeNotifierProvider);

    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew =
        (args is Map && args['isAddNewService'] == true) || _isExistingProvider();
    final disabledIds =
        isAddNew ? _getExistingSubmittedTypes(allItems: businessTypesAsync.value) : const <String>{};

    return Scaffold(
      backgroundColor: const Color(0xFFD6E0FC),
      body: SafeArea(
        top: true,
        bottom: false,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFD6E0FC),
                Color(0xFFF9F8FD),
                Color(0xFFFFFFFF),
              ],
              stops: [0.0, 0.4, 1.0],
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top App Header + 5-Step Stepper Bar (Non-fixed, scrolls with page)
                AppHeader(
                  showBackButton: true,
                  onBackPressed: () {
                    if (_isNavigating) return;
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacementNamed(AppRouter.login);
                    }
                  },
                ),
                const StepperHeader(currentStep: 1),

                // Hero Partner Banner with Edge-to-Edge Hero Image
                const BusinessPartnerBanner(),

                const SizedBox(height: 12),

                // Business Selection Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isAddNew
                                  ? 'Add New Service: Select Business Type'
                                  : 'What best describes your business?',
                              style: AppTextStyles.headingSmall(
                                      color: AppColors.textPrimary)
                                  .copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (selectedIds.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${selectedIds.length} Selected',
                                style: const TextStyle(
                                  color: AppColors.textWhite,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isAddNew
                            ? 'Select the new service category or categories you want to add to your registered business. Previously configured services cannot be added again.'
                            : 'You can select multiple business types (Note: Mechanic and Driver have individual registration and cannot be combined with other businesses)',
                        style: AppTextStyles.bodySmall(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontSize: 10,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Business Cards Grid View
                      businessTypesAsync.when(
                        data: (items) {
                          if (items.isEmpty) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Center(
                                child: Text(
                                  'No business categories available.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium(
                                      color: AppColors.textSecondary),
                                ),
                              ),
                            );
                          }
                          return BusinessTypeGrid(
                            items: items,
                            selectedIds: selectedIds,
                            disabledIds: disabledIds,
                            onDisabledTap: (id) {
                              final title = items
                                      .where((it) => it.id == id)
                                      .map((it) => it.title)
                                      .firstOrNull ??
                                  ServiceIdentifiers.getDisplayName(id);
                              final status = _getServiceApprovalStatus(id);
                              final message = status == 'APPROVED'
                                  ? '$title is already approved and active.'
                                  : '$title has been submitted and is awaiting approval.';
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(message),
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: const Color(0xFF475569),
                                ),
                              );
                            },
                            onToggle: (id) async {
                              if (disabledIds.contains(id)) return;
                              final currentSet = Set<String>.from(
                                ref.read(selectedBusinessTypesProvider),
                              );
                              if (id == 'mechanic' || id == 'driver') {
                                if (currentSet.contains(id)) {
                                  currentSet.remove(id);
                                } else {
                                  currentSet.clear();
                                  currentSet.add(id);
                                }
                              } else {
                                currentSet.remove('mechanic');
                                currentSet.remove('driver');
                                if (currentSet.contains(id)) {
                                  currentSet.remove(id);
                                } else {
                                  currentSet.add(id);
                                }
                              }
                              ref
                                  .read(selectedBusinessTypesProvider.notifier)
                                  .state = currentSet;
                              if (!isAddNew) {
                                reconcileSelectedBusinessTypes(ref, currentSet);
                              }
                            },
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.all(30),
                          child: Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primary),
                          ),
                        ),
                        error: (err, stack) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  err
                                      .toString()
                                      .replaceFirst('Exception: ', ''),
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium(
                                      color: AppColors.error),
                                ),
                                const SizedBox(height: 6),
                                TextButton.icon(
                                  onPressed: () =>
                                      ref.refresh(businessTypesProvider),
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      if (selectedIds.contains('mechanic') ||
                          selectedIds.contains('driver')) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF5FD),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFC7DCFF)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline,
                                  size: 14, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  selectedIds.contains('driver')
                                      ? 'Driver is an individual role with specialized onboarding and cannot be combined with other businesses.'
                                      : 'Mechanic is an individual role with specialized onboarding and cannot be combined with other businesses.',
                                  style: AppTextStyles.caption(
                                          color: AppColors.primary)
                                      .copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 14),

                      // Dashboard Notice Info Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.infoBannerBackground,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.badgeBorder.withAlpha(100),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              AppIcons.info,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'You can add more business types and update your business details anytime from your dashboard',
                                style: AppTextStyles.bodySmall(
                                        color: AppColors.infoBannerText)
                                    .copyWith(
                                  fontSize: 9.5,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Extra spacing so content is not obscured by fixed bottom bar
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // Fixed / Sticky Bottom Action Bar
      bottomNavigationBar: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 12,
                offset: Offset(0, -3),
              ),
            ],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border.all(color: AppColors.border.withAlpha(100)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Dynamic Selected Services Count Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: selectedIds.isNotEmpty
                          ? AppColors.primary.withAlpha(25)
                          : Colors.grey.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      selectedIds.isNotEmpty
                          ? Icons.check_circle
                          : Icons.touch_app_outlined,
                      size: 16,
                      color: selectedIds.isNotEmpty
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    selectedIds.isEmpty
                        ? 'Select at least 1 service'
                        : '${selectedIds.length} ${selectedIds.length == 1 ? "Service" : "Services"} Selected',
                    style: AppTextStyles.headingSmall(
                      color: selectedIds.isNotEmpty
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ).copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Fixed Sticky Continue Button
              AppButton(
                text: 'CONTINUE',
                height: 48,
                borderRadius: 12,
                isLoading: selectState.isLoading || _isNavigating,
                icon: Icon(
                  AppIcons.arrowForward,
                  size: 18,
                  color: selectedIds.isNotEmpty
                      ? AppColors.textWhite
                      : AppColors.textWhite.withAlpha(150),
                ),
                onPressed: (selectState.isLoading || _isNavigating)
                    ? null
                    : () => _onContinuePressed(selectedIds),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
