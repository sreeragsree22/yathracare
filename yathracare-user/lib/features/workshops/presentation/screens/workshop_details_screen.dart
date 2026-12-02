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
import 'package:yathra_care/core/widgets/brand_tile_widget.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';

import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class WorkshopDetailsScreen extends ConsumerStatefulWidget {
  final WorkshopModel workshop;
  final String categorySlug;

  const WorkshopDetailsScreen({
    super.key,
    required this.workshop,
    this.categorySlug = 'workshop',
  });

  @override
  ConsumerState<WorkshopDetailsScreen> createState() => _WorkshopDetailsScreenState();
}

class _WorkshopDetailsScreenState extends ConsumerState<WorkshopDetailsScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedProvider.notifier).recordView(
        itemId: widget.workshop.id,
        itemType: widget.categorySlug.isNotEmpty ? widget.categorySlug : 'workshop',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final currentTab = ref.watch(currentTabProvider);
    final w = widget.workshop;
    final effectiveCategorySlug = widget.categorySlug.isNotEmpty ? widget.categorySlug : 'workshop';

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: effectiveCategorySlug, branchId: w.id),
      ),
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
              SharePlus.instance.share(ShareParams(
                  text: 'Check out ${w.name} on Yathra Care! Rating: ${w.rating} stars.'));
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromWorkshop(w);
              final isFav = ref.watch(wishlistProvider).any(
                  (i) => i.uniqueId == wishlistItem.uniqueId);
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
        child: detailsAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: cs.primary),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 48.0, color: cs.error),
                  const SizedBox(height: 12.0),
                  Text(
                    'Failed to load workshop details',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16.0),
                  ElevatedButton(
                    onPressed: () => ref.refresh(
                      categoryBranchDetailsProvider(
                        (
                          categorySlug: effectiveCategorySlug,
                          branchId: w.id,
                        ),
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (response) {
            if (!response.success || response.data == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 48.0, color: cs.onSurfaceVariant),
                      const SizedBox(height: 12.0),
                      Text(
                        'Workshop details not found.',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16.0),
                      ElevatedButton(
                        onPressed: () => ref.refresh(
                          categoryBranchDetailsProvider(
                            (
                              categorySlug: 'workshop',
                              branchId: w.id,
                            ),
                          ),
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = response.data!;
            final servicesSummaryText = data.servicesOffered.isNotEmpty
                ? data.servicesOffered.map((s) => s.name).join(', ')
                : (w.servicesOffered.isNotEmpty ? w.servicesOffered : 'Automotive Services');
            final distanceDisplay = data.location.distanceText
                .replaceAll(' away', '')
                .replaceAll('away', '')
                .trim();
            final paymentText = data.paymentMethods.isNotEmpty
                ? data.paymentMethods.join(' , ')
                : 'Cash , UPI';
            final expText = data.experienceYears > 0
                ? '${data.experienceYears}+ Years Exp'
                : 'Experienced';
            final customersText = data.customersServed.isNotEmpty && data.customersServed != '0'
                ? (data.customersServed.contains('+') || data.customersServed.toLowerCase().contains('customer')
                    ? data.customersServed
                    : '${data.customersServed}+ Customers')
                : 'Trusted by Customers';
            final hasStaff = data.staffMembers.isNotEmpty;
            final staffDisplay = hasStaff
                ? (data.staffMembers.toLowerCase().contains('staff') ? data.staffMembers : '${data.staffMembers} Staff')
                : 'Staff: N/A';

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Image Banner
                        DetailImageGalleryBanner(
                          images: data.photos.isNotEmpty ? data.photos : [w.imagePath],
                          title: data.displayName,
                          branchId: data.branchId,
                          categorySlug: effectiveCategorySlug,
                        ),
                        const SizedBox(height: 16.0),

                        // Header Row Info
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
                                          data.displayName,
                                          style: TextStyle(
                                            fontSize: 15.0,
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
                                          color: data.timings.isOpenNow
                                              ? (isDark
                                                  ? const Color(0xFF1E3A23)
                                                  : const Color(0xFFD7F5DD))
                                              : (isDark
                                                  ? const Color(0xFF3B1E1E)
                                                  : const Color(0xFFFFE0E0)),
                                          borderRadius:
                                              BorderRadius.circular(6.0),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 6.0,
                                              height: 6.0,
                                              decoration: BoxDecoration(
                                                color: data.timings.isOpenNow
                                                    ? const Color(0xFF00A82D)
                                                    : const Color(0xFFD32F2F),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              data.timings.isOpenNow
                                                  ? 'Open'
                                                  : 'Closed',
                                              style: TextStyle(
                                                fontSize: 11.0,
                                                fontWeight: FontWeight.w600,
                                                color: data.timings.isOpenNow
                                                    ? const Color(0xFF00A82D)
                                                    : const Color(0xFFD32F2F),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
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
                                            size: 16.0),
                                        const SizedBox(width: 3.0),
                                        Text(
                                          '${data.ratingSummary.averageRating} (${data.ratingSummary.reviewCount} Reviews)',
                                          style: TextStyle(
                                            fontSize: 12.0,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                        const SizedBox(width: 6.0),
                                        Text('|',
                                            style: TextStyle(
                                                color: cs.onSurfaceVariant)),
                                        const SizedBox(width: 6.0),
                                        Icon(Icons.people_outline,
                                            size: 16.0,
                                            color: cs.onSurfaceVariant),
                                        const SizedBox(width: 3.0),
                                        Text(
                                          customersText,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    servicesSummaryText,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w400,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        color: cs.onSurface,
                                        size: 14.0,
                                      ),
                                      const SizedBox(width: 4.0),
                                      Expanded(
                                        child: Text(
                                          data.location.fullAddress,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w400,
                                            color: cs.onSurface,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                InkWell(
                                  onTap: () async {
                                    final phone = data.contact.phone.isNotEmpty
                                        ? data.contact.phone
                                        : w.phoneNumber;
                                    await CategoryDetailSectionsWidget
                                        .launchPhoneDialer(phone);
                                  },
                                  borderRadius: BorderRadius.circular(22.0),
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
                                const SizedBox(height: 6.0),
                                Row(
                                  children: [
                                    AppAssetImage(
                                      path: AppIcons.farAway,
                                      width: 14.0,
                                      height: 14.0,
                                      color: cs.onSurface,
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      distanceDisplay.isNotEmpty
                                          ? distanceDisplay
                                          : 'Nearby',
                                      style: TextStyle(
                                        fontSize: 11.0,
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
                        const SizedBox(height: 16.0),

                        // Feature Highlights Box
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(Icons.access_time_outlined,
                                        color: Color(0xFF0552EB), size: 20.0),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      data.location.etaText.isNotEmpty
                                          ? data.location.etaText
                                          : '15-20 mins',
                                      style: TextStyle(
                                          fontSize: 13.0,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurface),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                  width: 1.0, height: 32.0, color: cs.outline),
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(Icons.verified_user_outlined,
                                        color: Color(0xFF0552EB), size: 20.0),
                                    const SizedBox(height: 4.0),
                                    Text(expText,
                                        style: TextStyle(
                                            fontSize: 13.0,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurface)),
                                  ],
                                ),
                              ),
                              Container(
                                  width: 1.0, height: 32.0, color: cs.outline),
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.engineering_outlined,
                                      color: Color(0xFF0552EB),
                                      size: 20.0,
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      staffDisplay,
                                      style: TextStyle(
                                          fontSize: 13.0,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurface),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20.0),

                        // Services Offered Section
                        if (data.servicesOffered.isNotEmpty) ...[
                          Text('Services Offered',
                              style: TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface)),
                          const SizedBox(height: 12.0),
                          SizedBox(
                            height: 68.0,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: data.servicesOffered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10.0),
                              itemBuilder: (context, index) {
                                final srv = data.servicesOffered[index];
                                final icon = _getServiceIcon(srv.name);
                                return _buildServiceTile(
                                    context, srv.name, icon);
                              },
                            ),
                          ),
                          const SizedBox(height: 20.0),
                        ],

                        // Vehicle Categories Section
                        if (data.supportedVehicles.isNotEmpty) ...[
                          Text(
                            'Vehicle Categories',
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
                            children: data.supportedVehicles.map((cat) {
                              final lower = cat.toLowerCase();
                              final icon = lower.contains('two') ||
                                      lower.contains('bike')
                                  ? Icons.two_wheeler
                                  : (lower.contains('three') ||
                                          lower.contains('auto')
                                      ? Icons.electric_rickshaw
                                      : (lower.contains('bus') ||
                                              lower.contains('heavy')
                                          ? Icons.directions_bus_outlined
                                          : (lower.contains('commercial') ||
                                                  lower.contains('truck')
                                              ? Icons.local_shipping_outlined
                                              : Icons
                                                  .directions_car_outlined)));
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0, vertical: 7.0),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8.0),
                                  border:
                                      Border.all(color: cs.outline, width: 0.7),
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
                          const SizedBox(height: 20.0),
                        ],

                        // Brands Section
                        if (data.supportedBrands.isNotEmpty) ...[
                          Text('Brands',
                              style: TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface)),
                          const SizedBox(height: 10.0),
                          SizedBox(
                            height: 64.0,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: data.supportedBrands.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10.0),
                              itemBuilder: (context, index) {
                                final brand = data.supportedBrands[index];
                                final icon = _getBrandIcon(brand) ??
                                    AppIcons.suzuki;
                                return _buildBrandTile(context, brand, icon);
                              },
                            ),
                          ),
                          const SizedBox(height: 20.0),
                        ],

                        // About Workshops
                        Text('About Workshops',
                            style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface)),
                        const SizedBox(height: 8.0),
                        Text(
                          data.about.isNotEmpty
                              ? data.about
                              : 'Comprehensive workshop diagnostics and multi-brand automotive services.',
                          style: TextStyle(
                            fontSize: 13.0,
                            height: 1.4,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14.0),
                        Container(
                          padding: const EdgeInsets.all(14.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.calendar_month_outlined,
                                          size: 18.0,
                                          color: cs.onSurfaceVariant),
                                      const SizedBox(width: 8.0),
                                      Text('Work Days',
                                          style: TextStyle(
                                              fontSize: 12.0,
                                              color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                  const SizedBox(width: 12.0),
                                  Text(
                                    data.timings.workingDays,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              Divider(height: 20.0, color: cs.outline),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.access_time,
                                          size: 18.0,
                                          color: cs.onSurfaceVariant),
                                      const SizedBox(width: 8.0),
                                      Text('Work Hours',
                                          style: TextStyle(
                                              fontSize: 12.0,
                                              color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                  const SizedBox(width: 12.0),
                                  Text(
                                    data.timings.workingHours,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              Divider(height: 20.0, color: cs.outline),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.payment,
                                          size: 18.0,
                                          color: cs.onSurfaceVariant),
                                      const SizedBox(width: 8.0),
                                      Text('Payment Methods',
                                          style: TextStyle(
                                              fontSize: 12.0,
                                              color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                  const SizedBox(width: 12.0),
                                  Expanded(
                                    child: Text(
                                      paymentText,
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w400,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20.0),

                        CategoryDetailSectionsWidget.buildWebsiteRow(context, data.website),

                        if (data.categorySpecificData.isNotEmpty) ...[
                          CategoryDetailSectionsWidget.buildCategorySpecificSection(
                            context,
                            data.categorySpecificData,
                          ),
                        ],

                        // Customer Reviews Section
                        BranchDetailReviewPreviewWidget(
                          branchId: data.branchId,
                          branchName: data.displayName,
                          categorySlug: effectiveCategorySlug,
                          averageRating: data.ratingSummary.averageRating,
                          totalReviews: data.ratingSummary.reviewCount,
                          distribution: data.ratingSummary.distribution,
                          reviewsPreview: data.reviewsPreview,
                          workshop: w,
                        ),
                        const SizedBox(height: 20.0),
                      ],
                    ),
                  ),
                ),

                // Fixed Action Buttons Bar (Directions & Whatsapp)
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      border:
                          Border(top: BorderSide(color: cs.outline, width: 0.8)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48.0,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final query = Uri.encodeComponent(
                                    '${data.displayName}, ${data.location.fullAddress}');
                                final url = Uri.parse(
                                    'https://www.google.com/maps/search/?api=1&query=$query');
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url,
                                      mode: LaunchMode.externalApplication);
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
                                if (data.contact.whatsapp.isNotEmpty) {
                                  await const LocationService()
                                      .launchPhoneDialer(
                                          data.contact.whatsapp);
                                } else {
                                  await const LocationService()
                                      .launchWhatsapp();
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
            );
          },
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

  String? _getBrandIcon(String brandName) {
    final b = brandName.toLowerCase();
    if (b.contains('suzuki') || b.contains('maruti')) return AppIcons.suzuki;
    if (b.contains('tata')) return AppIcons.tata;
    if (b.contains('honda')) return AppIcons.honda;
    if (b.contains('toyota')) return AppIcons.toyota;
    if (b.contains('bmw')) return AppIcons.bmw;
    if (b.contains('kia')) return AppIcons.kia;
    return null;
  }

  String? _getServiceIcon(String serviceName) {
    final s = serviceName.toLowerCase();
    if (s.contains('ac')) return AppIcons.acIcon;
    if (s.contains('engine')) return AppIcons.engine;
    if (s.contains('tyre') || s.contains('tire')) return AppIcons.tyre;
    if (s.contains('battery')) return AppIcons.battery;
    if (s.contains('electr')) return AppIcons.electrical;
    if (s.contains('wash')) return AppIcons.carWash;
    if (s.contains('oil')) return AppIcons.oilChange;
    return null;
  }

  Widget _buildBrandTile(BuildContext context, String name, String iconPath) {
    return BrandTileWidget(name: name, logoPath: iconPath);
  }

  Widget _buildServiceTile(BuildContext context, String title, [String? iconPath, IconData? iconData]) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 86.0,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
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
            child: iconPath != null
                ? AppAssetImage(
                    path: iconPath,
                    width: 26.0,
                    height: 26.0,
                    color: Colors.white,
                  )
                : Icon(iconData ?? Icons.build, color: Colors.white, size: 26.0),
          ),
          const SizedBox(height: 4.0),
          Text(
            title,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: cs.onSurface),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
