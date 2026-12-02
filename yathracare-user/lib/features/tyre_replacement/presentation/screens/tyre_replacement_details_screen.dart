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
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';
import 'package:yathra_care/features/tyre_replacement/providers/tyre_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class TyreReplacementDetailsScreen extends ConsumerStatefulWidget {
  final TyreServiceModel service;

  const TyreReplacementDetailsScreen({super.key, required this.service});

  @override
  ConsumerState<TyreReplacementDetailsScreen> createState() => _TyreReplacementDetailsScreenState();
}

class _TyreReplacementDetailsScreenState extends ConsumerState<TyreReplacementDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allServices = ref.watch(tyreServicesProvider);
    final currentTab = ref.watch(currentTabProvider);

    // Get latest favorite state
    final currentService = allServices.firstWhere((s) => s.id == widget.service.id, orElse: () => widget.service);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'tyre_repair', branchId: currentService.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? currentService.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : currentService.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : currentService.reviewCount;
    final isVerified = data != null ? data.verification.isVerified : currentService.isVerified;
    final isOpen = data != null ? data.timings.isOpenNow : currentService.isOpen;
    final closesAtText = (data != null && data.timings.closesAtText.isNotEmpty)
        ? data.timings.closesAtText
        : (currentService.closesAtText.isNotEmpty ? currentService.closesAtText : (isOpen ? 'Open Today' : 'Closed'));
    final displayAddress = (data != null && data.displayAddress.isNotEmpty && data.displayAddress != 'Address unavailable')
        ? data.displayAddress
        : currentService.locationText;
    final displayDistance = (data != null && data.location.distanceText.isNotEmpty)
        ? data.location.distanceText
        : currentService.distanceText;
    final expText = (data != null && data.experienceText.isNotEmpty)
        ? data.experienceText
        : (currentService.experience.isNotEmpty ? currentService.experience : '');
    final jobsText = (data != null && data.jobsCompleted.isNotEmpty)
        ? data.jobsCompleted
        : (currentService.jobsCompleted.isNotEmpty ? currentService.jobsCompleted : '');
    final customersText = (data != null && data.customersServed.isNotEmpty && data.customersServed != '0')
        ? data.customersServed
        : '';
    final daysText = (data != null && data.timings.workingDays.isNotEmpty)
        ? data.timings.workingDays
        : (currentService.workingDays.isNotEmpty ? currentService.workingDays : '');
    final hoursText = (data != null && data.timings.workingHours.isNotEmpty)
        ? data.timings.workingHours
        : (currentService.workingHours.isNotEmpty ? currentService.workingHours : '');
    final radiusText = (data != null && data.serviceRadius.isNotEmpty)
        ? data.serviceRadius
        : '';
    final languagesText = (data != null && data.languagesKnown.isNotEmpty)
        ? data.languagesKnown
        : (currentService.languages.isNotEmpty ? currentService.languages : '');
    final supportedVehicles = (data != null && data.supportedVehicles.isNotEmpty)
        ? data.supportedVehicles
        : const <String>[];
    final supportedVehicleBrands = (data != null && data.supportedBrands.isNotEmpty)
        ? data.supportedBrands
        : currentService.supportedBrands;
    final supportedTyreBrands = (data != null && data.supportedTyreBrands.isNotEmpty)
        ? data.supportedTyreBrands
        : const <String>[];
    final servicesList = (data != null && data.servicesOffered.isNotEmpty)
        ? data.servicesOffered
        : (currentService.servicesOffered.isNotEmpty
            ? currentService.servicesOffered.map((s) => BranchServiceOfferedModel(id: '', name: s)).toList()
            : const <BranchServiceOfferedModel>[]);
    final paymentMethods = (data != null && data.paymentMethods.isNotEmpty)
        ? data.paymentMethods
        : const <String>[];
    final aboutText = (data != null && data.about.isNotEmpty)
        ? data.about
        : (currentService.aboutText.isNotEmpty ? currentService.aboutText : 'Description about Tyre Repair services');
    final phoneNumber = data?.contact.phone.isNotEmpty == true
        ? data!.contact.phone
        : currentService.phoneNumber;
    final whatsappNumber = data?.contact.whatsapp.isNotEmpty == true
        ? data!.contact.whatsapp
        : phoneNumber;

    final dummyWorkshop = WorkshopModel(
      id: currentService.id,
      name: displayName,
      rating: displayRating,
      reviewCount: displayReviewCount,
      servicesOffered: servicesList.map((s) => s.name).join(', '),
      locationText: displayAddress,
      etaText: currentService.etaText,
      distanceText: displayDistance,
      isOpen: isOpen,
      imagePath: currentService.imagePath,
      isVerified: isVerified,
      phoneNumber: phoneNumber,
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
                  text: 'Check out $displayName on Yathra Care!',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromTyre(currentService);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(tyreServicesProvider.notifier).toggleFavorite(currentService.id);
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
              // Image Gallery Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DetailImageGalleryBanner(
                  images: (data?.photos != null && data!.photos.isNotEmpty)
                      ? data.photos
                      : [currentService.imagePath],
                  title: displayName,
                  branchId: currentService.id,
                  categorySlug: 'tyre_repair',
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Title, Verified, Open/Closed Badge, Rating, Location, Time (Left) + Call & Distance (Right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left block
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + Verified checkmark + Open/Closed badge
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
                                  if (isVerified) ...[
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
                                      color: isOpen ? const Color(0xFFE2F9E5) : const Color(0xFFFFDCDA),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 6.0,
                                          color: isOpen ? const Color(0xFF06800B) : const Color(0xFFE72A36),
                                        ),
                                        const SizedBox(width: 3.0),
                                        Text(
                                          isOpen ? 'Open' : 'Closed',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: isOpen ? const Color(0xFF06800B) : const Color(0xFFE72A36),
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
                                    '$displayRating',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    ' ($displayReviewCount reviews)',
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
                                      displayDistance.isNotEmpty ? '$displayAddress ($displayDistance away)' : displayAddress,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    if (closesAtText.isNotEmpty) ...[
                                      const SizedBox(width: 8.0),
                                      const Icon(
                                        Icons.access_time_outlined,
                                        size: 13.0,
                                        color: Color(0xFFE72A36),
                                      ),
                                      const SizedBox(width: 3.0),
                                      Text(
                                        closesAtText,
                                        style: const TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFFE72A36),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8.0),

                              // Verified, Experience, Jobs & Customers Badges
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    if (isVerified) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: cs.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(6.0),
                                          border: Border.all(color: cs.outline, width: 0.8),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.verified_user_outlined, size: 12.0, color: cs.primary),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              'Verified',
                                              style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6.0),
                                    ],
                                    if (expText.isNotEmpty) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: cs.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(6.0),
                                          border: Border.all(color: cs.outline, width: 0.8),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.work_history_outlined, size: 12.0, color: cs.primary),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              expText,
                                              style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6.0),
                                    ],
                                    if (jobsText.isNotEmpty) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: cs.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(6.0),
                                          border: Border.all(color: cs.outline, width: 0.8),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.task_alt_rounded, size: 12.0, color: cs.primary),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              '$jobsText Jobs',
                                              style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6.0),
                                    ],
                                    if (customersText.isNotEmpty) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: cs.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(6.0),
                                          border: Border.all(color: cs.outline, width: 0.8),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.people_outline, size: 12.0, color: cs.primary),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              '$customersText Customers',
                                              style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Right block: Call Button + Distance away with far_away icon
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () => CategoryDetailSectionsWidget.launchPhoneDialer(phoneNumber),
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
                                  displayDistance,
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
                      aboutText,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Specifications Container Table
                    Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        children: [
                          if (expText.isNotEmpty) _buildSpecRow(context, Icons.badge_outlined, 'Experience', expText),
                          if (customersText.isNotEmpty) ...[
                            if (expText.isNotEmpty) const Divider(height: 1.0, thickness: 0.8),
                            _buildSpecRow(context, Icons.people_outline, 'Customers Served', customersText),
                          ],
                          if (jobsText.isNotEmpty) ...[
                            const Divider(height: 1.0, thickness: 0.8),
                            _buildSpecRow(context, Icons.task_alt_rounded, 'Jobs Completed', jobsText),
                          ],
                          if (daysText.isNotEmpty) ...[
                            const Divider(height: 1.0, thickness: 0.8),
                            _buildSpecRow(context, Icons.calendar_today_outlined, 'Working Days', daysText),
                          ],
                          if (hoursText.isNotEmpty) ...[
                            const Divider(height: 1.0, thickness: 0.8),
                            _buildSpecRow(context, Icons.access_time_outlined, 'Working Hours', hoursText),
                          ],
                          if (radiusText.isNotEmpty) ...[
                            const Divider(height: 1.0, thickness: 0.8),
                            _buildSpecRow(context, Icons.near_me_outlined, 'Service Radius', radiusText),
                          ],
                          if (languagesText.isNotEmpty) ...[
                            const Divider(height: 1.0, thickness: 0.8),
                            _buildSpecRow(context, Icons.translate_rounded, 'Languages', languagesText),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Services Offered Grid
                    if (servicesList.isNotEmpty) ...[
                      Text(
                        'Services Offered',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10.0,
                          crossAxisSpacing: 10.0,
                          childAspectRatio: 1.1,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: servicesList.length,
                        itemBuilder: (context, index) {
                          final serviceItem = servicesList[index];
                          return _buildDynamicServiceCard(context, serviceItem);
                        },
                      ),
                      const SizedBox(height: 24.0),
                    ],

                    // Supported Tyre Brands Section
                    CategoryDetailSectionsWidget.buildSupportedTyreBrandsSection(
                      context,
                      supportedTyreBrands,
                      title: 'Supported Tyre Brands',
                    ),

                    // Website Row
                    CategoryDetailSectionsWidget.buildWebsiteRow(context, data?.website),

                    // Details Section (Heading 'Details')
                    if (data?.categorySpecificData != null && data!.categorySpecificData.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildCategorySpecificSection(
                        context,
                        data.categorySpecificData,
                        excludedKeys: const {
                          'service_radius',
                          'years_of_experience',
                          'experience_years',
                          'languages_known',
                          'supported_tyre_brands',
                          'jobs_completed',
                          'customers_served',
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

                    // Customer Reviews section
                    BranchDetailReviewPreviewWidget(
                      branchId: currentService.id,
                      branchName: displayName,
                      categorySlug: 'tyre_repair',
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
                        final query = Uri.encodeComponent('$displayName, $displayAddress');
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

  Widget _buildDynamicServiceCard(BuildContext context, BranchServiceOfferedModel service) {
    final cs = Theme.of(context).colorScheme;
    final nameLower = service.name.toLowerCase();

    final fallbackIcon = nameLower.contains('puncture')
        ? AppIcons.punctureRepair
        : (nameLower.contains('nitrogen') || nameLower.contains('air')
            ? AppIcons.onsiteRepair
            : (nameLower.contains('replace') ? AppIcons.tyreReplacement : AppIcons.tyre));

    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (service.iconUrl != null && service.iconUrl!.isNotEmpty)
            AppAssetImage(
              path: service.iconUrl!,
              width: 26.0,
              height: 26.0,
              fit: BoxFit.contain,
            )
          else
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF0552EB), Color(0xFF0036A8)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(bounds),
              child: SvgPicture.asset(
                fallbackIcon,
                width: 26.0,
                height: 26.0,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
          const SizedBox(height: 4.0),
          Text(
            service.name,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
