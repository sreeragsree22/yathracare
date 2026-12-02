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
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';
import 'package:yathra_care/features/accessories/providers/accessories_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class AccessoryDetailsScreen extends ConsumerWidget {
  final AccessoryShopModel shop;

  const AccessoryDetailsScreen({
    super.key,
    required this.shop,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final shops = ref.watch(accessoryShopsProvider);
    final currentShop = shops.firstWhere((s) => s.id == shop.id, orElse: () => shop);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'accessories', branchId: currentShop.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentShop.name;
    final double shopRating = double.tryParse(currentShop.rating.replaceAll(RegExp(r'[^\d.]'), '')) ?? 4.8;
    final int shopReviews = int.tryParse(currentShop.reviewCount.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
    final double displayRating = data != null ? data.ratingSummary.averageRating : shopRating;
    final int displayReviewCount = data != null ? data.ratingSummary.reviewCount : shopReviews;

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
              SharePlus.instance.share(ShareParams(text: '${currentShop.name} - ${currentShop.locationText}\nBook premium vehicle accessories on YathraCare!'));
            },

          ),

          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromAccessory(currentShop);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(accessoryShopsProvider.notifier).toggleFavorite(currentShop.id);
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
                      : [currentShop.imagePath],
                  title: displayName,
                  branchId: currentShop.id,
                  categorySlug: 'accessories',
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Block: Title, Open Now badge, Call button + far_away distance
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
                                      displayName,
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
                                      color: (data?.timings.isOpenNow ?? currentShop.isOpen)
                                          ? const Color(0xFFE2F9E5)
                                          : const Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: Text(
                                      (data?.timings.isOpenNow ?? currentShop.isOpen) ? 'Open Now' : 'Closed',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w700,
                                        color: (data?.timings.isOpenNow ?? currentShop.isOpen)
                                            ? const Color(0xFF06800B)
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ),
                                  if (data?.verification.isVerified == true &&
                                      data!.verification.badgeText.isNotEmpty) ...[
                                    const SizedBox(width: 6.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withAlpha(25),
                                        borderRadius: BorderRadius.circular(4.0),
                                      ),
                                      child: Text(
                                        data.verification.badgeText,
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6.0),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starGold, size: 16.0),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    '$displayRating ($displayReviewCount reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),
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
                                      '${data?.location.address.isNotEmpty == true ? data!.location.fullAddress : currentShop.locationText}  (${data?.location.distanceText.isNotEmpty == true ? data!.location.distanceText : currentShop.distanceText})',
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
                                    currentShop.closesAtText,
                                    style: const TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFFE72A36),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8.0),

                              // Verified & Experience Badges Row
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    if (data?.verification.isVerified == true) ...[
                                      _buildVerifiedBadge(
                                        context,
                                        Icons.verified_outlined,
                                        data!.verification.badgeText.isNotEmpty
                                            ? data.verification.badgeText
                                            : 'Verified',
                                      ),
                                      const SizedBox(width: 12.0),
                                    ],
                                    if ((data?.experienceYears ?? 0) > 0) ...[
                                      _buildVerifiedBadge(
                                        context,
                                        Icons.work_outline,
                                        '${data!.experienceYears}+ Yrs Exp',
                                      ),
                                      const SizedBox(width: 12.0),
                                    ],
                                    if (data?.customersServed != null &&
                                        data!.customersServed.isNotEmpty &&
                                        data.customersServed != '0')
                                      _buildVerifiedBadge(
                                        context,
                                        Icons.people_outline,
                                        data.customersServed.contains('+') ||
                                                data.customersServed.toLowerCase().contains('customer')
                                            ? data.customersServed
                                            : '${data.customersServed}+ Served',
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Call Button + Distance away with far_away icon
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                final phone = (data?.contact.phone.isNotEmpty == true)
                                    ? data!.contact.phone
                                    : shop.phoneNumber;
                                CategoryDetailSectionsWidget.launchPhoneDialer(phone, context: context);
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
                                  data?.location.distanceText.isNotEmpty == true
                                      ? data!.location.distanceText
                                      : currentShop.distanceText,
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

                    // About Section
                    Text(
                      'About $displayName',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      data?.about.isNotEmpty == true
                          ? data!.about
                          : 'Auto Craft Accessories provides premium car and bike accessories, alloy wheels, detailing, seat covers, audio systems, LED lighting, ceramic coating, and custom modifications with professional installation.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    CategoryDetailSectionsWidget.buildWebsiteRow(context, data?.website),
                    const SizedBox(height: 16.0),

                    // Category-Specific Information Section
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

                    // Payment Methods Row
                    if (data?.paymentMethods != null && data!.paymentMethods.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                        context,
                        data.paymentMethods,
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Working Schedule Card
                    Container(
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined,
                                    size: 16.0, color: Color(0xFF0552EB)),
                                const SizedBox(width: 8.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Working Days',
                                        style: TextStyle(
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF0552EB),
                                        ),
                                      ),
                                      const SizedBox(height: 2.0),
                                      Text(
                                        data?.timings.workingDays.isNotEmpty == true
                                            ? data!.timings.workingDays
                                            : currentShop.workingDays,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSurface,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 0.8, height: 38.0, color: cs.outline),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_rounded,
                                    size: 16.0, color: Color(0xFF0552EB)),
                                const SizedBox(width: 8.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Working Hours',
                                        style: TextStyle(
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF0552EB),
                                        ),
                                      ),
                                      const SizedBox(height: 2.0),
                                      Text(
                                        data?.timings.is24x7 == true
                                            ? '24 Hours'
                                            : (data?.timings.workingHours.isNotEmpty == true
                                                ? data!.timings.workingHours
                                                : currentShop.workingHours),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSurface,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Vehicles Supported Section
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
                      children: (data?.supportedVehicles.isNotEmpty == true
                              ? data!.supportedVehicles
                              : currentShop.vehicleSupported)
                          .map((v) {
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

                    // Dynamic Supported Brands Section (completely hides if empty)
                    CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                      context,
                      data?.supportedBrands ?? const [],
                    ),

                    // Customer Reviews Section
                    BranchDetailReviewPreviewWidget(
                      branchId: currentShop.id,
                      branchName: displayName,
                      categorySlug: 'accessories',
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
                        final query = Uri.encodeComponent('${shop.name}, ${shop.locationText}');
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

  Widget _buildVerifiedBadge(BuildContext context, IconData icon, String text) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.0, color: cs.onSurfaceVariant),
        const SizedBox(width: 4.0),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.w500,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
