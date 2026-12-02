import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/stepper_header.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class StaffAvailabilityScreen extends ConsumerStatefulWidget {
  const StaffAvailabilityScreen({super.key});

  @override
  ConsumerState<StaffAvailabilityScreen> createState() =>
      _StaffAvailabilityScreenState();
}

class _StaffAvailabilityScreenState
    extends ConsumerState<StaffAvailabilityScreen> {
  String? _activeBranchId;
  bool _isNavigating = false;
  final Set<String> _completedBranchKeys = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncServerBranches();
      final args = ModalRoute.of(context)?.settings.arguments;
      final String? initialCat = (args is Map && args['initialServiceCategory'] is String)
          ? args['initialServiceCategory'] as String
          : null;
      if (initialCat != null && initialCat.isNotEmpty && mounted) {
        ref.read(activeServiceTabProvider.notifier).state = initialCat;
      }
    });
  }

  Future<void> _syncServerBranches() async {
    try {
      final branches = await ref.read(branchRepositoryProvider).getBranches();
      if (branches.isNotEmpty && mounted) {
        ref.read(branchesProvider.notifier).syncServerBranches(branches);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _getCategoryTitle(String id) {
    switch (id) {
      case 'workshop':
        return 'Workshop';
      case 'towing':
        return 'Towing';
      case 'fuel':
        return 'Fuel Service';
      case 'taxi_service':
        return 'Taxi Service';
      case 'vehicle_care':
        return 'Vehicle Care';
      case 'doorstep_service':
        return 'Doorstep Service';
      default:
        return id.replaceAll('_', ' ').toUpperCase();
    }
  }

  Future<void> _onContinuePressed(BuildContext context) async {
    final subState = ref.read(staffAvailabilitySubmissionProvider);
    if (subState.isLoading || _isNavigating) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew = (args is Map && args['isAddNewService'] == true);
    final String? initialCat = (args is Map && args['initialServiceCategory'] is String)
        ? args['initialServiceCategory'] as String
        : null;

    final List<String> activeCategories;
    if (isAddNew && args is Map && args['selectedServiceCategories'] is List) {
      activeCategories = (args['selectedServiceCategories'] as List)
          .map<String>((e) => ServiceIdentifiers.normalize(e.toString()))
          .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
          .toList();
    } else {
      final selectedTypes = ref.read(selectedBusinessTypesProvider);
      activeCategories = selectedTypes
          .where((b) => b != 'mechanic' && b != 'driver')
          .map<String>((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toList();
    }
    if (activeCategories.isEmpty && initialCat != null && initialCat.isNotEmpty) {
      activeCategories.add(ServiceIdentifiers.normalize(initialCat));
    } else if (activeCategories.isEmpty) {
      activeCategories.add('workshop');
    }

    var branches = ref.read(branchesProvider);
    if (branches.any((b) => b.id == 'branch_1')) {
      try {
        final serverBranches = await ref.read(branchRepositoryProvider).getBranches();
        if (serverBranches.isNotEmpty) {
          ref.read(branchesProvider.notifier).syncServerBranches(serverBranches);
          branches = ref.read(branchesProvider);
        }
      } catch (_) {}
    }

    // Build aggregate request across active services and branches
    final request = ref
        .read(perServiceStaffProvider.notifier)
        .buildStaffAvailabilityRequest(
          activeCategories: activeCategories,
          allBranches: branches,
        );

    final response = await ref
        .read(staffAvailabilitySubmissionProvider.notifier)
        .submitStaffAvailability(request);

    if (!context.mounted) return;

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Staff & availability saved successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      ref.invalidate(onboardingCompleteDetailsProvider);
      ref.invalidate(dashboardResponseProvider);
      setState(() => _isNavigating = true);
      try {
        final isFromProfile = (args is Map && args['fromProfile'] == true);
        if (isFromProfile) {
          await ref
              .read(onboardingUpdateProvider.notifier)
              .updateOnboardingComplete(
                method: 'PATCH',
                branchId: _activeBranchId,
              );
          Navigator.of(context).pop();
        } else {
          if (activeCategories.isNotEmpty) {
            ref.read(activeServiceTabProvider.notifier).state =
                activeCategories.first;
          }
          await Navigator.of(context).pushNamed(
            AppRouter.documentVerification,
            arguments: <String, dynamic>{
              'isAddNewService': isAddNew,
              'initialServiceCategory': initialCat ??
                  (activeCategories.isNotEmpty ? activeCategories.first : null),
              'selectedServiceCategories': activeCategories,
              'initialBranchId': _activeBranchId,
            },
          );
        }
      } finally {
        if (mounted) setState(() => _isNavigating = false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Failed to save staff & availability. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew = (args is Map && args['isAddNewService'] == true);
    final String? initialCat = (args is Map && args['initialServiceCategory'] is String)
        ? args['initialServiceCategory'] as String
        : null;

    final List<String> activeCategories;
    if (isAddNew && args is Map && args['selectedServiceCategories'] is List) {
      activeCategories = (args['selectedServiceCategories'] as List)
          .map<String>((e) => ServiceIdentifiers.normalize(e.toString()))
          .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
          .toList();
    } else {
      final selectedTypes = ref.watch(selectedBusinessTypesProvider);
      activeCategories = selectedTypes
          .where((b) => b != 'mechanic' && b != 'driver')
          .map<String>((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toList();
    }
    if (activeCategories.isEmpty && initialCat != null && initialCat.isNotEmpty) {
      activeCategories.add(ServiceIdentifiers.normalize(initialCat));
    } else if (activeCategories.isEmpty) {
      activeCategories.add('workshop');
    }

    var activeCatId = ref.watch(activeServiceTabProvider);
    if (!activeCategories.contains(activeCatId)) {
      activeCatId = (initialCat != null && activeCategories.contains(initialCat))
          ? initialCat
          : activeCategories.first;
    }

    final int currentCatIndex = activeCategories.indexOf(activeCatId);
    final bool isLastCategory = currentCatIndex == (activeCategories.length - 1);
    final catTitle = _getCategoryTitle(activeCatId);

    final branches = ref.watch(branchesProvider);
    final offeringBranches = branches
        .where((b) => b.enabledServiceCategoryIds.contains(activeCatId))
        .toList();
    final targetBranches = offeringBranches;

    if (_activeBranchId == null ||
        !targetBranches.any((b) => b.id == _activeBranchId)) {
      _activeBranchId =
          targetBranches.isNotEmpty ? targetBranches.first.id : 'branch_1';
    }

    final activeBranch = targetBranches.firstWhere(
      (b) => b.id == _activeBranchId,
      orElse: () => targetBranches.isNotEmpty
          ? targetBranches.first
          : const BranchModel(id: 'branch_1', name: 'Main Branch'),
    );

    final int currentBranchIndex =
        targetBranches.indexWhere((b) => b.id == _activeBranchId);
    final bool isLastBranch = targetBranches.length <= 1 ||
        currentBranchIndex < 0 ||
        currentBranchIndex >= targetBranches.length - 1;

    final staffNotifier = ref.read(perServiceStaffProvider.notifier);
    final staffModel = staffNotifier.getStaff(activeCatId, catTitle,
        branchId: activeBranch.id);

    final completionMap = ref.watch(serviceCompletionMapProvider);
    final Map<String, bool> statusMap = {};
    for (final entry in completionMap.entries) {
      statusMap[entry.key] = entry.value.isStaffComplete;
    }

    final bool isFromProfile = (args is Map && args['fromProfile'] == true);

    return PopScope(
      canPop: !isFromProfile,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFD6E0FC),
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Top Header + 5-Step Stepper Bar
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFD6E0FC),
                      Color(0xFFF9F8FD),
                    ],
                  ),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppHeader(),
                    StepperHeader(currentStep: 4),
                    SizedBox(height: 4),
                  ],
                ),
              ),

              // Service Tabs Navigation Bar
              ServiceNavigationTabsBar(
                selectedCategoryIds: activeCategories.toSet(),
                activeCategoryId: activeCatId,
                completionStatusMap: statusMap,
                onTabSelected: (newCatId) {
                  ref.read(activeServiceTabProvider.notifier).state = newCatId;
                },
              ),

              // Main Content Form Body
              Container(
                color: AppColors.background,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$catTitle Staff & Fleet',
                      style: AppTextStyles.headingMedium(
                              color: AppColors.textPrimary)
                          .copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Configure dedicated team and equipment for $catTitle',
                      style: AppTextStyles.bodySmall(
                              color: AppColors.textSecondary)
                          .copyWith(
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // TOP BRANCH BADGES
                    if (targetBranches.length > 1) ...[
                      Text(
                        'Select Branch to Configure Staff & Availability:',
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int i = 0; i < targetBranches.length; i++) ...[
                              () {
                                final b = targetBranches[i];
                                final isSelected = _activeBranchId == b.id;
                                final isCompleted =
                                    _completedBranchKeys.contains('${b.id}:$activeCatId');
                                return GestureDetector(
                                  onTap: () {
                                    if (_activeBranchId != b.id) {
                                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please complete this branch and click Continue to proceed to the next branch.',
                                          ),
                                          backgroundColor: AppColors.primary,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : (isCompleted
                                              ? const Color(0xFFF0FDF4)
                                              : AppColors.surface),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : (isCompleted
                                                ? const Color(0xFF86EFAC)
                                                : AppColors.inputBorder),
                                        width: isSelected ? 1.4 : 1,
                                      ),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withAlpha(40),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isCompleted && !isSelected
                                              ? Icons.check_circle_rounded
                                              : (b.isPrimary
                                                  ? Icons.home_work_outlined
                                                  : Icons.storefront_outlined),
                                          size: 14,
                                          color: isSelected
                                              ? Colors.white
                                              : (isCompleted
                                                  ? const Color(0xFF16A34A)
                                                  : AppColors.textPrimary),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          b.name,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                              ? Colors.white
                                              : (isCompleted
                                                  ? const Color(0xFF16A34A)
                                                  : AppColors.textPrimary),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }(),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Staff Form Card (Displays only the selected branch's staff allocation)
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Primary Resource Role Counter
                          _buildStaffCounterRow(
                            key: ValueKey('${activeBranch.id}_primary_$activeCatId'),
                            context: context,
                            title: staffModel.primaryRole,
                            subtitle:
                                'Active ${staffModel.primaryRole.toLowerCase()} assigned to ${activeBranch.name}',
                            iconSvg: AppIcons.staffSvg,
                            fallbackIcon: Icons.people_outline_rounded,
                            count: staffModel.primaryCount,
                            onCountChanged: (val) => staffNotifier.updatePrimaryCount(
                                activeCatId, val,
                                branchId: activeBranch.id),
                            onIncrement: () => staffNotifier.updatePrimaryCount(
                                activeCatId, staffModel.primaryCount + 1,
                                branchId: activeBranch.id),
                            onDecrement: () => staffNotifier.updatePrimaryCount(
                                activeCatId, staffModel.primaryCount - 1,
                                branchId: activeBranch.id),
                          ),

                          const SizedBox(height: 16),
                          const Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 16),

                          // Secondary Resource Role Counter
                          _buildStaffCounterRow(
                            key: ValueKey('${activeBranch.id}_secondary_$activeCatId'),
                            context: context,
                            title: staffModel.secondaryRole,
                            subtitle:
                                'Supervisors & operators managing ${activeBranch.name}',
                            iconSvg: AppIcons.staffSvg,
                            fallbackIcon: Icons.supervisor_account_outlined,
                            count: staffModel.secondaryCount,
                            onCountChanged: (val) =>
                                staffNotifier.updateSecondaryCount(
                                    activeCatId, val,
                                    branchId: activeBranch.id),
                            onIncrement: () =>
                                staffNotifier.updateSecondaryCount(
                                    activeCatId, staffModel.secondaryCount + 1,
                                    branchId: activeBranch.id),
                            onDecrement: () =>
                                staffNotifier.updateSecondaryCount(
                                    activeCatId, staffModel.secondaryCount - 1,
                                    branchId: activeBranch.id),
                          ),

                          const SizedBox(height: 20),
                          const Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 16),

                          // 24x7 Availability Toggle
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: SvgPicture.asset(
                                  AppIcons.twentyFourSvg,
                                  width: 20,
                                  height: 20,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.access_time_filled,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '24x7 Emergency Service',
                                      style: AppTextStyles.bodyMedium(
                                              color: AppColors.textPrimary)
                                          .copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Provide round-the-clock assistance for $catTitle',
                                      style: AppTextStyles.bodySmall(
                                              color: AppColors.textSecondary)
                                          .copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                value: staffModel.is24x7Available,
                                activeTrackColor: AppColors.primary,
                                onChanged: (val) => staffNotifier
                                    .set24x7Available(activeCatId, val,
                                        branchId: activeBranch.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Bottom Action Buttons: BACK & NEXT / CONTINUE
                    () {
                      final subState =
                          ref.watch(staffAvailabilitySubmissionProvider);
                      final isSubmitting = subState.isLoading || _isNavigating;

                      final String buttonText;
                      if (isSubmitting) {
                        buttonText = 'SAVING...';
                      } else if (!isLastBranch) {
                        buttonText = 'CONTINUE & NEXT';
                      } else if (!isLastCategory) {
                        buttonText = 'NEXT SERVICE';
                      } else {
                        buttonText = 'CONTINUE';
                      }

                      return Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: isSubmitting
                                  ? null
                                  : () {
                                      final args = ModalRoute.of(context)?.settings.arguments;
                                      final bool isFromProfile = (args is Map && args['fromProfile'] == true);
                                      if (isFromProfile) {
                                        Navigator.of(context).pop();
                                        return;
                                      }
                                      if (currentBranchIndex > 0) {
                                        setState(() {
                                          _activeBranchId = targetBranches[
                                                  currentBranchIndex - 1]
                                              .id;
                                        });
                                        _scrollController.animateTo(0,
                                            duration: const Duration(
                                                milliseconds: 250),
                                            curve: Curves.easeOut);
                                      } else if (currentCatIndex > 0) {
                                        final prevCat = activeCategories[
                                            currentCatIndex - 1];
                                        ref
                                            .read(activeServiceTabProvider
                                                .notifier)
                                            .state = prevCat;
                                        final prevBranches = branches
                                            .where((b) =>
                                                b.enabledServiceCategoryIds
                                                    .contains(prevCat))
                                            .toList();
                                        if (prevBranches.isNotEmpty) {
                                          setState(() {
                                            _activeBranchId =
                                                prevBranches.last.id;
                                          });
                                        }
                                        _scrollController.animateTo(0,
                                            duration: const Duration(
                                                milliseconds: 250),
                                            curve: Curves.easeOut);
                                      } else {
                                        Navigator.of(context).pop();
                                      }
                                    },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: AppColors.primary, width: 1.2),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'BACK',
                                  style: AppTextStyles.headingSmall(
                                          color: AppColors.primary)
                                      .copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              text: buttonText,
                              height: 46,
                              borderRadius: 12,
                              isLoading: isSubmitting,
                              icon: const Icon(
                                AppIcons.arrowForward,
                                size: 18,
                                color: AppColors.textWhite,
                              ),
                              onPressed: isSubmitting
                                  ? null
                                  : () {
                                      // Validate current branch staff availability details before allowing progression
                                      if (staffModel.primaryCount < 1) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Please assign at least 1 ${staffModel.primaryRole.toLowerCase()} for ${activeBranch.name}.'),
                                            backgroundColor: AppColors.error,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                        return;
                                      }

                                      // Save current branch staff data explicitly
                                      staffNotifier.updatePrimaryCount(
                                        activeCatId,
                                        staffModel.primaryCount,
                                        branchId: activeBranch.id,
                                      );
                                      staffNotifier.updateSecondaryCount(
                                        activeCatId,
                                        staffModel.secondaryCount,
                                        branchId: activeBranch.id,
                                      );
                                      staffNotifier.set24x7Available(
                                        activeCatId,
                                        staffModel.is24x7Available,
                                        branchId: activeBranch.id,
                                      );

                                      setState(() {
                                        _completedBranchKeys.add(
                                            '${activeBranch.id}:$activeCatId');
                                      });

                                      if (!isLastBranch &&
                                          currentBranchIndex >= 0) {
                                        // Advance to next eligible branch
                                        final nextBranch = targetBranches[
                                            currentBranchIndex + 1];
                                        setState(() {
                                          _activeBranchId = nextBranch.id;
                                        });
                                        _scrollController.animateTo(0,
                                            duration: const Duration(
                                                milliseconds: 250),
                                            curve: Curves.easeOut);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Switched to ${nextBranch.name}'),
                                            duration: const Duration(
                                                milliseconds: 900),
                                            backgroundColor: AppColors.primary,
                                          ),
                                        );
                                      } else if (!isLastCategory) {
                                        // Advance to next category
                                        final nextCat = activeCategories[
                                            currentCatIndex + 1];
                                        ref
                                            .read(activeServiceTabProvider
                                                .notifier)
                                            .state = nextCat;
                                        final nextBranches = branches
                                            .where((b) =>
                                                b.enabledServiceCategoryIds
                                                    .contains(nextCat))
                                            .toList();
                                        if (nextBranches.isNotEmpty) {
                                          setState(() {
                                            _activeBranchId =
                                                nextBranches.first.id;
                                          });
                                        }
                                        _scrollController.animateTo(0,
                                            duration: const Duration(
                                                milliseconds: 250),
                                            curve: Curves.easeOut);
                                      } else {
                                        // Last branch on last category: proceed to document verification
                                        _onContinuePressed(context);
                                      }
                                    },
                            ),
                          ),
                        ],
                      );
                    }(),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildStaffCounterRow({
    Key? key,
    required BuildContext context,
    required String title,
    required String subtitle,
    required String iconSvg,
    required IconData fallbackIcon,
    required int count,
    required ValueChanged<int> onCountChanged,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    return Row(
      key: key,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SvgPicture.asset(
            iconSvg,
            width: 20,
            height: 20,
            errorBuilder: (context, error, stackTrace) => Icon(
              fallbackIcon,
              size: 20,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall(color: AppColors.textSecondary)
                    .copyWith(
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        _EditableStaffCounter(
          count: count,
          onCountChanged: onCountChanged,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
        ),
      ],
    );
  }
}

class _EditableStaffCounter extends StatefulWidget {
  const _EditableStaffCounter({
    required this.count,
    required this.onCountChanged,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int count;
  final ValueChanged<int> onCountChanged;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  State<_EditableStaffCounter> createState() => _EditableStaffCounterState();
}

class _EditableStaffCounterState extends State<_EditableStaffCounter> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.count.toString());
  }

  @override
  void didUpdateWidget(covariant _EditableStaffCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      final currentParsed = int.tryParse(_controller.text);
      if (currentParsed != widget.count) {
        _controller.text = widget.count.toString();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            if (widget.count > 0) {
              widget.onDecrement();
            }
          },
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: const Icon(Icons.remove, size: 16, color: AppColors.primary),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 50,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.inputBorder),
          ),
          child: TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            textAlign: TextAlign.center,
            style: AppTextStyles.headingSmall(color: AppColors.textPrimary).copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              border: InputBorder.none,
            ),
            onChanged: (text) {
              final val = int.tryParse(text) ?? 0;
              final clean = val < 0 ? 0 : val;
              widget.onCountChanged(clean);
            },
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: widget.onIncrement,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.add, size: 16, color: AppColors.textWhite),
          ),
        ),
      ],
    );
  }
}
