import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/ambulance/providers/ambulance_providers.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class AmbulanceDetailsScreen extends ConsumerStatefulWidget {
  final AmbulanceServiceModel service;

  const AmbulanceDetailsScreen({super.key, required this.service});

  @override
  ConsumerState<AmbulanceDetailsScreen> createState() =>
      _AmbulanceDetailsScreenState();
}

class _AmbulanceDetailsScreenState extends ConsumerState<AmbulanceDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allServices = ref.watch(ambulanceServicesProvider);
    final currentTab = ref.watch(currentTabProvider);

    final service = allServices.firstWhere(
      (s) => s.id == widget.service.id,
      orElse: () => widget.service,
    );

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'ambulance', branchId: service.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? service.name;
    final displayRating =
        data != null ? data.ratingSummary.averageRating : service.rating;
    final displayReviewCount =
        data != null ? data.ratingSummary.reviewCount : service.reviewCount;
    final displayAddress = (data?.location.fullAddress.isNotEmpty == true &&
            data!.location.fullAddress != 'Address unavailable')
        ? data.location.fullAddress
        : service.locationText;
    final displayIsOpen = data?.timings.isOpenNow ?? service.isAvailable;
    final phone = (data?.contact.phone.isNotEmpty == true)
        ? data!.contact.phone
        : (service.phoneNumber.isNotEmpty ? service.phoneNumber : '');
    final whatsapp = (data?.contact.whatsapp.isNotEmpty == true)
        ? data!.contact.whatsapp
        : phone;

    final cleanDistance = service.distanceText
        .replaceAll(' away', '')
        .replaceAll(' Away', '')
        .trim();
    final displayDistance = (data?.location.distanceText.isNotEmpty == true &&
            data!.location.distanceText != 'Nearby')
        ? data.location.distanceText
        : cleanDistance;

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
                      'Emergency Ambulance Service: ${service.name} at ${service.locationText}. Phone: $phone',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromAmbulance(service);
              final isFav = ref.watch(wishlistProvider).any((i) =>
                  i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref
                      .read(wishlistProvider.notifier)
                      .toggleFavorite(wishlistItem);
                  ref
                      .read(ambulanceServicesProvider.notifier)
                      .toggleFavorite(service.id);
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
                    // Top Hero Banner preserving local mock image
                    DetailImageGalleryBanner(
                      images: (data?.photos != null && data!.photos.isNotEmpty)
                          ? data.photos
                          : [service.imagePath],
                      title: displayName,
                      branchId: service.id,
                      categorySlug: 'ambulance',
                    ),
                    const SizedBox(height: 16.0),

                    // Header Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: TextStyle(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              if (data?.legalName != null &&
                                  data!.legalName!.isNotEmpty &&
                                  data.legalName != displayName) ...[
                                const SizedBox(height: 2.0),
                                Text(
                                  data.legalName!,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6.0),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: AppColors.starGold,
                                    size: 16.0,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    '$displayRating ($displayReviewCount Reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  if (data?.verification.isVerified == true) ...[
                                    const SizedBox(width: 8.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6.0, vertical: 2.0),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE2F9E5),
                                        borderRadius:
                                            BorderRadius.circular(4.0),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.verified,
                                            size: 11.0,
                                            color: Color(0xFF06800B),
                                          ),
                                          const SizedBox(width: 3.0),
                                          Text(
                                            data!.verification.badgeText.isNotEmpty
                                                ? data.verification.badgeText
                                                : 'Verified',
                                            style: const TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF06800B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: displayIsOpen
                                ? const Color(0xFFE2F9E5)
                                : cs.errorContainer,
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Text(
                            displayIsOpen ? 'Available' : 'Unavailable',
                            style: TextStyle(
                              color: displayIsOpen
                                  ? const Color(0xFF06800B)
                                  : cs.onErrorContainer,
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),

                    // Distance & ETA Row
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppIcons.bxsMap,
                          width: 14.0,
                          height: 14.0,
                          colorFilter:
                              ColorFilter.mode(cs.primary, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          '$displayDistance  •  ${data?.location.etaText.isNotEmpty == true ? data!.location.etaText : service.etaText}',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // Quick CTAs: Call, WhatsApp, Directions
                    Row(
                      children: [
                        if (phone.isNotEmpty) ...[
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => CategoryDetailSectionsWidget.launchPhoneDialer(phone),
                              icon: const Icon(Icons.phone, size: 16.0),
                              label: const Text('Call', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                        ],
                        if (whatsapp.isNotEmpty) ...[
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final cleanWa =
                                    whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
                                final uri =
                                    Uri.parse('https://wa.me/$cleanWa');
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri,
                                      mode: LaunchMode.externalApplication);
                                }
                              },
                              icon: SvgPicture.asset(
                                AppIcons.whatsapp,
                                width: 16.0,
                                height: 16.0,
                              ),
                              label: const Text('WhatsApp', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF25D366),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                        ],
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              const LocationService().launchMapApp(
                                data?.location.latitude ?? 0.0,
                                data?.location.longitude ?? 0.0,
                              );
                            },
                            icon: const Icon(Icons.directions, size: 16.0),
                            label: const Text('Directions', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: cs.primary,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20.0),

                    // Address Card
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.location_on,
                                  size: 16.0, color: cs.primary),
                              const SizedBox(width: 6.0),
                              Text(
                                'Base Location & Dispatch Hub',
                                style: TextStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            displayAddress,
                            style: TextStyle(
                              fontSize: 12.0,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          if (data?.location.landmark != null &&
                              data!.location.landmark!.isNotEmpty) ...[
                            const SizedBox(height: 4.0),
                            Text(
                              'Landmark: ${data.location.landmark}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Timings & Availability
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.access_time_rounded,
                                  size: 16.0, color: cs.primary),
                              const SizedBox(width: 8.0),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data?.timings.workingDaysText ?? 'All Days (24/7)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    data?.timings.workingHoursText ?? 'Open 24 Hours',
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (data?.timings.closesAtText.isNotEmpty == true)
                            Text(
                              data!.timings.closesAtText,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w500,
                                color: cs.primary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Services Offered
                    Text(
                      'Emergency Services Offered',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: (data?.servicesOffered.isNotEmpty == true
                              ? data!.servicesOffered.map((s) => s.name).toList()
                              : service.servicesOffered)
                          .map((srv) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Text(
                            srv,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurface,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16.0),

                    // About
                    if (data?.about.isNotEmpty == true) ...[
                      Text(
                        'About Service',
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        data!.about,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16.0),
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

                    // Customer Reviews preview
                    if (data != null)
                      BranchDetailReviewPreviewWidget(
                        branchId: data.id,
                        branchName: data.displayName,
                        categorySlug: 'ambulance',
                        averageRating: data.ratingSummary.averageRating,
                        totalReviews: data.ratingSummary.reviewCount,
                        distribution: data.ratingSummary.distribution,
                        reviewsPreview: data.reviewsPreview,
                      )
                    else
                      BranchDetailReviewPreviewWidget(
                        branchId: service.id,
                        branchName: service.name,
                        categorySlug: 'ambulance',
                        averageRating: service.rating,
                        totalReviews: service.reviewCount,
                        distribution: const RatingDistributionModel(),
                        reviewsPreview: const BranchReviewsPreviewModel(),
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
}
