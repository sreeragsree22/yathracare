import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/vehicle_scrap/providers/vehicle_scrap_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class VehicleScrapDetailsScreen extends ConsumerStatefulWidget {
  final VehicleScrapModel service;

  const VehicleScrapDetailsScreen({super.key, required this.service});

  @override
  ConsumerState<VehicleScrapDetailsScreen> createState() =>
      _VehicleScrapDetailsScreenState();
}

class _VehicleScrapDetailsScreenState
    extends ConsumerState<VehicleScrapDetailsScreen> {

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allServices = ref.watch(vehicleScrapServicesProvider);
    final currentTab = ref.watch(currentTabProvider);

    final service = allServices.firstWhere(
      (s) => s.id == widget.service.id,
      orElse: () => widget.service,
    );

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'vehicle_scrap', branchId: service.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? service.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : service.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : service.reviewCount;

    final wishlistItem = WishlistItemModel.fromVehicleScrap(service);
    final isFav = ref.watch(wishlistProvider).any(
        (i) => i.uniqueId == wishlistItem.uniqueId);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              AppIcons.share,
              width: 20.0,
              height: 20.0,
              colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
            ),
            onPressed: () {
              SharePlus.instance.share(
                ShareParams(
                  text:
                      'Check out ${service.name} for vehicle scrapping at ${service.fullAddress}. Contact: ${service.phoneNumber}',
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? AppColors.sosRed : cs.onSurface,
            ),
            onPressed: () {
              ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Photos Image Carousel Banner
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: DetailImageGalleryBanner(
                        images: (data?.photos != null && data!.photos.isNotEmpty)
                            ? data.photos
                            : [service.imagePath],
                        title: displayName,
                        branchId: service.id,
                        categorySlug: 'vehicle_scrap',
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Description Section with Call Action Button on right side
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            service.name,
                                            style: TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.w700,
                                              color: cs.onSurface,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (service.isVerified) ...[
                                          const SizedBox(width: 6.0),
                                          const AppAssetImage(
                                            path: AppIcons.verified,
                                            width: 16.0,
                                            height: 16.0,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4.0),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star_rounded,
                                              color: AppColors.starGold,
                                              size: 15.0),
                                          const SizedBox(width: 2.0),
                                          Text(
                                            '${service.rating} (${service.reviewCount} reviews)',
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.w600,
                                              color: cs.onSurface,
                                            ),
                                          ),
                                          const SizedBox(width: 8.0),
                                          Text('•',
                                              style: TextStyle(
                                                  color: cs.onSurfaceVariant,
                                                  fontSize: 13.0)),
                                          const SizedBox(width: 8.0),
                                          Text(
                                            service.isAvailable
                                                ? 'Open Now'
                                                : 'Closed',
                                            style: const TextStyle(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF06800B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on_rounded,
                                            color: cs.onSurface, size: 14.0),
                                        const SizedBox(width: 4.0),
                                        Expanded(
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Text(
                                              service.fullAddress,
                                              style: TextStyle(
                                                fontSize: 12.0,
                                                color: cs.onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              // Call Button
                              InkWell(
                                onTap: () => CategoryDetailSectionsWidget.launchPhoneDialer(service.phoneNumber),
                                borderRadius: BorderRadius.circular(24.0),
                                child: Container(
                                  width: 44.0,
                                  height: 44.0,
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.phone,
                                    color: cs.primary,
                                    size: 22.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16.0),

                          // Key Stats Box
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatItem(context,
                                    icon: Icons.verified_user_outlined,
                                    line1: 'License &',
                                    line2: 'Registered'),
                                _buildDivider(context),
                                _buildStatItem(context,
                                    icon: Icons.people_outline,
                                    line1: 'Expert Staff',
                                    line2: service.expertStaff),
                                _buildDivider(context),
                                _buildStatItem(context,
                                    icon: Icons.access_time_outlined,
                                    line1: 'Working Hours',
                                    line2: service.workingHours),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // Services Offered (No View More)
                          Text(
                            'Services',
                            style: TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildServiceItem(
                                    context,
                                    'Scrap Car\nCollection',
                                    AppImages.scrapCarCollection),
                                const SizedBox(width: 14.0),
                                _buildServiceItem(context, 'RC\nCancellation',
                                    AppImages.rcCancellation),
                                const SizedBox(width: 14.0),
                                _buildServiceItem(
                                    context,
                                    'Best Price\nGuarantee',
                                    AppImages.bestPrice),
                                const SizedBox(width: 14.0),
                                _buildServiceItem(
                                    context,
                                    'Free Towing\nService',
                                    AppImages.serviceCarTowing),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // Vehicle Categories Accepted
                          _buildVehicleCategoriesSection(
                              context, service.vehicleCategories),
                          const SizedBox(height: 20.0),

                          // Pickup Availability Section
                          Builder(
                            builder: (context) {
                              final isPickupAvail = data?.categorySpecificData['is_pickup_available'] == true ||
                                  data?.categorySpecificData['pickup_available'] == true ||
                                  service.isPickupAvailable;
                              if (!isPickupAvail) return const SizedBox.shrink();
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildPickupAvailabilitySection(context, true),
                                  const SizedBox(height: 20.0),
                                ],
                              );
                            },
                          ),

                          // About Section
                          if (service.aboutText.isNotEmpty) ...[
                            Text(
                              'About ${service.name}',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              service.aboutText,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20.0),
                          ],

                          // Service Location & Working Schedule Card
                          Container(
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(15.0),
                                    topRight: Radius.circular(15.0),
                                  ),
                                  child: Image.asset(
                                    AppImages.serviceLocation,
                                    height: 100.0,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.location_on,
                                              color: AppColors.primary,
                                              size: 20.0),
                                          const SizedBox(width: 10.0),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text('Scrap Yard Address',
                                                    style: TextStyle(
                                                        fontSize: 10.0,
                                                        color: cs
                                                            .onSurfaceVariant)),
                                                const SizedBox(height: 2.0),
                                                Text(
                                                  service.fullAddress,
                                                  style: TextStyle(
                                                      fontSize: 12.0,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: cs.onSurface),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Builder(
                                        builder: (context) {
                                          final effectiveDays = (data?.timings.workingDays.isNotEmpty == true)
                                              ? data!.timings.workingDays
                                              : service.workingDays;
                                          if (effectiveDays.isEmpty) return const SizedBox.shrink();
                                          return Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Divider(height: 20.0),
                                              Row(
                                                children: [
                                                  const Icon(Icons.calendar_today_outlined,
                                                      color: AppColors.primary,
                                                      size: 18.0),
                                                  const SizedBox(width: 10.0),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: [
                                                        Text('Work Days',
                                                            style: TextStyle(
                                                                fontSize: 10.0,
                                                                color: cs
                                                                    .onSurfaceVariant)),
                                                        const SizedBox(height: 2.0),
                                                        Text(
                                                          effectiveDays,
                                                          style: TextStyle(
                                                              fontSize: 12.0,
                                                              fontWeight:
                                                                  FontWeight.w600,
                                                              color: cs.onSurface),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          final effectiveHours = (data?.timings.workingHours.isNotEmpty == true)
                                              ? data!.timings.workingHours
                                              : service.workingHours;
                                          if (effectiveHours.isEmpty) return const SizedBox.shrink();
                                          return Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Divider(height: 20.0),
                                              Row(
                                                children: [
                                                  const Icon(Icons.access_time_outlined,
                                                      color: AppColors.primary,
                                                      size: 18.0),
                                                  const SizedBox(width: 10.0),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: [
                                                        Text('Work Hours',
                                                            style: TextStyle(
                                                                fontSize: 10.0,
                                                                color: cs
                                                                    .onSurfaceVariant)),
                                                        const SizedBox(height: 2.0),
                                                        Text(
                                                          effectiveHours,
                                                          style: TextStyle(
                                                              fontSize: 12.0,
                                                              fontWeight:
                                                                  FontWeight.w600,
                                                              color: cs.onSurface),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // Bottom Badges Section
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.headset_mic_outlined,
                                          size: 20.0, color: Color(0xFF4CAF50)),
                                      const SizedBox(height: 4.0),
                                      Text('24/7',
                                          style: TextStyle(
                                              fontSize: 10.0,
                                              color: cs.onSurfaceVariant)),
                                      Text('Live Support',
                                          style: TextStyle(
                                              fontSize: 10.0,
                                              color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                Container(
                                    width: 1.0,
                                    height: 36.0,
                                    color: cs.outline),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                          Icons.account_balance_wallet_outlined,
                                          size: 20.0,
                                          color: Color(0xFFFF9800)),
                                      const SizedBox(height: 4.0),
                                      Text('Cash/Card/',
                                          style: TextStyle(
                                              fontSize: 10.0,
                                              color: cs.onSurfaceVariant)),
                                      Text('UPI',
                                          style: TextStyle(
                                              fontSize: 10.0,
                                              color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                Container(
                                    width: 1.0,
                                    height: 36.0,
                                    color: cs.outline),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.verified_user_outlined,
                                          size: 20.0, color: Color(0xFF7E57C2)),
                                      const SizedBox(height: 4.0),
                                      Text('No Hidden',
                                          style: TextStyle(
                                              fontSize: 10.0,
                                              color: cs.onSurfaceVariant)),
                                      Text('Charges',
                                          style: TextStyle(
                                              fontSize: 10.0,
                                              color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          CategoryDetailSectionsWidget.buildWebsiteRow(context, data?.website),

                          if (data?.categorySpecificData != null && data!.categorySpecificData.isNotEmpty) ...[
                            CategoryDetailSectionsWidget.buildCategorySpecificSection(
                              context,
                              data.categorySpecificData,
                            ),
                          ],

                          if (data?.paymentMethods != null && data!.paymentMethods.isNotEmpty) ...[
                            CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                              context,
                              data.paymentMethods,
                            ),
                            const SizedBox(height: 16.0),
                          ],

                          CategoryDetailSectionsWidget.buildSupportedVehiclesSection(
                            context,
                            data?.supportedVehicles ?? const [],
                          ),

                          CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                            context,
                            data?.supportedBrands ?? const [],
                          ),

                          // Customer Reviews Section
                          BranchDetailReviewPreviewWidget(
                            branchId: service.id,
                            branchName: displayName,
                            categorySlug: 'vehicle_scrap',
                            averageRating: displayRating,
                            totalReviews: displayReviewCount,
                            distribution: data?.ratingSummary.distribution ?? const RatingDistributionModel(),
                            reviewsPreview: data?.reviewsPreview ?? const BranchReviewsPreviewModel(),
                          ),
                          const SizedBox(height: 24.0),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Action Buttons Bar (Directions & Whatsapp)
            SafeArea(
              top: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(top: BorderSide(color: cs.outline, width: 0.8)),
                ),
                child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48.0,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final query = Uri.encodeComponent('${service.name}, ${service.fullAddress}');
                          final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: cs.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        icon: const AppAssetImage(
                          path: AppIcons.direction,
                          width: 18.0,
                          height: 18.0,
                        ),
                        label: Text(
                          'Directions',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14.0),
                  Expanded(
                    child: SizedBox(
                      height: 48.0,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await const LocationService().launchWhatsapp();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        icon: const AppAssetImage(
                          path: AppIcons.whatsapp,
                          width: 20.0,
                          height: 20.0,
                        ),
                        label: Text(
                          'Whatsapp',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildStatItem(BuildContext context,
      {IconData? icon,
      String? iconPath,
      required String line1,
      required String line2}) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        if (iconPath != null)
          SvgPicture.asset(
            iconPath,
            width: 20.0,
            height: 20.0,
            colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
          )
        else if (icon != null)
          Icon(icon, color: cs.primary, size: 20.0),
        const SizedBox(height: 4.0),
        Text(
          line1,
          style: TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w600, color: cs.onSurface),
        ),
        Text(
          line2,
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.w800,
            color: cs.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 0.8,
      height: 36.0,
      color: cs.outline,
    );
  }

  Widget _buildServiceItem(
      BuildContext context, String label, String imagePath) {
    final cs = Theme.of(context).colorScheme;
    final bool isRcCancellation = imagePath == AppImages.rcCancellation;
    final bool isScrapCarCollection = imagePath == AppImages.scrapCarCollection;
    final bool isBestPrice = imagePath == AppImages.bestPrice;
    final double iconDimension = isRcCancellation
        ? 84.0
        : (isScrapCarCollection
            ? 28.0
            : (isBestPrice
                ? 28.0
                : (imagePath == AppImages.serviceCarTowing ? 52.0 : 38.0)));
    final double containerSize = isRcCancellation ? 78.0 : 72.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: containerSize,
          height: containerSize,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: Border.all(color: cs.outline, width: 0.8),
          ),
          child: Center(
            child: AppAssetImage(
              path: imagePath,
              width: iconDimension,
              height: iconDimension,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
            height: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleCategoriesSection(
      BuildContext context, List<String> categories) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.directions_car_filled_outlined,
                size: 18.0,
                color: cs.primary,
              ),
              const SizedBox(width: 8.0),
              Text(
                'Vehicle Categories Accepted',
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: categories.map((cat) {
              final icon = _getVehicleCategoryIcon(cat);
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: cs.outline, width: 0.7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 15.0,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      cat,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _getVehicleCategoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('two') ||
        lower.contains('bike') ||
        lower.contains('motorcycle') ||
        lower.contains('scooter')) {
      return Icons.two_wheeler;
    } else if (lower.contains('three') ||
        lower.contains('auto') ||
        lower.contains('rickshaw')) {
      return Icons.electric_rickshaw;
    } else if (lower.contains('commercial') || lower.contains('van')) {
      return Icons.local_shipping_outlined;
    } else if (lower.contains('heavy') ||
        lower.contains('bus') ||
        lower.contains('truck')) {
      return Icons.directions_bus_outlined;
    } else if (lower.contains('electric') || lower.contains('ev')) {
      return Icons.electric_car_outlined;
    }
    return Icons.directions_car_outlined;
  }

  Widget _buildPickupAvailabilitySection(
      BuildContext context, bool isPickupAvailable) {
    final isAvailable = isPickupAvailable;
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: isAvailable ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: isAvailable ? const Color(0xFF81C784) : const Color(0xFFFFB74D),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: isAvailable ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isAvailable ? Icons.local_shipping : Icons.store_mall_directory,
              color: Colors.white,
              size: 18.0,
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Pickup Option',
                      style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                        color: isAvailable
                            ? const Color(0xFF1B5E20)
                            : const Color(0xFFBF360C),
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFE65100),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        isAvailable ? 'AVAILABLE (YES)' : 'NOT AVAILABLE (NO)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2.0),
                Text(
                  isAvailable
                      ? 'Doorstep scrap vehicle pickup and towing is available from your location.'
                      : 'Doorstep pickup is currently not available. Vehicle must be dropped at the yard.',
                  style: TextStyle(
                    fontSize: 11.0,
                    color: isAvailable
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFBF360C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
