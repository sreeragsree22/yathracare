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
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/parking/data/models/parking_spot_model.dart';
import 'package:yathra_care/features/parking/providers/parking_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class ParkingDetailsScreen extends ConsumerWidget {
  final ParkingSpotModel spot;

  const ParkingDetailsScreen({
    super.key,
    required this.spot,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final spots = ref.watch(parkingSpotsProvider);
    final currentSpot = spots.firstWhere((s) => s.id == spot.id, orElse: () => spot);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'parking', branchId: currentSpot.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentSpot.name;
    final double spotRating = double.tryParse(currentSpot.rating.replaceAll(RegExp(r'[^\d.]'), '')) ?? 4.8;
    final int spotReviews = int.tryParse(currentSpot.reviewCount.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;

    final double displayRating = data != null ? data.ratingSummary.averageRating : spotRating;
    final int displayReviewCount = data != null ? data.ratingSummary.reviewCount : spotReviews;

    final effectiveDistance = (data?.location.distanceText.isNotEmpty == true && data!.location.distanceText != 'Nearby')
        ? data.location.distanceText
        : (currentSpot.distanceText.isNotEmpty && currentSpot.distanceText != 'Nearby' ? currentSpot.distanceText : '');
    final effectiveAddress = (data?.location.fullAddress.isNotEmpty == true)
        ? data!.location.fullAddress
        : ((data?.location.address.isNotEmpty == true)
            ? data!.location.address
            : (currentSpot.locationText.isNotEmpty ? currentSpot.locationText : ''));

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
              SharePlus.instance.share(ShareParams(text: '${currentSpot.name} - ${currentSpot.locationText}\nBook secure parking on YathraCare!'));
            },

          ),

          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromParking(currentSpot);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(parkingSpotsProvider.notifier).toggleFavorite(currentSpot.id);
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Image Gallery
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DetailImageGalleryBanner(
                  images: (data?.photos != null && data!.photos.isNotEmpty)
                      ? data.photos
                      : [currentSpot.imagePath],
                  title: displayName,
                  branchId: currentSpot.id,
                  categorySlug: 'parking',
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Block: Title, Available badge, Verified icon, Call button + distance
                    Row(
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
                                      currentSpot.name,
                                      style: TextStyle(
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2F9E5),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: const Text(
                                      'Available',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF06800B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6.0),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starGold, size: 16.0),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    displayReviewCount > 0
                                        ? '$displayRating ($displayReviewCount reviews)'
                                        : '$displayRating',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.verified,
                                        width: 14.0,
                                        height: 14.0,
                                        colorFilter: const ColorFilter.mode(Color(0xFF0552EB), BlendMode.srcIn),
                                      ),
                                      const SizedBox(width: 3.0),
                                      const Text(
                                        'Verified',
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF0552EB),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),
                              if (currentSpot.locationText.isNotEmpty || effectiveDistance.isNotEmpty) ...[
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.bxsMap,
                                      width: 14.0,
                                      height: 14.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    ),
                                    const SizedBox(width: 4.0),
                                    Expanded(
                                      child: Text(
                                        effectiveDistance.isNotEmpty
                                            ? (currentSpot.locationText.isNotEmpty ? '${currentSpot.locationText}  ($effectiveDistance)' : effectiveDistance)
                                            : currentSpot.locationText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.w500,
                                          color: cs.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (data?.timings.closesAtText.isNotEmpty == true &&
                                  !data!.timings.closesAtText.toLowerCase().contains('24/7') &&
                                  !data!.timings.closesAtText.toLowerCase().contains('24x7')) ...[
                                const SizedBox(height: 4.0),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time_outlined,
                                      size: 12.0,
                                      color: Color(0xFFE72A36),
                                    ),
                                    const SizedBox(width: 3.0),
                                    Text(
                                      data!.timings.closesAtText,
                                      style: const TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFFE72A36),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Call Button + Distance away with far_away icon
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () => CategoryDetailSectionsWidget.launchPhoneDialer(data?.contact.phone),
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
                            if (effectiveDistance.isNotEmpty) ...[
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
                                    effectiveDistance,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20.0),

                    // Stats Container Card (3 columns: Available Slots, Total Slots, Distance)
                    Builder(
                      builder: (context) {
                        final dynamicTotalSlots = (data?.categorySpecificData['total_parking_slots'] as num?)?.toInt() ??
                            (data?.categorySpecificData['total_slots'] as num?)?.toInt() ??
                            currentSpot.totalSlots;
                        final dynamicAvailableSlots = (data?.categorySpecificData['available_parking_slots'] as num?)?.toInt() ??
                            (data?.categorySpecificData['available_slots'] as num?)?.toInt() ??
                            currentSpot.availableSlots;

                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(Icons.directions_car_outlined, size: 20.0, color: Color(0xFF0552EB)),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      '$dynamicAvailableSlots',
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.w800,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      'Available Slots',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(height: 36.0, width: 1.0, color: cs.outline),
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(Icons.local_parking_outlined, size: 20.0, color: Color(0xFF0552EB)),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      '$dynamicTotalSlots',
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.w800,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      'Total Slots',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(height: 36.0, width: 1.0, color: cs.outline),
                              Expanded(
                                child: Column(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.farAway,
                                      width: 18.0,
                                      height: 18.0,
                                      colorFilter: const ColorFilter.mode(Color(0xFF0552EB), BlendMode.srcIn),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      effectiveDistance.isNotEmpty ? effectiveDistance : '--',
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.w800,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      'Distance',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16.0),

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
                                    : '24/7 Available',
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
                    const SizedBox(height: 4.0),

                    // Vehicles Supported Section
                    Builder(
                      builder: (context) {
                        final vehicles = (data?.supportedVehicles != null && data!.supportedVehicles.isNotEmpty)
                            ? data.supportedVehicles
                            : currentSpot.vehicleSupported;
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
                                    : (lower.contains('commercial') || lower.contains('heavy')
                                        ? Icons.local_shipping_outlined
                                        : Icons.directions_car_rounded);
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

                    // Services Offered Section (Linear Gradient Container Cards)
                    Builder(
                      builder: (context) {
                        final List<String> availableServices = [];
                        if (data?.servicesOffered.isNotEmpty == true) {
                          availableServices.addAll(data!.servicesOffered.map((s) => s.name));
                        } else if (data?.categorySpecificData['amenities'] is List) {
                          availableServices.addAll((data!.categorySpecificData['amenities'] as List).map((e) => e.toString()));
                        } else if (data?.categorySpecificData['station_highlights'] is List) {
                          availableServices.addAll((data!.categorySpecificData['station_highlights'] as List).map((e) => e.toString()));
                        }
                        if (availableServices.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Services Offered',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: availableServices.map((svc) => _buildGradientServiceTile(context, svc)).toList(),
                              ),
                            ),
                            const SizedBox(height: 24.0),
                          ],
                        );
                      },
                    ),

                    // Location Section with Map Preview
                    if (effectiveAddress.isNotEmpty || effectiveDistance.isNotEmpty) ...[
                      Text(
                        'Location',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: const SizedBox(
                              width: 140.0,
                              height: 110.0,
                              child: AppAssetImage(
                                path: AppImages.serviceLocation,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (effectiveAddress.isNotEmpty) ...[
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.bxsMap,
                                        width: 14.0,
                                        height: 14.0,
                                        colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Expanded(
                                        child: Text(
                                          effectiveAddress,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (effectiveDistance.isNotEmpty) ...[
                                  const SizedBox(height: 6.0),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.direction,
                                        width: 12.0,
                                        height: 12.0,
                                        colorFilter: ColorFilter.mode(cs.onSurfaceVariant, BlendMode.srcIn),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Text(
                                        effectiveDistance.toLowerCase().contains('away') ? effectiveDistance : '$effectiveDistance away',
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (data?.location.etaText.isNotEmpty == true) ...[
                                  const SizedBox(height: 4.0),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.fullTime,
                                        width: 12.0,
                                        height: 12.0,
                                        colorFilter: ColorFilter.mode(cs.onSurfaceVariant, BlendMode.srcIn),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Text(
                                        data!.location.etaText,
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 10.0),
                                SizedBox(
                                  height: 32.0,
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      final query = Uri.encodeComponent(effectiveAddress.isNotEmpty ? effectiveAddress : displayName);
                                      final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                                      if (await canLaunchUrl(url)) {
                                        await launchUrl(url, mode: LaunchMode.externalApplication);
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFF0552EB), width: 1.0),
                                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8.0),
                                      ),
                                    ),
                                    icon: SvgPicture.asset(
                                      AppIcons.direction,
                                      width: 13.0,
                                      height: 13.0,
                                      colorFilter: const ColorFilter.mode(Color(0xFF0552EB), BlendMode.srcIn),
                                    ),
                                    label: const Text(
                                      'Get Directions',
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0552EB),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24.0),
                    ],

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

                    CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                      context,
                      data?.supportedBrands ?? const [],
                    ),

                    // Customer Reviews Section
                    BranchDetailReviewPreviewWidget(
                      branchId: currentSpot.id,
                      branchName: displayName,
                      categorySlug: 'parking',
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
                          final query = Uri.encodeComponent('${spot.name}, ${spot.locationText}');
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

  Widget _buildGradientServiceTile(BuildContext context, String title, {IconData? iconData, String? svgPath, String? imagePath}) {
    final cs = Theme.of(context).colorScheme;
    final lower = title.toLowerCase();
    IconData effectiveIcon = iconData ?? Icons.local_parking_outlined;
    String? effectiveSvg = svgPath;
    String? effectiveImg = imagePath;

    if (effectiveSvg == null && effectiveImg == null && iconData == null) {
      if (lower.contains('cctv') || lower.contains('camera')) {
        effectiveSvg = AppIcons.cctv;
      } else if (lower.contains('ev') || lower.contains('charg')) {
        effectiveSvg = AppIcons.electrical;
      } else if (lower.contains('secur') || lower.contains('guard')) {
        effectiveSvg = AppIcons.verified;
      } else if (lower.contains('washroom') || lower.contains('toilet') || lower.contains('restroom')) {
        effectiveIcon = Icons.wc_outlined;
      } else if (lower.contains('cover') || lower.contains('roof')) {
        effectiveIcon = Icons.roofing_outlined;
      } else if (lower.contains('valet')) {
        effectiveIcon = Icons.directions_car_outlined;
      } else if (lower.contains('water') || lower.contains('air')) {
        effectiveIcon = Icons.local_car_wash_outlined;
      } else if (lower.contains('lounge') || lower.contains('wait')) {
        effectiveIcon = Icons.weekend_outlined;
      } else {
        effectiveIcon = Icons.local_parking_outlined;
      }
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 86.0),
      margin: const EdgeInsets.only(right: 10.0),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                colors: [Color(0xFF0552EB), Color(0xFF292C3D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds);
            },
            child: effectiveSvg != null
                ? SvgPicture.asset(
                    effectiveSvg,
                    width: 26.0,
                    height: 26.0,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  )
                : effectiveImg != null
                    ? Image.asset(
                        effectiveImg,
                        width: 26.0,
                        height: 26.0,
                        color: Colors.white,
                      )
                    : Icon(
                        effectiveIcon,
                        size: 26.0,
                        color: Colors.white,
                      ),
          ),
          const SizedBox(height: 4.0),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

}
