import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/full_screen_image_gallery_viewer.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/drivers/providers/drivers_providers.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/customer_reviews_screen.dart';
import 'package:yathra_care/core/widgets/brand_tile_widget.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:url_launcher/url_launcher.dart';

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

class DriverDetailsScreen extends ConsumerStatefulWidget {
  final String serviceId;

  const DriverDetailsScreen({super.key, required this.serviceId});

  @override
  ConsumerState<DriverDetailsScreen> createState() => _DriverDetailsScreenState();
}

class _DriverDetailsScreenState extends ConsumerState<DriverDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allServices = ref.watch(driversServicesProvider);
    final currentTab = ref.watch(currentTabProvider);

    // Get current updated model state
    final currentService = allServices.firstWhere((s) => s.id == widget.serviceId);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'drivers', branchId: currentService.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentService.name;

    final List<String> effectivePhotos = (data?.photos != null && data!.photos.isNotEmpty)
        ? data.photos
        : (data?.thumbnailUrl?.isNotEmpty == true
            ? [data!.thumbnailUrl!]
            : (currentService.imagePath.isNotEmpty ? [currentService.imagePath] : const []));

    final String effectiveThumbnail = (data?.thumbnailUrl?.isNotEmpty == true)
        ? data!.thumbnailUrl!
        : (effectivePhotos.isNotEmpty ? effectivePhotos.first : currentService.imagePath);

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

    final isAvailable = currentService.statusText.toLowerCase() == 'available';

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
                  text: 'Check out driver ${currentService.name} on Yathra Care! Location: ${currentService.locationText}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromDriver(currentService);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(driversServicesProvider.notifier).toggleFavorite(currentService.id);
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
              // Image gallery banner (Dynamic image count display)
              // Top Card (Photo on left, details on right)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: cs.outline, width: 0.8),
                  ),
                  child: Stack(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left: Photo Stack
                          GestureDetector(
                            onTap: effectivePhotos.isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => FullScreenImageGalleryViewer(
                                          images: effectivePhotos,
                                          initialIndex: 0,
                                          title: displayName,
                                        ),
                                      ),
                                    );
                                  },
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14.0),
                                  child: AppAssetImage(
                                    path: effectiveThumbnail,
                                    width: 110.0,
                                    height: 110.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                if (effectivePhotos.isNotEmpty)
                                  Positioned(
                                    bottom: 6.0,
                                    left: 6.0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(160),
                                        borderRadius: BorderRadius.circular(10.0),
                                      ),
                                      child: Text(
                                        '1/${effectivePhotos.length}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12.0),

                          // Right: Details Column
                          Expanded(
                            child: SizedBox(
                              height: 140.0,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Name, Verified and status badge
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          currentService.name,
                                          style: TextStyle(
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                      if (currentService.isVerified) ...[
                                        const SizedBox(width: 4.0),
                                        const AppAssetImage(
                                          path: AppIcons.verified,
                                          width: 14.0,
                                          height: 14.0,
                                        ),
                                      ],
                                      const SizedBox(width: 6.0),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 1.5),
                                        decoration: BoxDecoration(
                                          color: isAvailable ? const Color(0xFFE2F9E5) : const Color(0xFFFFEAEA),
                                          borderRadius: BorderRadius.circular(4.0),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.circle, size: 5.0, color: isAvailable ? const Color(0xFF06800B) : AppColors.sosRed),
                                            const SizedBox(width: 2.0),
                                            Text(
                                              currentService.statusText,
                                              style: TextStyle(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w700,
                                                color: isAvailable ? const Color(0xFF06800B) : AppColors.sosRed,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Rating
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                      const SizedBox(width: 2.0),
                                      Text(
                                        '${currentService.rating} (${currentService.reviewCount} reviews)',
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w500,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Place
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.bxsMap,
                                        width: 12.0,
                                        height: 12.0,
                                        colorFilter: ColorFilter.mode(cs.onSurfaceVariant, BlendMode.srcIn),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Expanded(
                                        child: Text(
                                          currentService.locationText,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            color: cs.onSurfaceVariant,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // ETA & Distance text
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time_outlined, size: 12.0, color: Color(0xFF0552EB)),
                                      const SizedBox(width: 4.0),
                                      Text(
                                        '${currentService.etaText} | ${currentService.distanceText} away',
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Years Exp
                                  Row(
                                    children: [
                                      Icon(Icons.work_outline_rounded, size: 12.0, color: cs.onSurfaceVariant),
                                      const SizedBox(width: 4.0),
                                      Text(
                                        currentService.experience,
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          color: cs.onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Verified Driver checkmark and text
                                  Row(
                                    children: [
                                      AppAssetImage(
                                        path: AppIcons.verifieddrive,
                                        width: 12.0,
                                        height: 12.0,
                                        color: cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4.0),
                                      Text(
                                        'Verified Driver',
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          color: cs.onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Positioned Call Circular Button at bottom right of the container
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: () async {
                            final url = Uri.parse('tel:${currentService.phoneNumber}');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            }
                          },
                          borderRadius: BorderRadius.circular(20.0),
                          child: Container(
                            width: 38.0,
                            height: 38.0,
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
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Three boxes container in blue colour (Safe & Trusted, On-Time, Clean & Hygiene)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: const Color(0xFF0552EB), width: 1.0),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(child: _buildDetailsFeatureBox(context, AppIcons.verified, 'Safe & Trusted', 'Background Verified')),
                          Container(width: 0.8, height: 40.0, color: cs.outline),
                          Expanded(child: _buildDetailsFeatureBox(context, AppIcons.fulltime, 'On-Time service', 'Punctual & reliable')),
                          Container(width: 0.8, height: 40.0, color: cs.outline),
                          Expanded(child: _buildDetailsFeatureBox(context, AppIcons.localride, 'Clean & Hygiene', 'Neat & Comfortable')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // About section
                    Text(
                      'About ${currentService.name}',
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
                    const SizedBox(height: 20.0),

                    // Specifications Container Box (2 rows)
                    Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildGridItem(context, 'Driving Experience', currentService.experience)),
                              Container(width: 0.8, height: 60.0, color: cs.outline),
                              Expanded(child: _buildGridItem(context, 'Age', currentService.age)),
                              Container(width: 0.8, height: 60.0, color: cs.outline),
                              Expanded(child: _buildGridItem(context, 'Gender', currentService.gender)),
                            ],
                          ),
                          Divider(height: 1.0, color: cs.outline, thickness: 0.8),
                          Row(
                            children: [
                              Expanded(child: _buildGridItem(context, 'Availability', currentService.availabilityType)),
                              Container(width: 0.8, height: 60.0, color: cs.outline),
                              Expanded(flex: 2, child: _buildGridItem(context, 'Languages Known', currentService.languages)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Working Schedule
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined, size: 16.0, color: Color(0xFF0552EB)),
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
                                        currentService.workingDays,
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
                          Container(width: 0.8, height: 40.0, color: cs.outline),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_rounded, size: 16.0, color: Color(0xFF0552EB)),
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
                                        currentService.workingHours,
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
                    ),
                    const SizedBox(height: 20.0),

                    // Supported Brands Section
                    Text(
                      'Brands Experienced / Supported',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    SizedBox(
                      height: 68.0,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: const [
                          BrandTileWidget(name: 'Suzuki', logoPath: AppIcons.suzuki),
                          SizedBox(width: 10.0),
                          BrandTileWidget(name: 'Tata', logoPath: AppIcons.tata),
                          SizedBox(width: 10.0),
                          BrandTileWidget(name: 'Honda', logoPath: AppIcons.honda),
                          SizedBox(width: 10.0),
                          BrandTileWidget(name: 'Toyota', logoPath: AppIcons.toyota),
                          SizedBox(width: 10.0),
                          BrandTileWidget(name: 'BMW', logoPath: AppIcons.bmw),
                          SizedBox(width: 10.0),
                          BrandTileWidget(name: 'Kia', logoPath: AppIcons.kia),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Vehicle Categories Section
                    if (currentService.vehicleCategories.isNotEmpty) ...[
                      Text(
                        'Vehicle Categories',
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
                        children: currentService.vehicleCategories.map((cat) {
                          final lower = cat.toLowerCase();
                          final icon = lower.contains('two') || lower.contains('bike')
                              ? Icons.two_wheeler
                              : (lower.contains('three') || lower.contains('auto')
                                  ? Icons.electric_rickshaw
                                  : (lower.contains('bus') || lower.contains('heavy')
                                      ? Icons.directions_bus_outlined
                                      : (lower.contains('truck') || lower.contains('commercial')
                                          ? Icons.local_shipping_outlined
                                          : Icons.directions_car_outlined)));
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(color: cs.outline, width: 0.7),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, size: 15.0, color: cs.primary),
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
                    ],

                    // Services Offered (With Linear Gradient Icons)
                    Text(
                      'Services Offered',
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
                          _buildServiceOfferedItem(context, AppIcons.localride, 'Local Rides'),
                          const SizedBox(width: 10.0),
                          _buildServiceOfferedItem(context, AppIcons.outstation, 'Outstation'),
                          const SizedBox(width: 10.0),
                          _buildServiceOfferedItem(context, AppIcons.airport, 'Airport Drop'),
                          const SizedBox(width: 10.0),
                          _buildServiceOfferedItem(context, AppIcons.cooperate, 'Cooperate Rides'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Customer Reviews
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Customer Reviews',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(width: 6.0),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${currentService.rating} ',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '(${currentService.reviewCount} Reviews)',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CustomerReviewsScreen(workshop: dummyWorkshop),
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
                    const SizedBox(height: 10.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _buildRatingBar(context, 5, 0.96, '96%'),
                              _buildRatingBar(context, 4, 0.03, '3%'),
                              _buildRatingBar(context, 3, 0.01, '1%'),
                              _buildRatingBar(context, 2, 0.00, '0%'),
                              _buildRatingBar(context, 1, 0.00, '0%'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          flex: 6,
                          child: Container(
                            padding: const EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(100.0),
                                      child: const SizedBox(
                                        width: 28.0,
                                        height: 28.0,
                                        child: AppAssetImage(
                                          path: AppImages.mechanicAvatar,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Alex Thomas',
                                            style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.bold, color: cs.onSurface),
                                          ),
                                          Text(
                                            '10 days ago',
                                            style: TextStyle(fontSize: 9.0, color: cs.onSurfaceVariant),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6.0),
                                const Row(
                                  children: [
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
                                  ],
                                ),
                                const SizedBox(height: 6.0),
                                Text(
                                  'Very Professional and quick service . Fixed the issue perfectly.',
                                  style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant, height: 1.3),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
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
                        final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(currentService.locationText)}');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url);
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
                        const LocationService().launchWhatsapp();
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
    );
  }

  Widget _buildDetailsFeatureBox(BuildContext context, String iconPath, String label, String subtext) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppAssetImage(
          path: iconPath,
          width: 20.0,
          height: 20.0,
          color: const Color(0xFF0552EB),
        ),
        const SizedBox(height: 6.0),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2.0),
        Text(
          subtext,
          style: TextStyle(
            fontSize: 8.5,
            color: cs.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildServiceOfferedItem(BuildContext context, String iconPath, String label) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                colors: [Color(0xFF0552EB), Color(0xFF292C3D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds);
            },
            child: AppAssetImage(
              path: iconPath,
              width: 22.0,
              height: 22.0,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8.0),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildGridItem(BuildContext context, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0552EB),
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(BuildContext context, int starVal, double progress, String pct) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$starVal', style: const TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold)),
          const SizedBox(width: 4.0),
          const Icon(Icons.star_rounded, color: AppColors.starGold, size: 10.0),
          const SizedBox(width: 6.0),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: SizedBox(
                height: 5.0,
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFFF2F2F2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0552EB)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          Text(
            pct,
            style: TextStyle(fontSize: 9.0, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
