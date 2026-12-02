import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/business_availability_callout.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/dashboard_greeting_card.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/dashboard_stat_card.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/provider_bottom_nav_bar.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/branch_card_item.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/reviews_view.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_approval_banner.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_card_item.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_rewards_card.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/verification_pending_dialog.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_override.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class ProviderDashboardScreen extends ConsumerStatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  ConsumerState<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState
    extends ConsumerState<ProviderDashboardScreen> {
  bool _showAvailabilityCallout = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final currentServices = ref.read(dashboardServicesProvider);
      if (currentServices is! AsyncLoading &&
          (currentServices.valueOrNull == null || currentServices.valueOrNull!.isEmpty)) {
        ref.read(dashboardServicesProvider.notifier).loadServices();
      }
      final should = await BusinessAvailabilityCallout.shouldShow();
      final isOnline = ref.read(providerOnlineStatusProvider);
      if (should && !isOnline && mounted) {
        setState(() => _showAvailabilityCallout = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(providerOnlineStatusProvider, (previous, next) {
      if (next && _showAvailabilityCallout) {
        setState(() => _showAvailabilityCallout = false);
      }
    });

    final selectedTab = ref.watch(dashboardBottomNavIndexProvider);
    final hasApprovedServices = ref.watch(hasApprovedServicesProvider);
    final servicesAsync = ref.watch(dashboardServicesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: _buildDrawer(context),
      body: SafeArea(
        top: true,
        bottom: false,
        child: Stack(
          children: [
            // Main Screen Body
            Column(
              children: [
                // Top Global Header
                const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: DashboardHeader(),
                ),

                // Tab Content: 0 -> Dashboard, 1 -> Reviews, 2 -> Profile
                Expanded(
                  child: selectedTab == 1
                      ? const ReviewsView()
                      : selectedTab == 2
                          ? _buildProfilePlaceholder(context)
                          : _buildDashboardBody(context),
                ),
              ],
            ),

            // Small dialogue box on the top near the toggle button next to notification bell
            if (_showAvailabilityCallout)
              Positioned(
                top: 50,
                right: 14,
                child: BusinessAvailabilityCallout(
                  onDismiss: () =>
                      setState(() => _showAvailabilityCallout = false),
                  onTurnOnNow: () {
                    ref.read(providerOnlineStatusProvider.notifier).state =
                        true;
                    setState(() => _showAvailabilityCallout = false);
                  },
                ),
              ),

            // Screenshot 2 Requirement: Verification Pending Dialog Overlay
            // Shown when NO services are approved and dashboard is NOT in an error/offline state
            if (!hasApprovedServices && !servicesAsync.hasError)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
                  child: Container(
                    color: Colors.black.withAlpha(90),
                    alignment: Alignment.center,
                    child: VerificationPendingDialog(
                      onDismiss: () {
                        ref.read(simulatedAdminApprovalProvider.notifier).state = true;
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: ProviderBottomNavBar(
        selectedIndex: selectedTab,
        onTabSelected: (index) {
          if (index == 2) {
            // Navigate to Provider Profile / Configuration review
            Navigator.of(context).pushNamed(AppRouter.providerProfile);
          } else {
            ref.read(dashboardBottomNavIndexProvider.notifier).state = index;
          }
        },
        onSosPressed: () => Navigator.of(context).pushNamed(AppRouter.sos),
      ),
    );
  }

  Widget _buildDashboardBody(BuildContext context) {
    final summary = ref.watch(dashboardSummaryProvider);
    final activeFilter = ref.watch(serviceFilterTabProvider);
    final services = ref.watch(filteredServicesProvider);
    final servicesAsync = ref.watch(dashboardServicesProvider);
    final dashboardResponse = ref.watch(dashboardResponseProvider);

    final groupedServices = ref.watch(groupedServicesProvider);
    final totalCount = groupedServices.isNotEmpty
        ? groupedServices.length
        : summary.totalServices;
    final activeCount = groupedServices.isNotEmpty
        ? groupedServices.where((s) => s.isApproved).length
        : summary.activeServices;
    final pendingCount = groupedServices.isNotEmpty
        ? groupedServices
            .where((s) =>
                !s.isApproved &&
                !s.isPartiallyFilled &&
                (s.statusBadge?.toLowerCase() == 'pending' ||
                    s.statusBadge?.toLowerCase() == 'under review'))
            .length
        : summary.pendingApproval;
    final partiallyFilledCount =
        groupedServices.where((s) => s.isPartiallyFilled).length;

    final alert = dashboardResponse?.data?.approvalAlert;
    final pendingBannerCount = pendingCount;
    final showBanner = alert?.show ?? (pendingBannerCount > 0);

    // Dedicated full-page error view with Retry when no records exist and request fails
    if (servicesAsync.hasError && services.isEmpty) {
      final isOffline = NetworkErrorHandler.isNoInternetError(servicesAsync.error);
      final errorMsg = NetworkErrorHandler.extractErrorMessage(servicesAsync.error);
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 36.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isOffline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                size: 56,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                isOffline ? 'Connection Error' : 'Failed to load services',
                style: AppTextStyles.headingMedium(color: AppColors.textPrimary)
                    .copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                errorMsg,
                style: AppTextStyles.bodyMedium(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(dashboardServicesProvider.notifier)
                      .loadServices(forceRefresh: true);
                },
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
      );
    }

    final networkError = ref.watch(dashboardNetworkErrorProvider);

    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(dashboardServicesProvider.notifier)
            .loadServices(forceRefresh: true);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Small non-destructive offline warning banner when previously loaded data exists
            if (networkError != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        color: AppColors.error, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        networkError,
                        style: AppTextStyles.caption(
                                color: AppColors.textPrimary)
                            .copyWith(
                                fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        ref
                            .read(dashboardServicesProvider.notifier)
                            .loadServices(forceRefresh: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('Retry',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

            // Greeting Banner
            DashboardGreetingCard(providerName: summary.providerName),
            const SizedBox(height: 12),

          // 2x2 Stats Grid
          Row(
            children: [
              Expanded(
                child: DashboardStatCard(
                  title: 'Total Services',
                  value: '$totalCount',
                  icon: Icons.storefront_rounded,
                  iconBgColor: const Color(0xFF0F74F5),
                  gradientStart: AppColors.statTotalServicesStart,
                  gradientEnd: AppColors.statTotalServicesEnd,
                  borderColor: AppColors.statTotalServicesBorder,
                  onTap: () =>
                      ref.read(serviceFilterTabProvider.notifier).state = 'all',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardStatCard(
                  title: 'Active Services',
                  value: '$activeCount',
                  icon: Icons.check_rounded,
                  iconBgColor: const Color(0xFF10B981),
                  gradientStart: AppColors.statActiveServicesStart,
                  gradientEnd: AppColors.statActiveServicesEnd,
                  borderColor: AppColors.statActiveServicesBorder,
                  onTap: () => ref
                      .read(serviceFilterTabProvider.notifier)
                      .state = 'active',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DashboardStatCard(
                  title: 'Pending Approval',
                  value: '$pendingCount',
                  icon: Icons.access_time_rounded,
                  iconBgColor: const Color(0xFFF59E0B),
                  gradientStart: AppColors.statPendingStart,
                  gradientEnd: AppColors.statPendingEnd,
                  borderColor: AppColors.statPendingBorder,
                  onTap: () => ref
                      .read(serviceFilterTabProvider.notifier)
                      .state = 'pending',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardStatCard(
                  title: 'Avg. Rating',
                  value: summary.averageRating.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  iconBgColor: const Color(0xFF6366F1),
                  gradientStart: AppColors.statRatingStart,
                  gradientEnd: AppColors.statRatingEnd,
                  borderColor: AppColors.statRatingBorder,
                  onTap: () => ref
                      .read(dashboardBottomNavIndexProvider.notifier)
                      .state = 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Service Rewards Card
          ServiceRewardsCard(
            currentRating: summary.averageRating,
            targetRating: summary.targetRating,
            monthlyReward: summary.monthlyReward,
            yearlyReward: summary.yearlyReward,
            onTap: () =>
                ref.read(dashboardBottomNavIndexProvider.notifier).state = 1,
          ),
          const SizedBox(height: 12),

          // Approval Pending Alert Banner (when pending count > 0)
          if (showBanner && pendingBannerCount > 0) ...[
            ServiceApprovalBanner(
              pendingCount: pendingBannerCount,
              onTap: () =>
                  ref.read(serviceFilterTabProvider.notifier).state = 'pending',
            ),
            const SizedBox(height: 14),
          ],

          // Your Services Section Header + "+ Add New Service" Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Your Services ($totalCount)',
                style: AppTextStyles.headingMedium(
                        color: AppColors.textHeadingBlue)
                    .copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),

              // Requirement: "on clicking the add service the business type page should be shown ."
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    AppRouter.businessType,
                    arguments: const {'isAddNewService': true},
                  );
                },
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: Text(
                  'Add New Service',
                  style: AppTextStyles.caption(color: Colors.white).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F74F5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  elevation: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Filter Chips Row (All, Active, Pending, and Partially Filled if any)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'All($totalCount)',
                  isSelected: activeFilter == 'all',
                  onTap: () =>
                      ref.read(serviceFilterTabProvider.notifier).state = 'all',
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Active($activeCount)',
                  isSelected: activeFilter == 'active',
                  onTap: () =>
                      ref.read(serviceFilterTabProvider.notifier).state =
                          'active',
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Pending($pendingCount)',
                  isSelected: activeFilter == 'pending',
                  onTap: () =>
                      ref.read(serviceFilterTabProvider.notifier).state =
                          'pending',
                ),
                if (partiallyFilledCount > 0) ...[
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Partially Filled($partiallyFilledCount)',
                    isSelected: activeFilter == 'partially_filled',
                    onTap: () => ref
                        .read(serviceFilterTabProvider.notifier)
                        .state = 'partially_filled',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Informative banner for partially filled services
          if (partiallyFilledCount > 0 && activeFilter != 'active' && activeFilter != 'pending') ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFDBA74)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_note_rounded,
                      size: 20, color: Color(0xFFEA580C)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$partiallyFilledCount service${partiallyFilledCount > 1 ? 's are' : ' is'} partially filled. Edit and continue filling for approval.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFC2410C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Services List
          servicesAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, stack) {
              final isOffline = NetworkErrorHandler.isNoInternetError(err);
              final errorMsg = NetworkErrorHandler.extractErrorMessage(err);
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOffline
                            ? Icons.wifi_off_rounded
                            : Icons.error_outline_rounded,
                        size: 40,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        errorMsg,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium(color: AppColors.error),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          ref
                              .read(dashboardServicesProvider.notifier)
                              .loadServices(forceRefresh: true);
                        },
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            data: (_) {
              if (services.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: 36.0, horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.inbox_outlined,
                          size: 36, color: AppColors.textHint),
                      const SizedBox(height: 8),
                      Text(
                        'No services found under "$activeFilter"',
                        style: AppTextStyles.bodyMedium(
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: services.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final service = services[index];
                  return ServiceCardItem(
                    service: service,
                    onTap: () {
                      if (service.isPartiallyFilled) {
                        Navigator.of(context).pushNamed(
                          AppRouter.businessDetails,
                          arguments: <String, dynamic>{
                            'fromProfile': true,
                            'fromDashboard': true,
                            'initialServiceCategory':
                                service.categorySlug.isNotEmpty
                                    ? service.categorySlug
                                    : service.category.toLowerCase(),
                            'initialBranchId': service.branchId,
                          },
                        );
                      } else {
                        Navigator.of(context).pushNamed(
                          AppRouter.serviceDetails,
                          arguments: <String, dynamic>{
                            'serviceId': service.id,
                            'categoryId': service.categorySlug.isNotEmpty
                                ? service.categorySlug
                                : service.category.toLowerCase(),
                            'branchId': service.branchId,
                            'service': service,
                          },
                        );
                      }
                    },
                    onEdit: service.isPartiallyFilled
                        ? () {
                            Navigator.of(context).pushNamed(
                              AppRouter.businessDetails,
                              arguments: <String, dynamic>{
                                'fromProfile': true,
                                'fromDashboard': true,
                                'initialServiceCategory':
                                    service.categorySlug.isNotEmpty
                                        ? service.categorySlug
                                        : service.category.toLowerCase(),
                                'initialBranchId': service.branchId,
                              },
                            );
                          }
                        : () {
                            Navigator.of(context).pushNamed(
                              AppRouter.providerProfile,
                              arguments: <String, dynamic>{
                                'initialServiceCategory':
                                    service.categorySlug.isNotEmpty
                                        ? service.categorySlug
                                        : service.category.toLowerCase().replaceAll(' ', '_'),
                                'categoryId': service.categorySlug.isNotEmpty
                                    ? service.categorySlug
                                    : service.category.toLowerCase().replaceAll(' ', '_'),
                                'initialBranchId': service.branchId,
                                'branchId': service.branchId,
                                'serviceId': service.id,
                              },
                            );
                          },
                    onDelete: () => _handleDeleteService(context, service),
                    onToggleAvailability: () {
                      ref
                          .read(dashboardServicesProvider.notifier)
                          .toggleServiceAvailability(service.id);
                    },
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20),

          // Dedicated Branches Section (Separated from Services)
          _buildBranchesSection(context),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

  Widget _buildBranchesSection(BuildContext context) {
    final dashboardResponse = ref.watch(dashboardResponseProvider);
    final serverBranches = dashboardResponse?.data?.branchesSummary?.items;
    final localBranches = ref.watch(branchesProvider);
    final activeLocalBranches = localBranches.where((b) => !b.isDraft).toList();
    final branches = activeLocalBranches.isNotEmpty
        ? activeLocalBranches
        : (serverBranches != null && serverBranches.isNotEmpty)
            ? serverBranches
            : localBranches;
    final effectiveBranches = branches.isNotEmpty
        ? branches
        : const <BranchModel>[
            BranchModel(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi, Kerala- 682016',
              contactNumber: '9876543210',
              workingDays: 'Mon-Sun',
              workingHours: '09:00 AM - 09:00 PM',
              isPrimary: true,
              enabledServiceCategoryIds: {'workshop'},
            ),
          ];

    final totalBranchesCount = effectiveBranches.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Your Branches ($totalBranchesCount)',
              style: AppTextStyles.headingMedium(
                      color: AppColors.textHeadingBlue)
                  .copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: effectiveBranches.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final branch = effectiveBranches[index];
            return BranchCardItem(
              branch: branch,
              onTap: () async {
                final result = await Navigator.of(context).pushNamed(
                  AppRouter.branchDetails,
                  arguments: <String, dynamic>{
                    'branchId': branch.id,
                  },
                );
                if (result == true && mounted) {
                  ref.read(dashboardServicesProvider.notifier).loadServices(forceRefresh: true);
                }
              },
            );
          },
        ),
      ],
    );
  }

  Future<void> _handleDeleteService(
      BuildContext context, ServiceItemModel service) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      serviceName: service.name,
    );

    if (confirmed != true || !mounted) return;

    final response = await ref
        .read(dashboardServicesProvider.notifier)
        .deleteService(
          service.id,
          categorySlug: service.categorySlug.isNotEmpty
              ? service.categorySlug
              : service.category.toLowerCase().replaceAll(' ', '_'),
          branchId: service.branchId,
        );

    if (!mounted) return;

    if (response.isSuccess) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : '${service.name} deleted successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final errorMsg = response.errorDisplayMessage ??
          'Failed to delete service. Please try again.';
      messenger.showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1072F7)
              : AppColors.filterChipInactiveBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption(
            color: isSelected ? Colors.white : AppColors.filterChipInactiveText,
          ).copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePlaceholder(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_outline_rounded,
                size: 48, color: AppColors.primary),
            const SizedBox(height: 12),
            Text('Provider Profile',
                style:
                    AppTextStyles.headingMedium(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(
              'Manage your business profile, documents, and credentials.',
              style: AppTextStyles.bodySmall(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRouter.providerProfile),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('View Full Onboarding Profile',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final hasApproved = ref.watch(hasApprovedServicesProvider);

    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFFF1F6FE)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    AppImages.yatraLogo,
                    height: 48,
                    errorBuilder: (context, error, stackTrace) =>
                        const Text('Yatra Care'),
                  ),
                  const SizedBox(height: 8),
                  Text('Auto Care Hub',
                      style: AppTextStyles.headingSmall(
                          color: AppColors.textDarkBlue)),
                  Text('Service Provider Hub',
                      style: AppTextStyles.caption(
                          color: AppColors.textSecondary)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined,
                  color: AppColors.primary),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                ref.read(dashboardBottomNavIndexProvider.notifier).state = 0;
              },
            ),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded,
                  color: AppColors.primary),
              title: const Text('Customer Reviews'),
              onTap: () {
                Navigator.pop(context);
                ref.read(dashboardBottomNavIndexProvider.notifier).state = 1;
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_business_outlined,
                  color: AppColors.primary),
              title: const Text('Add New Service'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(
                  AppRouter.businessType,
                  arguments: const {'isAddNewService': true},
                );
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.badge_outlined, color: AppColors.primary),
              title: const Text('Profile & Business Details'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(AppRouter.providerProfile);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.emergency_outlined, color: AppColors.sosRed),
              title: const Text('Emergency SOS (Admin Support)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(AppRouter.sos);
              },
            ),
            if (!kReleaseMode) ...[
              const Divider(),
              // Demo / Test Mode Switch for Requirements Verification
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text(
                  'DEV / TESTING CONTROLS',
                  style: AppTextStyles.caption(color: AppColors.primary)
                      .copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SwitchListTile(
                title: const Text('Approved Mode (Screen 1)'),
                subtitle: Text(
                  hasApproved
                      ? 'Active: Full Functional Dashboard'
                      : 'Pending: Verification Pending Overlay',
                  style: const TextStyle(fontSize: 11),
                ),
                value: hasApproved,
                activeThumbColor: AppColors.primary,
                activeTrackColor: AppColors.primaryLight,
                onChanged: (bool val) {
                  ref.read(simulatedAdminApprovalProvider.notifier).state = val;
                  ref
                      .read(devApprovalStateProvider.notifier)
                      .setApprovalState(val
                          ? DevApprovalState.approved
                          : DevApprovalState.underReview);
                  ref
                      .read(dashboardServicesProvider.notifier)
                      .setAllApprovedStatus(val);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.tune_rounded,
                    size: 20, color: AppColors.primary),
                title: const Text('Dashboard Test Scenarios',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: const Text('Mock rich data, empty states & status',
                    style: TextStyle(fontSize: 10.5)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(AppRouter.devDashboardTesting);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
