import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/vehicle_details/data/models/vehicle_detail_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class VehicleDetailsCardWidget extends ConsumerWidget {
  final VehicleDetailModel service;
  final VoidCallback onTapCall;
  final VoidCallback onTapView;
  final VoidCallback? onTapFavorite;
  final VoidCallback? onTapDirection;

  const VehicleDetailsCardWidget({
    super.key,
    required this.service,
    required this.onTapCall,
    required this.onTapView,
    this.onTapFavorite,
    this.onTapDirection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    final wishlistItem = WishlistItemModel.fromVehicleDetailing(service);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    final formattedDistance = service.distanceText.contains('(')
        ? service.distanceText
        : '(${service.distanceText} away)';

    return InkWell(
      onTap: onTapView,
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
                  // Title + Open/Closed Badge Row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          service.name,
                          style: TextStyle(
                            fontSize: 14.0,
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
                          color: service.isOpen ? const Color(0xFFE2F9E5) : const Color(0xFFFFEAEA),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6.0,
                              color: service.isOpen ? const Color(0xFF06800B) : AppColors.sosRed,
                            ),
                            const SizedBox(width: 3.0),
                            Text(
                              service.isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: service.isOpen ? const Color(0xFF06800B) : AppColors.sosRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Rating Row
                  Row(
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
                  const SizedBox(height: 4.0),

                  // Location & Distance Row (bxs_map icon)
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
                          '${service.locationText}  $formattedDistance',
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
                  const SizedBox(height: 3.0),

                  // Time in red color
                  Text(
                    service.closesAtText,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFE72A36),
                    ),
                  ),
                  const SizedBox(height: 6.0),

                  // Services Offered Badges
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: service.servicesOffered.take(2).map((srv) {
                        String? iconPath;
                        final l = srv.toLowerCase();
                        if (l.contains('ceramic')) {
                          iconPath = AppIcons.ceramic;
                        } else if (l.contains('ppf') || l.contains('paint protection')) {
                          iconPath = AppIcons.ppf;
                        } else if (l.contains('paint correction')) {
                          iconPath = AppIcons.paintCorrection;
                        } else if (l.contains('tyre')) {
                          iconPath = AppIcons.tyre;
                        }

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
                              if (iconPath != null)
                                AppAssetImage(
                                  path: iconPath,
                                  width: 13.0,
                                  height: 13.0,
                                  color: cs.onSurface,
                                )
                              else
                                Icon(Icons.build_circle_outlined, size: 12.0, color: cs.onSurface),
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

                  // Bottom Action Row: ETA Tag Pill + Direction & Call Icon Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ETA Pill (5 mins)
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
                      ),
                      Row(
                        children: [
                          // Direction Button
                          InkWell(
                            onTap: onTapDirection ?? () {},
                            borderRadius: BorderRadius.circular(20.0),
                            child: Container(
                              width: 32.0,
                              height: 32.0,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: AppAssetImage(
                                path: AppIcons.direction,
                                width: 15.0,
                                height: 15.0,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          // Phone Call Button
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
