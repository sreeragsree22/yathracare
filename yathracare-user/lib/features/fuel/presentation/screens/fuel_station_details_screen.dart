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
import 'package:yathra_care/features/fuel/data/models/fuel_station_model.dart';
import 'package:yathra_care/features/fuel/providers/fuel_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class FuelStationDetailsScreen extends ConsumerStatefulWidget {
  final FuelStationModel station;

  const FuelStationDetailsScreen({super.key, required this.station});

  @override
  ConsumerState<FuelStationDetailsScreen> createState() =>
      _FuelStationDetailsScreenState();
}

class _FuelStationDetailsScreenState
    extends ConsumerState<FuelStationDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedProvider.notifier).recordView(
        itemId: widget.station.id,
        itemType: 'fuel',
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final currentTab = ref.watch(currentTabProvider);
    final s = widget.station;

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'fuel', branchId: s.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? s.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : s.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : s.reviewCount;
    final displayAddress = (data?.location.fullAddress.isNotEmpty == true &&
            data!.location.fullAddress != 'Address unavailable')
        ? data.location.fullAddress
        : s.locationText;
    final displayDistance = (data?.location.distanceText.isNotEmpty == true &&
            data!.location.distanceText != 'Nearby')
        ? data.location.distanceText
        : s.distanceText;
    final displayIsOpen = data?.timings.isOpenNow ?? s.isOpen;
    final phone = data?.contact.phone ?? '+91 9847583920';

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
              SharePlus.instance.share(ShareParams(
                  text:
                      'Check out ${s.name} on Yathra Care! Location: ${s.locationText}'));
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromFuel(s);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(fuelStationsProvider.notifier).toggleFavorite(s.id);
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Photo Banner with photo count overlays
                    DetailImageGalleryBanner(
                      images: (data?.photos != null && data!.photos.isNotEmpty)
                          ? data.photos
                          : [s.imagePath],
                      title: displayName,
                      branchId: s.id,
                      categorySlug: 'fuel',
                    ),
                    const SizedBox(height: 16.0),

                    // Station Header Description Section (matching Figma Image 3)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + Open Badge Row
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName,
                                      style: TextStyle(
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                      color: displayIsOpen
                                          ? (isDark ? const Color(0xFF1E3A23) : const Color(0xFFD7F5DD))
                                          : (isDark ? const Color(0xFF3D1E1E) : const Color(0xFFFFDCDA)),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6.0,
                                          height: 6.0,
                                          decoration: BoxDecoration(
                                            color: displayIsOpen
                                                ? const Color(0xFF00A82D)
                                                : const Color(0xFFE72A36),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          displayIsOpen ? 'Open' : 'Closed',
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w600,
                                            color: displayIsOpen
                                                ? const Color(0xFF00A82D)
                                                : const Color(0xFFE72A36),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (s.preOrderFuelAvailable) ...[
                                    const SizedBox(width: 8.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0, vertical: 3.5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE5F0FF),
                                        borderRadius: BorderRadius.circular(6.0),
                                        border: Border.all(
                                            color: const Color(0xFF0552EB).withAlpha(60),
                                            width: 0.6),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.local_shipping_outlined,
                                              size: 12.0, color: Color(0xFF0552EB)),
                                          SizedBox(width: 4.0),
                                          Text(
                                            'Pre-Order Fuel Available',
                                            style: TextStyle(
                                              fontSize: 10.0,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0552EB),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6.0),

                              // Row 1: Star Rating + Map Icon (bxs_map) & Distance away
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded,
                                      color: AppColors.starGold, size: 15.0),
                                  const SizedBox(width: 3.0),
                                  Text(
                                    '$displayRating ($displayReviewCount reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 10.0),
                                  AppAssetImage(
                                    path: AppIcons.farAway,
                                    width: 14.0,
                                    height: 14.0,
                                    color: cs.onSurface,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    displayDistance.replaceAll(' away', '').replaceAll('Away', '').trim(),
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w500,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6.0),

                              // Row 2: Location icon + Full address/place
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_rounded,
                                    color: cs.onSurface,
                                    size: 14.0,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Expanded(
                                    child: Text(
                                      displayAddress,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w400,
                                        color: cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Call Action Button on right side of description section (Figma Image 3)
                        InkWell(
                          onTap: () => CategoryDetailSectionsWidget.launchPhoneDialer(phone),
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
                    const SizedBox(height: 20.0),

                    // Available Fuel Types
                    Builder(
                      builder: (context) {
                        final List<String> fuelTypes = (data?.categorySpecificData['available_fuel_types'] is List)
                            ? (data!.categorySpecificData['available_fuel_types'] as List).map((e) => e.toString()).toList()
                            : ((data?.categorySpecificData['fuel_types'] is List)
                                ? (data!.categorySpecificData['fuel_types'] as List).map((e) => e.toString()).toList()
                                : s.availableFuelTypes);
                        if (fuelTypes.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available Fuel Types',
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
                              children: fuelTypes.map((fuelType) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14.0, vertical: 10.0),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(10.0),
                                    border: Border.all(color: cs.outline, width: 0.8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.local_gas_station_rounded,
                                          size: 16.0, color: Color(0xFF0552EB)),
                                      const SizedBox(width: 8.0),
                                      Text(
                                        fuelType,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16.0),
                          ],
                        );
                      },
                    ),

                    // Working Schedule Card
                    Container(
                      padding: const EdgeInsets.all(14.0),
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
                                  size: 16.0, color: AppColors.primary),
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
                                s.workingDays,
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
                                  size: 16.0, color: AppColors.primary),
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
                                s.workingHours,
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
                    const SizedBox(height: 20.0),

                    // Amenities Section
                    Builder(
                      builder: (context) {
                        final List<String> effectiveAmenities = (data?.categorySpecificData['amenities'] is List)
                            ? (data!.categorySpecificData['amenities'] as List).map((e) => e.toString()).toList()
                            : s.amenities;
                        if (effectiveAmenities.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Amenities',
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
                                children: effectiveAmenities.map((amenity) {
                                  return _buildAmenityCircleItem(context, amenity);
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 20.0),
                          ],
                        );
                      },
                    ),

                    // Station Highlights Section
                    Builder(
                      builder: (context) {
                        final List<String> effectiveHighlights = (data?.categorySpecificData['station_highlights'] is List)
                            ? (data!.categorySpecificData['station_highlights'] as List).map((e) => e.toString()).toList()
                            : ((data?.categorySpecificData['highlights'] is List)
                                ? (data!.categorySpecificData['highlights'] as List).map((e) => e.toString()).toList()
                                : s.highlights);
                        if (effectiveHighlights.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Station Highlights',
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
                              children: effectiveHighlights.map((highlight) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0, vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(10.0),
                                    border:
                                        Border.all(color: cs.outline, width: 0.8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _buildHighlightIcon(context, highlight),
                                      const SizedBox(width: 6.0),
                                      Flexible(
                                        child: Text(
                                          highlight,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20.0),
                          ],
                        );
                      },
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

                    // Customer Reviews Section
                    BranchDetailReviewPreviewWidget(
                      branchId: s.id,
                      branchName: detailsAsync.valueOrNull?.data?.displayName ?? s.name,
                      categorySlug: 'fuel',
                      averageRating: detailsAsync.valueOrNull?.data?.ratingSummary.averageRating ?? s.rating,
                      totalReviews: detailsAsync.valueOrNull?.data?.ratingSummary.reviewCount ?? s.reviewCount,
                      distribution: detailsAsync.valueOrNull?.data?.ratingSummary.distribution ?? const RatingDistributionModel(),
                      reviewsPreview: detailsAsync.valueOrNull?.data?.reviewsPreview ?? const BranchReviewsPreviewModel(),
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Action Bar (Directions, Whatsapp, Pre-Order Fuel)
            SafeArea(
              top: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(top: BorderSide(color: cs.outline, width: 0.8)),
                ),
                child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 46.0,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final query = Uri.encodeComponent('${s.name}, ${s.locationText}');
                          final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: cs.primary, width: 1.2),
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        icon: const AppAssetImage(
                          path: AppIcons.direction,
                          width: 16.0,
                          height: 16.0,
                        ),
                        label: Text(
                          'Directions',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 46.0,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await const LocationService().launchWhatsapp();
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: cs.primary, width: 1.2),
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        icon: const AppAssetImage(
                          path: AppIcons.whatsapp,
                          width: 16.0,
                          height: 16.0,
                        ),
                        label: Text(
                          'Whatsapp',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 5,
                    child: SizedBox(
                      height: 46.0,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        icon: Icon(Icons.local_gas_station_rounded,
                            size: 18.0, color: cs.onPrimary),
                        label: Text(
                          'Pre-Order Fuel',
                          style: TextStyle(
                            fontSize: 12.5,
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
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildAmenityCircleItem(BuildContext context, String amenity) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(right: 12.0),
      child: Column(
        children: [
          Container(
            width: 46.0,
            height: 46.0,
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
                child: _getAmenityIcon(amenity, Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            amenity,
            style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: cs.onSurface),
          ),
        ],
      ),
    );
  }

  Widget _getAmenityIcon(String amenity, Color color) {
    final a = amenity.toLowerCase();
    if (a.contains('nitrogen')) {
      return SvgPicture.asset(
        AppIcons.nitrogenAir,
        width: 18.0,
        height: 18.0,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    } else if (a.contains('oil') || a.contains('change')) {
      return SvgPicture.asset(
        AppIcons.oilChange,
        width: 14.0,
        height: 14.0,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    } else if (a.contains('restroom')) {
      return Icon(Icons.wc_rounded, size: 20.0, color: color);
    } else if (a.contains('wash')) {
      return SvgPicture.asset(
        AppIcons.carWash,
        width: 18.0,
        height: 18.0,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    } else if (a.contains('air')) {
      return SvgPicture.asset(
        AppIcons.roentgenTyre,
        width: 18.0,
        height: 18.0,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    return Icon(Icons.check_circle_outline_rounded, size: 20.0, color: color);
  }

  Widget _buildHighlightIcon(BuildContext context, String highlight) {
    final cs = Theme.of(context).colorScheme;
    final h = highlight.toLowerCase();
    if (h.contains('24x7') || h.contains('24/7')) {
      return Icon(Icons.access_time_rounded, size: 14.0, color: cs.primary);
    } else if (h.contains('payment') || h.contains('digital')) {
      return SvgPicture.asset(
        AppIcons.solarCardBroken,
        width: 14.0,
        height: 14.0,
        colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
      );
    }
    return Icon(Icons.clean_hands_rounded, size: 14.0, color: cs.primary);
  }
}
