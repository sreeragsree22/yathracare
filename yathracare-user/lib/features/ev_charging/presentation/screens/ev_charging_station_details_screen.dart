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
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/ev_charging/providers/ev_charging_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class DetailFeatureItem {
  final String title;
  final String? iconPath;
  final IconData? iconData;

  const DetailFeatureItem({
    required this.title,
    this.iconPath,
    this.iconData,
  });

  factory DetailFeatureItem.fromName(
    String name, {
    String? customIconPath,
    IconData? customIconData,
  }) {
    if (customIconPath != null || customIconData != null) {
      return DetailFeatureItem(
        title: name,
        iconPath: customIconPath,
        iconData: customIconData,
      );
    }
    final n = name.toLowerCase();
    if (n.contains('cafe')) {
      return DetailFeatureItem(title: name, iconPath: AppIcons.cafe);
    } else if (n.contains('parlour')) {
      return DetailFeatureItem(title: name, iconPath: AppIcons.parlour);
    } else if (n.contains('lounge') || n.contains('waiting')) {
      return DetailFeatureItem(title: name, iconPath: AppIcons.waitingLounge);
    } else if (n.contains('24') || n.contains('time') || n.contains('full')) {
      return DetailFeatureItem(title: name, iconPath: AppIcons.fulltimeService);
    } else if (n.contains('digital') ||
        n.contains('payment') ||
        n.contains('card')) {
      return DetailFeatureItem(title: name, iconPath: AppIcons.solarCardBroken);
    } else if (n.contains('washroom') ||
        n.contains('clean') ||
        n.contains('toilet')) {
      return DetailFeatureItem(
        title: name,
        iconData: Icons.clean_hands_rounded,
      );
    }
    return DetailFeatureItem(
      title: name,
      iconData: Icons.check_circle_outline_rounded,
    );
  }
}

class EvChargingStationDetailsScreen extends ConsumerStatefulWidget {
  final EvChargingStationModel station;

  const EvChargingStationDetailsScreen({super.key, required this.station});

  @override
  ConsumerState<EvChargingStationDetailsScreen> createState() =>
      _EvChargingStationDetailsScreenState();
}

class _EvChargingStationDetailsScreenState
    extends ConsumerState<EvChargingStationDetailsScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedProvider.notifier).recordView(
            itemId: widget.station.id,
            itemType: 'ev_charging',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final s = widget.station;
    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'ev_charging', branchId: s.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final photosList = (data?.photos != null && data!.photos.isNotEmpty)
        ? data.photos
        : (s.photos.isNotEmpty ? s.photos : [s.imagePath]);
    final displayName = data?.displayName ?? s.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : s.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : s.reviewCount;
    final displayAddress = (data?.location.fullAddress.isNotEmpty == true &&
            data!.location.fullAddress != 'Address unavailable')
        ? data.location.fullAddress
        : s.fullAddress;
    final displayDistance = (data?.location.distanceText.isNotEmpty == true &&
            data!.location.distanceText != 'Nearby')
        ? data.location.distanceText
        : s.distanceText;
    final phone = data?.contact.phone ?? s.phoneNumber;
    final whatsapp = data?.contact.whatsapp ?? s.whatsappNumber;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0.0,
        scrolledUnderElevation: 0.0,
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
                      'Check out ${s.name} on Yathra Care!\nLocation: ${s.fullAddress}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromEvCharging(s);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(evChargingStationsProvider.notifier).toggleFavorite(s.id);
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Image Banner with exact photo count
              DetailImageGalleryBanner(
                images: photosList,
                height: 220.0,
                title: s.name,
                branchId: s.id,
                categorySlug: 'ev_charging',
              ),
              const SizedBox(height: 16.0),

              // Title + Slots Badge Row with Gap
              Row(
                children: [
                  Flexible(
                    child: Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Builder(
                    builder: (context) {
                      final catData = data?.categorySpecificData ?? const {};
                      final apiSlotsText = catData['slots_text']?.toString().trim();
                      final rawAvail = catData['available_slots'] ?? catData['available_ev_slots'];
                      final rawTotal = catData['total_slots'] ?? catData['total_ev_slots'];
                      final int? avail = rawAvail is num ? rawAvail.toInt() : int.tryParse(rawAvail?.toString() ?? '') ?? s.availableSlots;
                      final int? tot = rawTotal is num ? rawTotal.toInt() : int.tryParse(rawTotal?.toString() ?? '') ?? s.totalSlots;

                      final String badgeText;
                      if (apiSlotsText != null && apiSlotsText.isNotEmpty) {
                        badgeText = apiSlotsText.replaceAll('Total ', '');
                      } else if (avail != null && tot != null) {
                        badgeText = '$avail Available / $tot';
                      } else {
                        badgeText = s.effectiveSlotsText.replaceAll('Total ', '');
                      }

                      if (badgeText.isEmpty) return const SizedBox.shrink();

                      final isZero = avail == 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: isZero ? const Color(0xFFFFEBEE) : const Color(0xFFE2F7E5),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          '• $badgeText',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: isZero ? const Color(0xFFD32F2F) : const Color(0xFF00A82D),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6.0),

              // Subtitle Row: Rating + Distance + Call Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.starGold, size: 16.0),
                      const SizedBox(width: 4.0),
                      Text(
                        '$displayRating ($displayReviewCount reviews)',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Icon(Icons.near_me_rounded,
                          size: 14.0, color: cs.onSurfaceVariant),
                      const SizedBox(width: 2.0),
                      Text(
                        displayDistance,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  // Circular Call Button
                  InkWell(
                    onTap: () => CategoryDetailSectionsWidget.launchPhoneDialer(phone),
                    borderRadius: BorderRadius.circular(20.0),
                    child: Container(
                      width: 36.0,
                      height: 36.0,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.phone,
                        color: cs.primary,
                        size: 18.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6.0),

              // Full Address Line
              Row(
                children: [
                  Icon(Icons.location_on_rounded,
                      size: 14.0, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4.0),
                  Expanded(
                    child: Text(
                      displayAddress,
                      style: TextStyle(
                        fontSize: 12.0,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),

              // Working Schedule (Days & Hours)
              Container(
                margin: const EdgeInsets.only(bottom: 16.0),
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

              // Dynamic EV Charging Slots Container (API-ready)
              _buildDynamicSlotsSection(context, s, data),
              const SizedBox(height: 14.0),

              // Dynamic Amenities Container (API-driven)
              Builder(
                builder: (context) {
                  final apiAmenities = (data?.categorySpecificData['amenities'] is List)
                      ? (data!.categorySpecificData['amenities'] as List).map((e) => e.toString()).toList()
                      : s.amenities;
                  if (apiAmenities.isEmpty) return const SizedBox.shrink();
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDynamicAmenitiesSection(context, apiAmenities),
                      const SizedBox(height: 14.0),
                    ],
                  );
                },
              ),

              // Dynamic Station Highlights Container (API-driven)
              Builder(
                builder: (context) {
                  final apiHighlights = (data?.categorySpecificData['station_highlights'] is List)
                      ? (data!.categorySpecificData['station_highlights'] as List).map((e) => e.toString()).toList()
                      : ((data?.categorySpecificData['highlights'] is List)
                          ? (data!.categorySpecificData['highlights'] as List).map((e) => e.toString()).toList()
                          : s.highlights);
                  if (apiHighlights.isEmpty) return const SizedBox.shrink();
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDynamicHighlightsSection(context, apiHighlights),
                      const SizedBox(height: 16.0),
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

              // Customer Reviews Section
              BranchDetailReviewPreviewWidget(
                branchId: s.id,
                branchName: displayName,
                categorySlug: 'ev_charging',
                averageRating: displayRating,
                totalReviews: displayReviewCount,
                distribution: data?.ratingSummary.distribution ?? const RatingDistributionModel(),
                reviewsPreview: data?.reviewsPreview ?? const BranchReviewsPreviewModel(),
              ),
              const SizedBox(height: 16.0),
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
                    height: 48.0,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final query = Uri.encodeComponent('${s.name}, ${s.fullAddress}');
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
                      icon: AppAssetImage(
                        path: AppIcons.direction,
                        width: 18.0,
                        height: 18.0,
                        color: cs.primary,
                      ),
                      label: Text(
                        'Directions',
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: SizedBox(
                    height: 48.0,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final clean = whatsapp.replaceAll(RegExp(r'[^\d+]'), '');
                        if (clean.isNotEmpty) {
                          final uri = Uri.parse('https://wa.me/$clean');
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        } else {
                          await const LocationService().launchWhatsapp();
                        }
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
                          fontSize: 14.0,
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
          AppBottomNavBar(
            currentIndex: currentTab,
            onTapTab: (index) {
              ref.read(currentTabProvider.notifier).state = index;
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    ),
  );
  }

  Widget _buildDynamicSlotsSection(
      BuildContext context, EvChargingStationModel s, BranchDetailsData? data) {
    final cs = Theme.of(context).colorScheme;
    final catData = data?.categorySpecificData ?? const {};
    final rawTotal = catData['total_slots'] ?? catData['total_ev_slots'];
    final rawAvailable = catData['available_slots'] ?? catData['available_ev_slots'];
    final int? total = rawTotal is num
        ? rawTotal.toInt()
        : (int.tryParse(rawTotal?.toString() ?? '') ?? s.totalSlots);
    final int? available = rawAvailable is num
        ? rawAvailable.toInt()
        : (int.tryParse(rawAvailable?.toString() ?? '') ?? s.availableSlots);
    final String effectiveSlotsText =
        catData['slots_text']?.toString().trim().isNotEmpty == true
            ? catData['slots_text'].toString().trim()
            : s.slotsText;
    final hasSlotNumbers = total != null && total > 0;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.ev_station_rounded, size: 18.0, color: cs.primary),
                  const SizedBox(width: 6.0),
                  Text(
                    'EV Charging Slots',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              if (available != null && total != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: available == 0 ? const Color(0xFFFFEBEE) : const Color(0xFFE2F7E5),
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(
                      color: available == 0 ? const Color(0xFFFFCDD2) : const Color(0xFFB5E8BD),
                      width: 0.6,
                    ),
                  ),
                  child: Text(
                    '$available / $total Available',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      color: available == 0 ? const Color(0xFFD32F2F) : const Color(0xFF00A82D),
                    ),
                  ),
                )
              else if (available != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: available == 0 ? const Color(0xFFFFEBEE) : const Color(0xFFE2F7E5),
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(
                      color: available == 0 ? const Color(0xFFFFCDD2) : const Color(0xFFB5E8BD),
                      width: 0.6,
                    ),
                  ),
                  child: Text(
                    '$available Available',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      color: available == 0 ? const Color(0xFFD32F2F) : const Color(0xFF00A82D),
                    ),
                  ),
                )
              else if (effectiveSlotsText.isNotEmpty)
                Text(
                  effectiveSlotsText,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12.0),
          if (hasSlotNumbers) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: List.generate(total, (index) {
                  final slotNum = index + 1;
                  final isSlotAvailable = available != null && slotNum <= available;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: isSlotAvailable ? const Color(0xFFEFF9F0) : cs.surface,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: isSlotAvailable ? const Color(0xFF8CE09B) : cs.outline,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSlotAvailable
                                ? Icons.check_circle_rounded
                                : Icons.access_time_filled_rounded,
                            size: 14.0,
                            color: isSlotAvailable
                                ? const Color(0xFF00A82D)
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Slot $slotNum',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                isSlotAvailable ? 'Available' : 'Occupied',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: isSlotAvailable
                                      ? const Color(0xFF00A82D)
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 15.0, color: cs.onSurfaceVariant),
                const SizedBox(width: 6.0),
                Expanded(
                  child: Text(
                    effectiveSlotsText.isNotEmpty
                        ? effectiveSlotsText
                        : 'Slot availability details currently unavailable',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDynamicAmenitiesSection(
      BuildContext context, List<String> amenities) {
    final cs = Theme.of(context).colorScheme;
    final items =
        amenities.map((a) => DetailFeatureItem.fromName(a)).toList();

    return Container(
      width: double.infinity,
      height: 109.0,
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amenities',
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 6.0),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 18.0),
                    child: _buildAmenityCircleItem(
                      context,
                      item.title,
                      iconPath: item.iconPath,
                      iconData: item.iconData,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicHighlightsSection(
      BuildContext context, List<String> highlights) {
    final cs = Theme.of(context).colorScheme;
    final items =
        highlights.map((h) => DetailFeatureItem.fromName(h)).toList();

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
          Text(
            'Station Highlights',
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 12.0),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: items.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: _buildHighlightChip(
                    context,
                    item.title,
                    iconPath: item.iconPath,
                    iconData: item.iconData,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenityCircleItem(
    BuildContext context,
    String label, {
    String? iconPath,
    IconData? iconData,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38.0,
          height: 38.0,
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
              child: iconPath != null
                  ? AppAssetImage(
                      path: iconPath,
                      width: 18.0,
                      height: 18.0,
                      color: Colors.white,
                    )
                  : Icon(iconData, color: Colors.white, size: 18.0),
            ),
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightChip(
    BuildContext context,
    String label, {
    String? iconPath,
    IconData? iconData,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: cs.outline, width: 0.6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconPath != null)
            SvgPicture.asset(
              iconPath,
              width: 14.0,
              height: 14.0,
              colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
            )
          else if (iconData != null)
            Icon(
              iconData,
              size: 14.0,
              color: cs.primary,
            ),
          const SizedBox(width: 4.0),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.0,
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
  }

}
