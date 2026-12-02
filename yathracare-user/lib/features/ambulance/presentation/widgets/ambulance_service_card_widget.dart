import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/ambulance/presentation/screens/ambulance_details_screen.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/customer_reviews_screen.dart';

class AmbulanceServiceCardWidget extends ConsumerWidget {
  final AmbulanceServiceModel service;
  final VoidCallback onTapCall;
  final VoidCallback onTapChat;
  final VoidCallback? onTapFavorite;
  final VoidCallback? onTapWhatsapp;

  const AmbulanceServiceCardWidget({
    super.key,
    required this.service,
    required this.onTapCall,
    required this.onTapChat,
    this.onTapFavorite,
    this.onTapWhatsapp,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final wishlistItem = WishlistItemModel.fromAmbulance(service);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    final locationDisplay = service.locationText.isNotEmpty
        ? '${service.locationText}  (${service.distanceText} away)'
        : '${service.distanceText} away';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AmbulanceDetailsScreen(service: service),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Image on the left
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Container(
                  width: 110.0,
                  height: 110.0,
                  color: cs.surface,
                  child: AppAssetImage(
                    path: service.imagePath,
                    width: 110.0,
                    height: 110.0,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 6.0,
                right: 6.0,
                child: InkWell(
                  onTap: () {
                    ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                    if (onTapFavorite != null) onTapFavorite!();
                  },
                  borderRadius: BorderRadius.circular(100.0),
                  child: Container(
                    padding: const EdgeInsets.all(5.0),
                    decoration: const BoxDecoration(
                      color: Colors.black38,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border_rounded,
                      size: 14.0,
                      color: isFav ? AppColors.sosRed : Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12.0),

          // Details on the right
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  service.name,
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4.0),

                // Rating & Available badge row
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerReviewsScreen(
                              branchId: service.id,
                              branchName: service.name,
                              categorySlug: 'ambulance',
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(4.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                          const SizedBox(width: 2.0),
                          Text(
                            '${service.rating}(${service.reviewCount} reviews)',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2F9E5),
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 6.0, color: Color(0xFF06800B)),
                          SizedBox(width: 3.0),
                          Text(
                            'Available',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF06800B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),

                // Location Row with bxs_map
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
                        locationDisplay,
                        style: TextStyle(
                          fontSize: 11.0,
                          color: cs.onSurface,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),

                // Service Badges
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: service.servicesOffered.map((srv) {
                      return Container(
                        margin: const EdgeInsets.only(right: 6.0),
                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(color: cs.outline, width: 0.8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              srv.toLowerCase().contains('icu')
                                  ? AppIcons.ambulance
                                  : srv.toLowerCase().contains('24/7')
                                      ? AppIcons.ambulance24
                                      : AppIcons.advanceheart,
                              width: 12.0,
                              height: 12.0,
                              colorFilter: ColorFilter.mode(cs.onSurfaceVariant, BlendMode.srcIn),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              srv,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10.0),

                // Bottom Action Row: ETA Tag Pill + Whatsapp & Call Circular Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ETA Pill
                    if (service.etaText.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0552EB),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              AppIcons.fullTime,
                              width: 12.0,
                              height: 12.0,
                              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              service.etaText,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Row(
                      children: [
                        // Whatsapp Circular Button (Green)
                        InkWell(
                          onTap: onTapWhatsapp ?? onTapChat,
                          borderRadius: BorderRadius.circular(20.0),
                          child: Container(
                            width: 32.0,
                            height: 32.0,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E3A23) : const Color(0xFFE8F8EE),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: SvgPicture.asset(
                              AppIcons.whatsapp,
                              width: 20.0,
                              height: 20.0,
                            ),

                          ),
                        ),
                        const SizedBox(width: 8.0),
                        // Phone Call Circular Button (Blue)
                        InkWell(
                          onTap: () => PhoneDialerUtil.launchDialer(context, service.phoneNumber),
                          borderRadius: BorderRadius.circular(20.0),
                          child: Container(
                            width: 32.0,
                            height: 32.0,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.phone,
                              color: cs.primary,
                              size: 15.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}

