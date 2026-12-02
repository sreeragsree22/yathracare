import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/provider_bottom_nav_bar.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/reviews_view.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/additional_service_info_section.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/ambulance_service_details_section.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/branch_chip_selector.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/brands_section.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/photos_gallery_tab.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/service_details_header.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/service_hero_banner.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/service_info_section.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/services_offered_section.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/supported_vehicles_section.dart';
import 'package:yathracare_provider/features/service_details/providers/service_details_providers.dart';

class ServiceDetailsScreen extends ConsumerStatefulWidget {
  const ServiceDetailsScreen({
    super.key,
    this.serviceId,
    this.service,
    this.categoryId,
    this.branchId,
  });

  final String? serviceId;
  final ServiceItemModel? service;
  final String? categoryId;
  final String? branchId;

  @override
  ConsumerState<ServiceDetailsScreen> createState() =>
      _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends ConsumerState<ServiceDetailsScreen> {
  String? _selectedBranchId;

  @override
  void initState() {
    super.initState();
    if (widget.branchId != null && widget.branchId!.isNotEmpty) {
      _selectedBranchId = widget.branchId;
    }
    // Default to the first tab (About)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(serviceDetailsTabProvider.notifier).state = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final branches = ref.watch(branchesProvider);
    final primaryBranch = branches.firstWhere(
      (b) => b.isPrimary,
      orElse: () => branches.isNotEmpty
          ? branches.first
          : const BranchModel(id: 'branch_1', name: 'Main Branch'),
    );

    final effectiveCatId = (widget.categoryId != null &&
            widget.categoryId!.isNotEmpty)
        ? ServiceIdentifiers.normalize(widget.categoryId!)
        : (widget.service != null
            ? (widget.service!.categorySlug.isNotEmpty
                ? ServiceIdentifiers.normalize(widget.service!.categorySlug)
                : ServiceIdentifiers.normalize(widget.service!.category))
            : ServiceIdentifiers.workshop);

    // Filter branches strictly by enabledServiceCategoryIds (no fallback assuming every branch supports every service)
    final eligibleBranches = branches
        .where((b) => b.isCategoryEnabled(effectiveCatId))
        .toList();

    // Synchronously resolve effective branch ID from eligible branches:
    // 1. User clicked on an eligible branch chip in current session (_selectedBranchId)
    // 2. Explicit branch passed to screen (widget.branchId) if eligible
    // 3. Primary branch if eligible
    // 4. First eligible branch
    // 5. Fallback to passed branchId or primary branch ID if no branches are eligible
    final effectiveBranchId = (_selectedBranchId != null &&
            eligibleBranches.any((b) => b.id == _selectedBranchId))
        ? _selectedBranchId!
        : ((widget.branchId != null &&
                widget.branchId!.isNotEmpty &&
                eligibleBranches.any((b) => b.id == widget.branchId))
            ? widget.branchId!
            : (eligibleBranches.any((b) => b.isPrimary)
                ? eligibleBranches.firstWhere((b) => b.isPrimary).id
                : (eligibleBranches.isNotEmpty
                    ? eligibleBranches.first.id
                    : (widget.branchId != null && widget.branchId!.isNotEmpty
                        ? widget.branchId!
                        : primaryBranch.id))));

    // Keep activeServiceDetailsBranchIdProvider synchronized for other listening widgets
    if (ref.read(activeServiceDetailsBranchIdProvider) != effectiveBranchId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            ref.read(activeServiceDetailsBranchIdProvider) != effectiveBranchId) {
          ref.read(activeServiceDetailsBranchIdProvider.notifier).state =
              effectiveBranchId;
        }
      });
    }

    final heroBannerPath = AppImages.getHeroBannerForService(effectiveCatId);

    final args = ServiceDetailsArgs(
      serviceId: widget.serviceId ?? widget.service?.id ?? 'srv_1',
      serviceItem: widget.service,
      categoryId: effectiveCatId,
      branchId: effectiveBranchId,
    );

    final detailsAsync = ref.watch(serviceDetailsProvider(args));
    final selectedTab = ref.watch(serviceDetailsTabProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Row 1: Global App Header (Hamburger, Logo, Notification, Online Toggle)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: DashboardHeader(),
            ),

            // Row 2: Service Details Navigation Header (Back arrow, Title, Edit, Delete)
            ServiceDetailsHeader(
              title: ServiceIdentifiers.getDisplayName(effectiveCatId),
              branchName: branches
                  .firstWhere((b) => b.id == effectiveBranchId,
                      orElse: () => primaryBranch)
                  .name,
              onBack: () => Navigator.of(context).maybePop(),
              onEdit: () => _handleEdit(context, args),
              onDelete: () => _handleDelete(context, args),
            ),

            // Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Banner (Always visible with service banner)
                    ServiceHeroBanner(bannerPath: heroBannerPath),
                    const SizedBox(height: 12),

                    // Branch Chip Selector (Multi-Branch Support: only eligible branches)
                    if (eligibleBranches.isNotEmpty)
                      BranchChipSelector(
                        branches: eligibleBranches,
                        selectedBranchId: effectiveBranchId,
                        onBranchSelected: (id) {
                          if (id == effectiveBranchId) return;
                          setState(() {
                            _selectedBranchId = id;
                          });
                          ref
                              .read(activeServiceDetailsBranchIdProvider
                                  .notifier)
                              .state = id;
                          // Invalidate target branch's provider to ensure fresh data
                          final targetArgs = ServiceDetailsArgs(
                            serviceId:
                                widget.serviceId ?? widget.service?.id ?? 'srv_1',
                            serviceItem: widget.service,
                            categoryId: effectiveCatId,
                            branchId: id,
                          );
                          ref.invalidate(serviceDetailsProvider(targetArgs));
                        },
                      ),

                    // Branch Details Async Content
                    detailsAsync.when(
                      loading: () => Container(
                        padding: const EdgeInsets.symmetric(vertical: 48.0),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Loading branch details...',
                              style: AppTextStyles.caption(
                                      color: AppColors.textSecondary)
                                  .copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      error: (error, stack) {
                        final isMismatch =
                            error is BranchServiceMismatchException;
                        final isOffline =
                            NetworkErrorHandler.isNoInternetError(error);
                        final errorMsg = isMismatch
                            ? error.toString()
                            : NetworkErrorHandler.extractErrorMessage(error);
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24.0, vertical: 36.0),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isMismatch
                                      ? Icons.info_outline_rounded
                                      : (isOffline
                                          ? Icons.wifi_off_rounded
                                          : Icons.error_outline_rounded),
                                  color: isMismatch
                                      ? AppColors.warning
                                      : AppColors.error,
                                  size: 40,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  isMismatch
                                      ? 'Service Unavailable at Branch'
                                      : (isOffline
                                          ? 'Connection Error'
                                          : 'Failed to load branch details'),
                                  style: AppTextStyles.headingSmall(
                                          color: AppColors.textPrimary)
                                      .copyWith(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  errorMsg,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodySmall(
                                          color: AppColors.textSecondary)
                                      .copyWith(fontSize: 12),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    ref.invalidate(branchDetailsProvider(
                                        effectiveBranchId));
                                    ref.invalidate(branchServicesPhotosProvider(
                                        effectiveBranchId));
                                    ref.invalidate(
                                        serviceDetailsProvider(args));
                                  },
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Retry'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      data: (details) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Business Title & Tab Bar & Location/Status
                            ServiceInfoSection(
                              serviceName: details.serviceName,
                              description: details.description,
                              locationText: details.locationText,
                              statusText: details.statusText,
                              selectedTabIndex: selectedTab,
                              onTabChanged: (index) {
                                ref
                                    .read(serviceDetailsTabProvider.notifier)
                                    .state = index;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Tab 0: About Tab Content
                            if (selectedTab == 0) ...[
                              if (ServiceIdentifiers.isAmbulance(details.categoryId)) ...[
                                AmbulanceServiceDetailsSection(details: details),
                              ] else ...[
                                // Conditional "Services Offered" Section
                                ServicesOfferedSection(
                                  services: details.servicesOffered,
                                  isVisible: details.supportsServicesOffered,
                                ),
                                if (details.supportsServicesOffered &&
                                    details.servicesOffered.isNotEmpty)
                                  const SizedBox(height: 16),

                                // Dynamic Brands Section
                                BrandsSection(brands: details.brands),
                                if (details.brands.isNotEmpty)
                                  const SizedBox(height: 16),

                                // Supported Vehicles Section
                                SupportedVehiclesSection(vehicles: details.supportedVehicles),
                                if (details.supportedVehicles.isNotEmpty)
                                  const SizedBox(height: 16),

                                // Additional Info & Service Features Section
                                AdditionalServiceInfoSection(
                                  yearsOfExperience: details.yearsOfExperience,
                                  customersServed: details.customersServed,
                                  languages: details.languages,
                                  paymentMethods: details.paymentMethods,
                                  categorySpecificFields: details.categorySpecificFields,
                                ),
                              ],
                              const SizedBox(height: 24),
                            ],

                            // Tab 1: Photos Tab Content (Gallery Grid)
                            if (selectedTab == 1) ...[
                              PhotosGalleryTab(photos: details.photos),
                              const SizedBox(height: 24),
                            ],

                            // Tab 2: Reviews Tab Content
                            if (selectedTab == 2) ...[
                              const ReviewsView(),
                              const SizedBox(height: 24),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ProviderBottomNavBar(
        selectedIndex: 0,
        onTabSelected: (index) {
          if (index == 0) {
            // Already on service details / dashboard flow
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (index == 1) {
            ref.read(serviceDetailsTabProvider.notifier).state = 2;
          } else if (index == 2) {
            Navigator.of(context).pushNamed(AppRouter.providerProfile);
          }
        },
        onSosPressed: () => Navigator.of(context).pushNamed(AppRouter.sos),
      ),
    );
  }

  void _handleEdit(BuildContext context, ServiceDetailsArgs args) {
    Navigator.of(context).pushNamed(
      AppRouter.providerProfile,
      arguments: <String, dynamic>{
        'initialServiceCategory': args.categoryId,
        'categoryId': args.categoryId,
        'initialBranchId': args.branchId,
        'branchId': args.branchId,
        'serviceId': args.serviceId,
      },
    );
  }

  Future<void> _handleDelete(BuildContext context, ServiceDetailsArgs args) async {
    final serviceName = args.serviceItem?.name.isNotEmpty == true
        ? args.serviceItem!.name
        : (args.categoryId != null
            ? ServiceIdentifiers.getDisplayName(args.categoryId!)
            : 'Service');

    final confirmed = await DeleteConfirmationDialog.show(
      context,
      serviceName: serviceName,
    );
    if (confirmed == true && context.mounted) {
      final response = await ref
          .read(dashboardServicesProvider.notifier)
          .deleteService(
            args.serviceId,
            categorySlug: args.categoryId,
            branchId: args.branchId,
          );
      if (context.mounted) {
        if (response.success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message.isNotEmpty
                    ? response.message
                    : 'Service removed successfully',
              ),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message.isNotEmpty
                    ? response.message
                    : 'Failed to delete service',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}
