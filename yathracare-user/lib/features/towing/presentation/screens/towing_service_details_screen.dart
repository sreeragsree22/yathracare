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
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/towing/providers/towing_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class TowingServiceDetailsScreen extends ConsumerStatefulWidget {
  final TowingServiceModel service;

  const TowingServiceDetailsScreen({super.key, required this.service});

  @override
  ConsumerState<TowingServiceDetailsScreen> createState() => _TowingServiceDetailsScreenState();
}

class _TowingServiceDetailsScreenState extends ConsumerState<TowingServiceDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allServices = ref.watch(towingServicesProvider);
    final currentTab = ref.watch(currentTabProvider);

    final service = allServices.firstWhere((s) => s.id == widget.service.id, orElse: () => widget.service);

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(
        (categorySlug: 'towing', branchId: service.id),
      ),
    );
    final data = detailsAsync.valueOrNull?.data;
    final displayName = data?.displayName ?? service.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : service.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : service.reviewCount;
    final displayAddress = (data?.location.fullAddress.isNotEmpty == true &&
            data!.location.fullAddress != 'Address unavailable')
        ? data.location.fullAddress
        : service.locationText;
    final displayIsOpen = data?.timings.isOpenNow ?? service.isAvailable;
    final phone = data?.contact.phone ?? service.phoneNumber;
    final whatsapp = data?.contact.whatsapp ?? service.phoneNumber;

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
                  text: 'Check out ${service.name} for towing services at ${service.locationText}. Phone: ${service.phoneNumber}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromTowing(service);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(towingServicesProvider.notifier).toggleFavorite(service.id);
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image/Photos Banner
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: DetailImageGalleryBanner(
                        images: (data?.photos != null && data!.photos.isNotEmpty)
                            ? data.photos
                            : [service.imagePath],
                        title: displayName,
                        branchId: service.id,
                        categorySlug: 'towing',
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Description Section with Call Action Button on right side (Figma Image 2)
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
                                        const AppAssetImage(
                                          path: AppIcons.verified,
                                          width: 16.0,
                                          height: 16.0,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4.0),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star_rounded, color: AppColors.starGold, size: 15.0),
                                          const SizedBox(width: 2.0),
                                          Text(
                                            '$displayRating ($displayReviewCount reviews)',
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.w600,
                                              color: cs.onSurface,
                                            ),
                                          ),
                                          const SizedBox(width: 8.0),
                                          Text('•', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0)),
                                          const SizedBox(width: 8.0),
                                          Text(
                                            displayIsOpen ? 'Open Now' : 'Closed',
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.bold,
                                              color: displayIsOpen ? const Color(0xFF06800B) : const Color(0xFFE72A36),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on_rounded, color: cs.onSurface, size: 14.0),
                                        const SizedBox(width: 4.0),
                                        Expanded(
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Text(
                                              displayAddress,
                                              style: TextStyle(
                                                fontSize: 12.0,
                                                color: cs.onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10.0),
                              // Right block: Call Action Button & Distance text below it
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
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
                                  if (displayDistance.isNotEmpty) ...[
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
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16.0),

                          // Key Stats Box
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatItem(context, Icons.verified_user_outlined, 'License &', 'Insured'),
                                _buildDivider(context),
                                _buildStatItem(context, Icons.people_outline, 'Expert Staff', service.expertStaff),
                                _buildDivider(context),
                                _buildStatItem(context, null, 'Service Area', service.serviceArea, iconPath: AppIcons.bxsMap),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // Services Offered section
                          Text(
                            'Services',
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
                                _buildDetailServiceCircle(context, 'Car Towing', AppImages.serviceCarTowing),
                                const SizedBox(width: 18.0),
                                _buildDetailServiceCircle(context, 'Bike Recovery', AppImages.serviceBikeRecovery),
                                const SizedBox(width: 18.0),
                                _buildDetailServiceCircle(context, 'Accident Recovery', AppImages.serviceAccidentRecovery),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),



                          // Trust indicators
                          Builder(
                            builder: (context) {
                              final has24x7 = data?.categorySpecificData['has_24x7_live_support'] == true ||
                                  data?.categorySpecificData['live_support_24x7'] == true ||
                                  data?.timings.is24x7 == true;
                              final paymentMethodsList = data?.paymentMethods ?? const <String>[];
                              final hasPayment = paymentMethodsList.isNotEmpty;
                              final hasNoHiddenCharges = data?.categorySpecificData['no_hidden_charges'] == true ||
                                  data?.categorySpecificData['no_hidden_charges_guarantee'] == true;

                              final items = <Widget>[];

                              if (has24x7) {
                                items.add(
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.headset_mic_outlined, size: 20.0, color: Color(0xFF00A82D)),
                                        const SizedBox(height: 4.0),
                                        Text('24/7', style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
                                        Text('Live Support', style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (hasPayment) {
                                if (items.isNotEmpty) {
                                  items.add(Container(width: 1.0, height: 36.0, color: cs.outline));
                                }
                                items.add(
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.account_balance_wallet_outlined, size: 20.0, color: Color(0xFFFF9800)),
                                        const SizedBox(height: 4.0),
                                        Text(paymentMethodsList.join('/'),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (hasNoHiddenCharges) {
                                if (items.isNotEmpty) {
                                  items.add(Container(width: 1.0, height: 36.0, color: cs.outline));
                                }
                                items.add(
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.verified_user_outlined, size: 20.0, color: Color(0xFF7E57C2)),
                                        const SizedBox(height: 4.0),
                                        Text('No Hidden', style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
                                        Text('Charges', style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (items.isEmpty) return const SizedBox.shrink();

                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(12.0),
                                      border: Border.all(color: cs.outline, width: 0.8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: items,
                                    ),
                                  ),
                                  const SizedBox(height: 20.0),
                                ],
                              );
                            },
                          ),

                          // Working Days & Working Hours Box
                          Builder(
                            builder: (context) {
                              final effectiveWorkingDays = (data?.timings.workingDays.isNotEmpty == true)
                                  ? data!.timings.workingDays
                                  : service.workingDays;
                              final effectiveWorkingHours = (data?.timings.workingHours.isNotEmpty == true)
                                  ? data!.timings.workingHours
                                  : service.workingHours;

                              if (effectiveWorkingDays.isEmpty && effectiveWorkingHours.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(14.0),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(14.0),
                                      border: Border.all(color: cs.outline, width: 0.8),
                                    ),
                                    child: Column(
                                      children: [
                                        if (effectiveWorkingDays.isNotEmpty) ...[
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
                                                effectiveWorkingDays,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w600,
                                                  color: cs.onSurface,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        if (effectiveWorkingDays.isNotEmpty && effectiveWorkingHours.isNotEmpty)
                                          const Divider(height: 18.0),
                                        if (effectiveWorkingHours.isNotEmpty) ...[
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
                                                effectiveWorkingHours,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w600,
                                                  color: cs.onSurface,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20.0),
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
                            branchId: service.id,
                            branchName: displayName,
                            categorySlug: 'towing',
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

            // Fixed Action Buttons Bar (Directions & Whatsapp) (Image 2)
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
                          final query = Uri.encodeComponent('${service.name}, ${service.locationText}');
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

  Widget _buildStatItem(BuildContext context, IconData? icon, String line1, String line2, {String? iconPath}) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        if (iconPath != null)
          SvgPicture.asset(
            iconPath,
            width: 20.0,
            height: 20.0,
            colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
          )
        else if (icon != null)
          Icon(icon, color: cs.primary, size: 20.0),
        const SizedBox(height: 4.0),
        Text(
          line1,
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: cs.onSurface),
        ),
        Text(
          line2,
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.w800,
            color: cs.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 0.8,
      height: 36.0,
      color: cs.outline,
    );
  }

  Widget _buildDetailServiceCircle(BuildContext context, String label, String imagePath) {
    final cs = Theme.of(context).colorScheme;
    final isPng = imagePath.toLowerCase().endsWith('.png');
    final formattedLabel = label.replaceAll(' ', '\n');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64.0,
          height: 64.0,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: Border.all(color: cs.outline, width: 0.8),
          ),
          child: Center(
            child: isPng
                ? Image.asset(
                    imagePath,
                    width: 44.0,
                    height: 44.0,
                    filterQuality: FilterQuality.high,
                  )
                : SvgPicture.asset(
                    imagePath,
                    width: 36.0,
                    height: 36.0,
                  ),
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          formattedLabel,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
            height: 1.2,
          ),
        ),
      ],
    );
  }

}
