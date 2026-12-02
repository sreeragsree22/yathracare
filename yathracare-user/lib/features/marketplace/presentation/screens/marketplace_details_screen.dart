import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_vehicle_model.dart';
import 'package:yathra_care/features/marketplace/presentation/screens/marketplace_popular_vehicles_screen.dart';
import 'package:yathra_care/features/marketplace/presentation/widgets/marketplace_vehicle_card_widget.dart';
import 'package:yathra_care/features/marketplace/providers/marketplace_providers.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';

class MarketplaceDetailsScreen extends ConsumerStatefulWidget {
  final MarketplaceItemModel item;

  const MarketplaceDetailsScreen({super.key, required this.item});

  @override
  ConsumerState<MarketplaceDetailsScreen> createState() => _MarketplaceDetailsScreenState();
}

class _MarketplaceDetailsScreenState extends ConsumerState<MarketplaceDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedProvider.notifier).recordView(
            itemId: widget.item.id,
            itemType: 'marketplace',
          );
    });
  }

  Future<void> _makeCall(String phoneNumber) async {
    await CategoryDetailSectionsWidget.launchPhoneDialer(phoneNumber);
  }

  Future<void> _openWhatsapp() async {
    const LocationService().launchWhatsapp();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allItems = ref.watch(marketplaceItemsProvider);
    final currentTab = ref.watch(currentTabProvider);

    // Get current updated item state
    final currentItem = allItems.firstWhere(
      (p) => p.id == widget.item.id,
      orElse: () => widget.item,
    );

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'market_place', branchId: currentItem.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentItem.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : currentItem.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : currentItem.reviewCount;

    final dummyWorkshop = WorkshopModel(
      id: currentItem.id,
      name: currentItem.name,
      rating: currentItem.rating,
      reviewCount: currentItem.reviewCount,
      servicesOffered: currentItem.vehicleTypesAvailable.join(', '),
      locationText: currentItem.locationText,
      etaText: currentItem.etaText,
      distanceText: currentItem.distanceText,
      isOpen: currentItem.isOpen,
      imagePath: currentItem.imagePath,
      isVerified: true,
      phoneNumber: currentItem.phoneNumber,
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
                  text:
                      'Check out ${currentItem.name} on Yathra Care Marketplace! Location: ${currentItem.locationText}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromMarketplace(currentItem);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(marketplaceItemsProvider.notifier).toggleFavorite(currentItem.id);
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
              // Display Image Gallery Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DetailImageGalleryBanner(
                  images: (data?.photos != null && data!.photos.isNotEmpty)
                      ? data.photos
                      : [currentItem.imagePath],
                  title: displayName,
                  branchId: currentItem.id,
                  categorySlug: 'market_place',
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Title, Open Badge, Rating, Location, Red Time (Left) + Call Icon Button (Right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Block
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + Open Badge
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      currentItem.name,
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
                                    padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                      color: currentItem.isOpen
                                          ? const Color(0xFFE2F9E5)
                                          : const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 6.0,
                                          color: currentItem.isOpen
                                              ? const Color(0xFF06800B)
                                              : const Color(0xFFDC2626),
                                        ),
                                        const SizedBox(width: 3.0),
                                        Text(
                                          currentItem.isOpen ? 'Open' : 'Closed',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: currentItem.isOpen
                                                ? const Color(0xFF06800B)
                                                : const Color(0xFFDC2626),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Rating & Distance Row
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starGold, size: 15.0),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    '${currentItem.rating}',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '(${currentItem.reviewCount} reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w400,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  SvgPicture.asset(
                                    AppIcons.farAway,
                                    width: 12.0,
                                    height: 12.0,
                                    colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                  ),
                                  const SizedBox(width: 3.0),
                                  Text(
                                    currentItem.distanceText,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Location / Landmark Row
                              Builder(
                                builder: (context) {
                                  final locationText = (data?.location.fullAddress.isNotEmpty == true)
                                      ? data!.location.fullAddress
                                      : currentItem.locationText;
                                  final distanceText = (data?.location.distanceText.isNotEmpty == true)
                                      ? data!.location.distanceText
                                      : currentItem.distanceText;
                                  final displayLocation = distanceText.isNotEmpty
                                      ? '$locationText ($distanceText away)'
                                      : locationText;

                                  return Row(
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
                                          displayLocation,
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
                                  );
                                },
                              ),
                              const SizedBox(height: 6.0),

                              // Working Time / Opening Hours Row under Landmark
                              Builder(
                                builder: (context) {
                                  final timings = data?.timings;
                                  final String timingText;
                                  if (timings != null && timings.is24x7) {
                                    timingText = 'Open 24 Hours';
                                  } else if (timings != null && timings.closesAtText.isNotEmpty) {
                                    timingText = timings.closesAtText;
                                  } else if (timings != null && timings.workingHours.isNotEmpty) {
                                    timingText = timings.workingDays.isNotEmpty
                                        ? '${timings.workingHours} (${timings.workingDays})'
                                        : timings.workingHours;
                                  } else if (currentItem.openingHours.isNotEmpty) {
                                    timingText = currentItem.sundayHours.isNotEmpty
                                        ? '${currentItem.openingHours} | Sunday: ${currentItem.sundayHours}'
                                        : currentItem.openingHours;
                                  } else if (currentItem.workingHours.isNotEmpty) {
                                    timingText = currentItem.workingDays.isNotEmpty
                                        ? '${currentItem.workingHours} (${currentItem.workingDays})'
                                        : currentItem.workingHours;
                                  } else {
                                    timingText = '';
                                  }

                                  if (timingText.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  return Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time_outlined,
                                        size: 13.0,
                                        color: Color(0xFFE72A36),
                                      ),
                                      const SizedBox(width: 3.0),
                                      Expanded(
                                        child: Text(
                                          timingText,
                                          style: const TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFFE72A36),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Right Block: Call Icon Button & Distance
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () => _makeCall(currentItem.phoneNumber),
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
                                  currentItem.distanceText,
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

                    // About Section (Dynamic title e.g. About AutoTrust Motors)
                    Text(
                      'About ${currentItem.name}',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      currentItem.aboutText,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Working Schedule & Service Specifications Card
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
                                            (data?.timings.workingDays.isNotEmpty == true)
                                                ? data!.timings.workingDays
                                                : currentItem.workingDays,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: cs.onSurface,
                                            ),
                                            maxLines: 1,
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
                                            (data?.timings.workingHours.isNotEmpty == true)
                                                ? data!.timings.workingHours
                                                : currentItem.workingHours,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: cs.onSurface,
                                            ),
                                            maxLines: 1,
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
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            child: Divider(height: 1.0, thickness: 0.8, color: cs.outline),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(Icons.local_shipping_outlined,
                                        size: 16.0, color: Color(0xFF0552EB)),
                                    const SizedBox(width: 8.0),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Home Delivery',
                                            style: TextStyle(
                                              fontSize: 10.0,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0552EB),
                                            ),
                                          ),
                                          const SizedBox(height: 2.0),
                                          Text(
                                            currentItem.homeDeliveryAvailable
                                                ? 'Available'
                                                : 'Not Available',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: currentItem.homeDeliveryAvailable
                                                  ? const Color(0xFF06800B)
                                                  : cs.onSurface,
                                            ),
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
                                    const Icon(Icons.translate_rounded,
                                        size: 16.0, color: Color(0xFF0552EB)),
                                    const SizedBox(width: 8.0),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Languages Known',
                                            style: TextStyle(
                                              fontSize: 10.0,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0552EB),
                                            ),
                                          ),
                                          const SizedBox(height: 2.0),
                                          Text(
                                            currentItem.languagesKnown,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: cs.onSurface,
                                            ),
                                            maxLines: 1,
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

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

                    // Dynamic Supported Vehicles Section (completely hides if empty)
                    CategoryDetailSectionsWidget.buildSupportedVehiclesSection(
                      context,
                      data?.supportedVehicles ?? const [],
                    ),

                    // Dynamic Supported Brands Section (completely hides if empty)
                    CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                      context,
                      data?.supportedBrands ?? const [],
                      title: 'Brands Available',
                    ),

                    // Popular Vehicles Section (API-driven, hides if empty)
                    Builder(
                      builder: (context) {
                        final rawVehicles = data?.categorySpecificData['popular_vehicles'];
                        final List<MarketplaceVehicleModel> apiVehicles = [];
                        if (rawVehicles is List) {
                          for (int i = 0; i < rawVehicles.length; i++) {
                            final v = rawVehicles[i];
                            if (v is Map) {
                              apiVehicles.add(
                                MarketplaceVehicleModel.fromApiJson(
                                  Map<String, dynamic>.from(v),
                                  defaultId: 'pv_$i',
                                ),
                              );
                            }
                          }
                        }

                        if (apiVehicles.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Popular Vehicles',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                ),
                                if (apiVehicles.length > 2)
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => MarketplacePopularVehiclesScreen(
                                            vehicles: apiVehicles,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'View More',
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF0552EB),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8.0),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: apiVehicles.take(2).map((vehicle) {
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    child: MarketplaceVehicleCardWidget(vehicle: vehicle),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 24.0),
                          ],
                        );
                      },
                    ),

                    // Why Choose {currentItem.name}? Section
                    Text(
                      'Why choose ${currentItem.name}?',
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
                          _buildWhyChooseCard(
                              context, AppIcons.verified, 'Well maintained Vehicle'),
                          const SizedBox(width: 8.0),
                          _buildWhyChooseCard(
                              context, AppIcons.rupee, 'Best Price Guarantee'),
                          const SizedBox(width: 8.0),
                          _buildWhyChooseCard(
                              context, AppIcons.customerSupport, '24/7 Support'),
                          const SizedBox(width: 8.0),
                          _buildWhyChooseCard(context, AppIcons.truck, 'Fuel Option'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Customer Reviews Section with View More
                    BranchDetailReviewPreviewWidget(
                      branchId: currentItem.id,
                      branchName: displayName,
                      categorySlug: 'market_place',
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
                        final query = Uri.encodeComponent('${widget.item.name}, ${widget.item.locationText}');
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
                      onPressed: () => _openWhatsapp(),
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

  Widget _buildWhyChooseCard(BuildContext context, String iconPath, String label) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 92.0,
      height: 68.0,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFFCFCFCF), width: 1.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF0552EB), Color(0xFF0036A8)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(bounds),
            child: SvgPicture.asset(
              iconPath,
              width: 24.0,
              height: 24.0,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            label,
            style: TextStyle(
              fontSize: 8.0,
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

}
