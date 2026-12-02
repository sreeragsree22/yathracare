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
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/taxi_service/providers/taxi_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class TaxiDetailsScreen extends ConsumerStatefulWidget {
  final TaxiModel taxi;

  const TaxiDetailsScreen({super.key, required this.taxi});

  @override
  ConsumerState<TaxiDetailsScreen> createState() => _TaxiDetailsScreenState();
}

class _TaxiDetailsScreenState extends ConsumerState<TaxiDetailsScreen> {
  String? _selectedVehicleId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final partner = ref.watch(taxiPartnerProvider(widget.taxi.id));

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'taxi_service', branchId: partner.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? partner.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : partner.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : 0;
    final displayAddress = (data?.location.fullAddress.isNotEmpty == true &&
            data!.location.fullAddress != 'Address unavailable')
        ? data.location.fullAddress
        : (partner.locationText.isNotEmpty ? partner.locationText : widget.taxi.locationText);
    final isVerified = data != null ? data.verification.isVerified : partner.isVerified;
    final workingDays = (data != null && data.timings.workingDays.isNotEmpty)
        ? data.timings.workingDays
        : partner.workingDays;
    final workingHours = (data != null && data.timings.workingHours.isNotEmpty)
        ? data.timings.workingHours
        : partner.workingHours;
    final supportedBrands = (data != null && data.supportedBrands.isNotEmpty)
        ? data.supportedBrands
        : const <String>[];
    final supportedVehicles = (data != null && data.supportedVehicles.isNotEmpty)
        ? data.supportedVehicles
        : const <String>[];
    final paymentMethods = (data != null && data.paymentMethods.isNotEmpty)
        ? data.paymentMethods
        : const <String>[];
    final phoneNumber = data?.contact.phone.isNotEmpty == true
        ? data!.contact.phone
        : partner.phoneNumber;
    final whatsappNumber = data?.contact.whatsapp.isNotEmpty == true
        ? data!.contact.whatsapp
        : phoneNumber;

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
                  text: 'Check out ${widget.taxi.name} on Yathra Care! Professional taxi service at $displayAddress.',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromTaxi(widget.taxi);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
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
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12.0),

                    if (data != null && data.photos.isNotEmpty) ...[
                      DetailImageGalleryBanner(
                        images: data.photos,
                        title: displayName,
                        branchId: partner.id,
                        categorySlug: 'taxi_service',
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Driver partner header card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Circular avatar image
                          Builder(
                            builder: (context) {
                              final effectiveImage = (data?.thumbnailUrl?.isNotEmpty == true)
                                  ? data!.thumbnailUrl!
                                  : ((data?.photos.isNotEmpty == true)
                                      ? data!.photos.first
                                      : (partner.imagePath.startsWith('http') ? partner.imagePath : ''));
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(100.0),
                                child: Container(
                                  width: 80.0,
                                  height: 80.0,
                                  color: cs.surfaceContainerHighest,
                                  child: effectiveImage.isNotEmpty
                                      ? AppAssetImage(
                                          path: effectiveImage,
                                          fit: BoxFit.cover,
                                        )
                                      : Icon(
                                          Icons.local_taxi_rounded,
                                          size: 40.0,
                                          color: cs.primary,
                                        ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 14.0),

                          // Partner data
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                ),
                                if (isVerified) ...[
                                  const SizedBox(height: 2.0),
                                  Text(
                                    'Verified Partner',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6.0),

                                  // Verified & Background Checked badge row
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.verified,
                                        width: 14.0,
                                        height: 14.0,
                                        colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Expanded(
                                        child: Text(
                                          'Verified & Background Checked',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w500,
                                            color: cs.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 6.0),

                                // Address / Location Row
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
                                        displayAddress,
                                        style: TextStyle(
                                          fontSize: 11.5,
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // About Section (Only display when actual provider description exists)
                    if (data != null && data.about.isNotEmpty) ...[
                      Text(
                        'About',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        data.about,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Address & Working Schedule Card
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SvgPicture.asset(
                                AppIcons.bxsMap,
                                width: 16.0,
                                height: 16.0,
                                colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                              ),
                              const SizedBox(width: 10.0),
                              Text(
                                'Address',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: Text(
                                  displayAddress,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 18.0),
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
                                workingDays,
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
                                'Working Hours / Time',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                workingHours,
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
                    const SizedBox(height: 24.0),

                    // Supported Brands Section
                    CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                      context,
                      supportedBrands,
                    ),

                    // Supported Vehicles Section
                    CategoryDetailSectionsWidget.buildSupportedVehiclesSection(
                      context,
                      supportedVehicles,
                    ),

                    // Website Row
                    CategoryDetailSectionsWidget.buildWebsiteRow(context, data?.website),

                    // Details Section
                    if (data?.categorySpecificData != null && data!.categorySpecificData.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildCategorySpecificSection(
                        context,
                        data.categorySpecificData,
                        excludedKeys: const {
                          'fleet_vehicles',
                          'taxi_vehicles',
                          'vehicles',
                          'taxi_fleet_cars',
                          'cars',
                          'fleet_cars',
                        },
                      ),
                    ],

                    // Payment Methods Row
                    if (paymentMethods.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                        context,
                        paymentMethods,
                      ),
                      const SizedBox(height: 16.0),
                    ],
                    const SizedBox(height: 24.0),

                    // Available Cars (Selectable) & Selected Car Details
                    Builder(
                      builder: (context) {
                        final catData = data?.categorySpecificData ?? const {};
                        // Single source of truth: fleet_vehicles (with compatibility aliases)
                        final rawVehicles = catData['fleet_vehicles'] ??
                            catData['taxi_vehicles'] ??
                            catData['vehicles'] ??
                            catData['taxi_fleet_cars'] ??
                            catData['cars'] ??
                            catData['fleet_cars'];
                        if (rawVehicles is! List || rawVehicles.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final List<TaxiVehicleModel> apiVehicles = [];
                        final Set<String> seenIds = {};
                        for (int i = 0; i < rawVehicles.length; i++) {
                          final item = rawVehicles[i];
                          if (item is Map) {
                            final m = Map<String, dynamic>.from(item);
                            final rawName = m['name']?.toString().trim() ?? '';
                            final rawModel = m['model_name']?.toString().trim() ?? '';
                            final name = rawName.isNotEmpty ? rawName : rawModel;
                            if (name.isEmpty) continue;

                            final rawId = m['id']?.toString().trim() ?? '';
                            final uniqueId = rawId.isNotEmpty
                                ? (seenIds.contains(rawId) ? '${rawId}_$i' : rawId)
                                : 'taxi_car_$i';
                            seenIds.add(uniqueId);

                            final rawSeats = m['seating_capacity'];
                            final int? seatingCapacity = rawSeats is num
                                ? rawSeats.toInt()
                                : int.tryParse(rawSeats?.toString() ?? '');
                            final plate = m['license_plate']?.toString().trim() ?? '';
                            final rawColor = m['color']?.toString().trim() ?? '';
                            final rawCategory = m['category']?.toString().trim() ?? '';
                            final rawType = m['vehicle_type']?.toString().trim() ?? '';
                            final rawImg = (m['image_path'] ?? m['image_url'] ?? m['photo'])?.toString().trim() ?? '';

                            apiVehicles.add(
                              TaxiVehicleModel(
                                id: uniqueId,
                                name: name,
                                modelName: rawModel,
                                rating: (m['rating'] as num?)?.toDouble() ?? displayRating,
                                licensePlate: plate,
                                category: rawCategory.isNotEmpty ? rawCategory : rawType,
                                seatingCapacity: seatingCapacity,
                                color: rawColor,
                                distanceText: m['distance_text']?.toString() ?? '',
                                isAvailable: m['is_available'] == null
                                    ? true
                                    : (m['is_available'] == true ||
                                        m['is_available'] == 1 ||
                                        m['is_available'] == 'true'),
                                imagePath: rawImg.isNotEmpty ? rawImg : widget.taxi.imagePath,
                                locationText: m['location_text']?.toString() ?? displayAddress,
                              ),
                            );
                          } else if (item is String && item.trim().isNotEmpty) {
                            final name = item.trim();
                            final uniqueId = 'taxi_car_$i';
                            seenIds.add(uniqueId);
                            apiVehicles.add(
                              TaxiVehicleModel(
                                id: uniqueId,
                                name: name,
                                rating: displayRating,
                                category: '',
                                color: '',
                                distanceText: '',
                                imagePath: widget.taxi.imagePath,
                                locationText: displayAddress,
                              ),
                            );
                          }
                        }

                        if (apiVehicles.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final selectedCar = apiVehicles.firstWhere(
                          (v) => v.id == _selectedVehicleId,
                          orElse: () => apiVehicles.first,
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available Cars (${apiVehicles.length})',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12.0),
                            SizedBox(
                              height: 112.0,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: apiVehicles.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 10.0),
                                itemBuilder: (context, index) {
                                  final car = apiVehicles[index];
                                  final isSelected = car.id == selectedCar.id;
                                  final subtitle = (car.modelName.isNotEmpty &&
                                          car.modelName.toLowerCase() != car.name.toLowerCase())
                                      ? car.modelName
                                      : car.category;

                                  return InkWell(
                                    onTap: () {
                                      setState(() {
                                        _selectedVehicleId = car.id;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(14.0),
                                    child: Container(
                                      width: 148.0,
                                      padding: const EdgeInsets.all(10.0),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? cs.primary.withAlpha(18)
                                            : cs.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(14.0),
                                        border: Border.all(
                                          color: isSelected ? cs.primary : cs.outline,
                                          width: isSelected ? 1.8 : 0.8,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(8.0),
                                                child: Container(
                                                  color: cs.surface,
                                                  padding: const EdgeInsets.all(2.0),
                                                  child: AppAssetImage(
                                                    path: car.imagePath,
                                                    width: 44.0,
                                                    height: 34.0,
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              if (isSelected)
                                                Icon(
                                                  Icons.check_circle_rounded,
                                                  size: 16.0,
                                                  color: cs.primary,
                                                ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                car.name,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected ? cs.primary : cs.onSurface,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              if (subtitle.isNotEmpty) ...[
                                                const SizedBox(height: 2.0),
                                                Text(
                                                  subtitle,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            _buildSelectedCarDetailsCard(context, selectedCar),
                            const SizedBox(height: 20.0),
                          ],
                        );
                      },
                    ),

                    // Customer Reviews Section
                    BranchDetailReviewPreviewWidget(
                      branchId: partner.id,
                      branchName: displayName,
                      categorySlug: 'taxi_service',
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

            // Fixed Action Bar (Directions & Whatsapp) (Image 2)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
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
                          final query = Uri.encodeComponent('${widget.taxi.name}, $displayAddress');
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
                          if (whatsappNumber.isNotEmpty) {
                            final cleanWa = whatsappNumber.replaceAll(RegExp(r'\D'), '');
                            final uri = Uri.parse('https://wa.me/$cleanWa');
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                              return;
                            }
                          }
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
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildSelectedCarDetailsCard(BuildContext context, TaxiVehicleModel vehicle) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final detailRows = <MapEntry<String, String>>[
      if (vehicle.modelName.isNotEmpty) MapEntry('Model', vehicle.modelName),
      if (vehicle.category.isNotEmpty) MapEntry('Category', vehicle.category),
      if (vehicle.licensePlate.isNotEmpty) MapEntry('License Plate', vehicle.licensePlate),
      if (vehicle.seatingCapacity != null && vehicle.seatingCapacity! > 0)
        MapEntry('Seating Capacity', '${vehicle.seatingCapacity} Seats'),
      if (vehicle.color.isNotEmpty) MapEntry('Colour', vehicle.color),
    ];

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
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Container(
                  padding: const EdgeInsets.all(4.0),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: cs.outline, width: 0.8),
                  ),
                  child: AppAssetImage(
                    path: vehicle.imagePath,
                    width: 76.0,
                    height: 58.0,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.name,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                      decoration: BoxDecoration(
                        color: vehicle.isAvailable
                            ? (isDark ? const Color(0xFF1E3A23) : const Color(0xFFE2F9E5))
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
                              color: vehicle.isAvailable
                                  ? const Color(0xFF06800B)
                                  : const Color(0xFFE72A36),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5.0),
                          Text(
                            vehicle.isAvailable ? 'Available' : 'Not Available',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: vehicle.isAvailable
                                  ? const Color(0xFF06800B)
                                  : const Color(0xFFE72A36),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (detailRows.isNotEmpty) ...[
            const Divider(height: 20.0),
            for (int i = 0; i < detailRows.length; i++) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    detailRows[i].key,
                    style: TextStyle(
                      fontSize: 12.0,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Flexible(
                    child: Text(
                      detailRows[i].value,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              if (i < detailRows.length - 1) const SizedBox(height: 8.0),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildVehicleCard(BuildContext context, TaxiVehicleModel vehicle) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Vehicle Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Container(
              padding: const EdgeInsets.all(4.0),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: cs.outline, width: 0.8),
              ),
              child: AppAssetImage(
                path: vehicle.imagePath,
                width: 90.0,
                height: 70.0,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 14.0),

          // Details in Middle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        vehicle.name,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    const Icon(Icons.star_rounded, color: AppColors.starGold, size: 13.0),
                    const SizedBox(width: 2.0),
                    Text(
                      '${vehicle.rating}',
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),

                // Category & details
                Text(
                  vehicle.color.isNotEmpty
                      ? '${vehicle.category} • ${vehicle.color}'
                      : vehicle.category,
                  style: TextStyle(fontSize: 11.0, color: cs.onSurface, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8.0),

          // Availability status & location pin
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: vehicle.isAvailable
                      ? (isDark ? const Color(0xFF1E3A23) : const Color(0xFFE2F9E5))
                      : (isDark ? const Color(0xFF3D1E1E) : const Color(0xFFFFDCDA)),
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5.0,
                      height: 5.0,
                      decoration: BoxDecoration(
                        color: vehicle.isAvailable
                            ? const Color(0xFF06800B)
                            : const Color(0xFFE72A36),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      vehicle.isAvailable ? 'Available' : 'Not Available',
                      style: TextStyle(
                        fontSize: 9.0,
                        fontWeight: FontWeight.w600,
                        color: vehicle.isAvailable
                            ? const Color(0xFF06800B)
                            : const Color(0xFFE72A36),
                      ),
                    ),
                  ],
                ),
              ),
              if (vehicle.isAvailable) ...[
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    AppAssetImage(
                      path: AppIcons.farAway,
                      width: 12.0,
                      height: 12.0,
                      color: cs.onSurface,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      vehicle.distanceText,
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.bold,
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
    );
  }
}
