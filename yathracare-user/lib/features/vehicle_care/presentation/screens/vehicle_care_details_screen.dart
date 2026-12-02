import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/vehicle_care/data/models/vehicle_care_model.dart';
import 'package:yathra_care/features/vehicle_care/providers/vehicle_care_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class DottedDivider extends StatelessWidget {
  final Color color;
  final double height;
  final double dashWidth;
  final double dashSpace;

  const DottedDivider({
    super.key,
    this.color = const Color(0xFFD0D0D0),
    this.height = 1.5,
    this.dashWidth = 4.0,
    this.dashSpace = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}

class VehicleCareDetailsScreen extends ConsumerStatefulWidget {
  final VehicleCareModel service;

  const VehicleCareDetailsScreen({super.key, required this.service});

  @override
  ConsumerState<VehicleCareDetailsScreen> createState() => _VehicleCareDetailsScreenState();
}

class _VehicleCareDetailsScreenState extends ConsumerState<VehicleCareDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allServices = ref.watch(vehicleCareServicesProvider);
    final currentTab = ref.watch(currentTabProvider);

    // Get current updated model state
    final currentService = allServices.firstWhere((s) => s.id == widget.service.id, orElse: () => widget.service);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'vehicle_care', branchId: currentService.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentService.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : currentService.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : currentService.reviewCount;

    final dummyWorkshop = WorkshopModel(
      id: currentService.id,
      name: currentService.name,
      rating: currentService.rating,
      reviewCount: currentService.reviewCount,
      servicesOffered: currentService.servicesOffered.join(', '),
      locationText: currentService.locationText,
      etaText: currentService.etaText,
      distanceText: currentService.distanceText,
      isOpen: currentService.isOpen,
      imagePath: currentService.imagePath,
      isVerified: currentService.isVerified,
      phoneNumber: currentService.phoneNumber,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
                  text: 'Check out vehicle care center ${currentService.name} on Yathra Care! Location: ${currentService.locationText}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromVehicleCare(currentService);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(vehicleCareServicesProvider.notifier).toggleFavorite(currentService.id);
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image gallery banner
              DetailImageGalleryBanner(
                images: (data?.photos != null && data!.photos.isNotEmpty)
                    ? data.photos
                    : [currentService.imagePath],
                title: displayName,
                branchId: currentService.id,
                categorySlug: 'vehicle_care',
                height: 220.0,
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Title, Verified, Available, Rating, Location, Time, Badges (Left) + Call & Distance (Right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left block
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + Verified checkmark + Available badge
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      currentService.name,
                                      style: TextStyle(
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (currentService.isVerified) ...[
                                    const SizedBox(width: 4.0),
                                    const AppAssetImage(
                                      path: AppIcons.verified,
                                      width: 15.0,
                                      height: 15.0,
                                    ),
                                  ],
                                  const SizedBox(width: 6.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2F9E5),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.circle, size: 6.0, color: Color(0xFF06800B)),
                                        SizedBox(width: 3.0),
                                        Text(
                                          'Available',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF06800B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Rating row
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starGold, size: 15.0),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    '${currentService.rating}',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '(${currentService.reviewCount} reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w400,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Location and Red Time Row
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.bxsMap,
                                      width: 13.0,
                                      height: 13.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      '${currentService.locationText} (${currentService.distanceText} away)',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    const Icon(
                                      Icons.access_time_outlined,
                                      size: 13.0,
                                      color: Color(0xFFE72A36),
                                    ),
                                    const SizedBox(width: 3.0),
                                    Text(
                                      currentService.closesAtText,
                                      style: const TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFFE72A36),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8.0),

                              // Verified Badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6.0),
                                  border: Border.all(color: cs.outline, width: 0.8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.verified_user_outlined, size: 12.0, color: cs.primary),
                                    const SizedBox(width: 4.0),
                                    Text('Verified', style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold, color: cs.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Right block: Call Button + Distance away in black
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                final phone = data?.contact.phone.isNotEmpty == true
                                    ? data!.contact.phone
                                    : currentService.phoneNumber;
                                CategoryDetailSectionsWidget.launchPhoneDialer(phone);
                              },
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
                                  size: 20.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  AppIcons.farAway,
                                  width: 12.0,
                                  height: 12.0,
                                  colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                ),
                                const SizedBox(width: 3.0),

                                Text(
                                  currentService.distanceText,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20.0),

                    // Working Schedule (Days & Hours)
                    Container(
                      margin: const EdgeInsets.only(bottom: 20.0),
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined,
                                  size: 15.0, color: AppColors.primary),
                              const SizedBox(width: 10.0),
                              Text(
                                'Working Days',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                data?.timings.workingDays.isNotEmpty == true
                                    ? data!.timings.workingDays
                                    : 'Mon - Sun',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 18.0),
                          Row(
                            children: [
                              const Icon(Icons.access_time_outlined,
                                  size: 15.0, color: AppColors.primary),
                              const SizedBox(width: 10.0),
                              Text(
                                'Working Hours',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                data?.timings.workingHours.isNotEmpty == true
                                    ? data!.timings.workingHours
                                    : '09:00 AM - 08:00 PM',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // About section
                    Text(
                      'About Auto Care Hub',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      currentService.aboutText,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Specifications Container Box (Live CCTV Support & Languages)
                    Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        children: [
                          Builder(
                            builder: (context) {
                              final hasCctv = data?.categorySpecificData['cctv'] == true ||
                                  data?.categorySpecificData['live_cctv'] == true ||
                                  data?.categorySpecificData['live_cctv_support'] == true ||
                                  currentService.cctvLiveSupportAvailable;
                              return _buildSpecRow(
                                context,
                                Icons.videocam_rounded,
                                'Live CCTV Support',
                                hasCctv ? 'Available' : 'Not Available',
                              );
                            },
                          ),
                          const Divider(height: 1.0, thickness: 0.8),
                          _buildSpecRow(context, Icons.translate_rounded, 'Languages', currentService.languages),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Vehicles Supported Section
                    Builder(
                      builder: (context) {
                        final vehicles = (data?.supportedVehicles != null && data!.supportedVehicles.isNotEmpty)
                            ? data.supportedVehicles
                            : currentService.vehicleSupported;
                        if (vehicles.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vehicles Supported',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12.0),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: vehicles.map((v) {
                                final lower = v.toLowerCase();
                                final icon = lower.contains('bike') || lower.contains('two')
                                    ? Icons.two_wheeler_rounded
                                    : Icons.directions_car_rounded;
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0, vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8.0),
                                    border: Border.all(color: cs.outline, width: 0.7),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(icon, size: 16.0, color: const Color(0xFF0552EB)),
                                      const SizedBox(width: 6.0),
                                      Text(
                                        v,
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 24.0),
                          ],
                        );
                      },
                    ),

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

                    // Customer Reviews
                    BranchDetailReviewPreviewWidget(
                      branchId: currentService.id,
                      branchName: displayName,
                      categorySlug: 'vehicle_care',
                      averageRating: displayRating,
                      totalReviews: displayReviewCount,
                      distribution: data?.ratingSummary.distribution ?? const RatingDistributionModel(),
                      reviewsPreview: data?.reviewsPreview ?? const BranchReviewsPreviewModel(),
                      workshop: dummyWorkshop,
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Fixed Bottom Actions: Directions & Whatsapp (using whatsapp.svg)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(top: BorderSide(color: cs.outline, width: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46.0,
                      child: OutlinedButton(
                        onPressed: () async {
                          final query = Uri.encodeComponent('${widget.service.name}, ${widget.service.locationText}');
                          final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF0552EB), width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          foregroundColor: const Color(0xFF0552EB),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppAssetImage(
                              path: AppIcons.direction,
                              width: 18.0,
                              height: 18.0,
                              color: Color(0xFF0552EB),
                            ),
                            SizedBox(width: 8.0),
                            Text(
                              'Directions',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0552EB),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: SizedBox(
                      height: 46.0,
                      child: ElevatedButton(
                        onPressed: () async {
                          await const LocationService().launchWhatsapp();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppAssetImage(
                              path: AppIcons.whatsapp,
                              width: 18.0,
                              height: 18.0,
                            ),

                            SizedBox(width: 8.0),
                            Text(
                              'Whatsapp',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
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
            AppBottomNavBar(
              currentIndex: currentTab,
              onTapTab: (index) {
                ref.read(currentTabProvider.notifier).state = index;
                Navigator.pop(context);
              },
              onTapSos: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(BuildContext context, IconData icon, String title, String val) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 18.0, color: cs.primary),
          const SizedBox(width: 8.0),
          Text(
            title,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
          ),
          const Spacer(),
          Text(
            val,
            style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: cs.onSurface),
          ),
        ],
      ),
    );
  }

}

