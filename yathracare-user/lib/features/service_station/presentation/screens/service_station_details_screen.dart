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
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/service_station/data/models/service_station_model.dart';
import 'package:yathra_care/features/service_station/providers/service_station_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';

class DottedDivider extends StatelessWidget {
  final Color? color;
  final double height;
  final double dashWidth;
  final double dashSpace;

  const DottedDivider({
    super.key,
    this.color,
    this.height = 1.5,
    this.dashWidth = 4.0,
    this.dashSpace = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = color ?? Theme.of(context).colorScheme.outline;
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
                decoration: BoxDecoration(color: dividerColor),
              ),
            );
          }),
        );
      },
    );
  }
}

class ServiceStationDetailsScreen extends ConsumerStatefulWidget {
  final ServiceStationModel station;

  const ServiceStationDetailsScreen({super.key, required this.station});

  @override
  ConsumerState<ServiceStationDetailsScreen> createState() => _ServiceStationDetailsScreenState();
}

class _ServiceStationDetailsScreenState extends ConsumerState<ServiceStationDetailsScreen> {

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allStations = ref.watch(serviceStationsProvider);
    final currentTab = ref.watch(currentTabProvider);

    // Get current updated model state
    final currentStation = allStations.firstWhere((s) => s.id == widget.station.id, orElse: () => widget.station);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'service_station', branchId: currentStation.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentStation.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : currentStation.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : currentStation.reviewCount;

    final dummyWorkshop = WorkshopModel(
      id: currentStation.id,
      name: currentStation.name,
      rating: currentStation.rating,
      reviewCount: currentStation.reviewCount,
      servicesOffered: currentStation.servicesOffered.join(', '),
      locationText: currentStation.locationText,
      etaText: currentStation.etaText,
      distanceText: currentStation.distanceText,
      isOpen: currentStation.isOpen,
      imagePath: currentStation.imagePath,
      isVerified: currentStation.isVerified,
      phoneNumber: currentStation.phoneNumber,
    );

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
                  text: 'Check out ${currentStation.name} on Yathra Care! Location: ${currentStation.locationText}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromServiceStation(currentStation);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(serviceStationsProvider.notifier).toggleFavorite(currentStation.id);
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
              // Image gallery / banner section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DetailImageGalleryBanner(
                  images: (data?.photos != null && data!.photos.isNotEmpty)
                      ? data.photos
                      : [currentStation.imagePath],
                  title: displayName,
                  branchId: currentStation.id,
                  categorySlug: 'service_station',
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title, Rating/Reviews, Location & Closes at (Left) + Call & Distance away (Right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column Header Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Station Name + Verified Checkmark + Open Now Green Pill
                               Row(
                                 children: [
                                   Flexible(
                                     child: Text(
                                       currentStation.name,
                                       style: TextStyle(
                                         fontSize: 16.0,
                                         fontWeight: FontWeight.w700,
                                         color: cs.onSurface,
                                       ),
                                       maxLines: 1,
                                       overflow: TextOverflow.ellipsis,
                                     ),
                                   ),
                                   if (currentStation.isVerified) ...[
                                     const SizedBox(width: 4.0),
                                     const AppAssetImage(
                                       path: AppIcons.verified,
                                       width: 15.0,
                                       height: 15.0,
                                     ),
                                   ],
                                 ],
                               ),
                              const SizedBox(height: 4.0),

                              // Rating Row
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starGold, size: 15.0),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    '${currentStation.rating}',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '(${currentStation.reviewCount} reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Location under the review text
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    AppIcons.bxsMap,
                                    width: 13.0,
                                    height: 13.0,
                                    colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                  ),
                                  const SizedBox(width: 4.0),
                                  Expanded(
                                    child: Text(
                                      '${currentStation.locationText} (${currentStation.distanceText} away)',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3.0),

                              // Closes at in red color under location
                              Text(
                                currentStation.closesAtText,
                                style: const TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFE72A36),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Right Column: Call Icon + Distance away under call section
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                final phone = data?.contact.phone.isNotEmpty == true
                                    ? data!.contact.phone
                                    : currentStation.phoneNumber;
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
                                  currentStation.distanceText,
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
                    const SizedBox(height: 24.0),

                    // About Service Station
                    Text(
                      'About Service Station',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${currentStation.aboutText}\n',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: cs.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          TextSpan(
                            text: 'Read More',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Services Offered
                    Text(
                      'Services Offered',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildDetailServiceCircle(context, 'General Service', AppIcons.generalService),
                          _buildDetailServiceCircle(context, 'AC Repair', AppIcons.acUnit),
                          _buildDetailServiceCircle(context, 'Engine Repair', AppIcons.engine),
                          _buildDetailServiceCircle(context, 'Tyre Service', AppIcons.roentgenTyre),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Vehicles Supported Section
                    Text(
                      'Vehicles Supported',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: (data?.supportedVehicles.isNotEmpty == true
                              ? data!.supportedVehicles
                              : currentStation.vehicleSupported)
                          .map((cat) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                cat.toLowerCase().contains('bike') ||
                                        cat.toLowerCase().contains('two')
                                    ? Icons.two_wheeler
                                    : (cat.toLowerCase().contains('car') ||
                                            cat.toLowerCase().contains('four')
                                        ? Icons.directions_car
                                        : Icons.local_shipping_outlined),
                                size: 16.0,
                                color: AppColors.primary,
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
                    const SizedBox(height: 24.0),

                    CategoryDetailSectionsWidget.buildWebsiteRow(context, data?.website),

                    if (data?.categorySpecificData != null && data!.categorySpecificData.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildCategorySpecificSection(
                        context,
                        data.categorySpecificData,
                        excludedKeys: const {
                          'brands_supported',
                          'vehicles_supported',
                          'supported_brands',
                          'supported_vehicles',
                        },
                      ),
                    ],

                    if (data?.paymentMethods != null && data!.paymentMethods.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                        context,
                        data.paymentMethods,
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Dynamic Supported Brands Section (completely hides if empty)
                    CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                      context,
                      data?.supportedBrands ?? const [],
                    ),

                    // Address & Working Schedule (Dotted separation)
                    Container(
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                        boxShadow: [
                          BoxShadow(
                            color: cs.shadow.withAlpha(20),
                            blurRadius: 6.0,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.bxsMap,
                                      width: 18.0,
                                      height: 18.0,
                                      colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
                                    ),
                                    const SizedBox(width: 6.0),
                                    Text(
                                      'Address',
                                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: cs.onSurface),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  'MG Road, Kowdiar, Kerala-695015',
                                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                                ),
                                const SizedBox(height: 12.0),
                                // Dotted Separation
                                DottedDivider(color: cs.onSurface),
                                const SizedBox(height: 12.0),
                                Row(
                                  children: [
                                    Icon(Icons.calendar_today_outlined, color: cs.onSurface, size: 16.0),
                                    const SizedBox(width: 6.0),
                                    Text(
                                      'Working Days',
                                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: cs.onSurface),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  'Monday - Sunday',
                                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                                ),
                                const SizedBox(height: 10.0),
                                Row(
                                  children: [
                                    Icon(Icons.access_time_outlined, color: cs.onSurface, size: 16.0),
                                    const SizedBox(width: 6.0),
                                    Text(
                                      'Working Hours',
                                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: cs.onSurface),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  '09:00 AM - 08:00 PM',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w400,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12.0),
                          // Right map image column
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: const SizedBox(
                              height: 64.0,
                              width: 82.0,
                              child: AppAssetImage(
                                path: AppImages.workshopManoda,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24.0),

                    // Customer Reviews
                    BranchDetailReviewPreviewWidget(
                      branchId: currentStation.id,
                      branchName: displayName,
                      categorySlug: 'service_station',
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
            // Fixed Bottom Actions: Directions & Whatsapp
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
                        final query = Uri.encodeComponent('${widget.station.name}, ${widget.station.locationText}');
                        final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: cs.primary, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        foregroundColor: cs.primary,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppAssetImage(
                            path: AppIcons.direction,
                            width: 18.0,
                            height: 18.0,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            'Directions',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppAssetImage(
                            path: AppIcons.whatsapp,
                            width: 18.0,
                            height: 18.0,
                          ),

                          const SizedBox(width: 8.0),
                          Text(
                            'Whatsapp',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: cs.onPrimary,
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

  Widget _buildDetailServiceCircle(BuildContext context, String label, String imagePath) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Column(
        children: [
          Container(
            width: 52.0,
            height: 52.0,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              shape: BoxShape.circle,
              border: Border.all(color: cs.outline, width: 0.8),
            ),
            child: Center(
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return const LinearGradient(
                    colors: [Color(0xFF0552EB), Color(0xFF292C3D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds);
                },
                child: SvgPicture.asset(
                  imagePath,
                  width: 22.0,
                  height: 22.0,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

}

