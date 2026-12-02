import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/drivers/data/models/driver_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class DriverCardWidget extends ConsumerWidget {
  final DriverModel service;
  final VoidCallback onTapCall;
  final VoidCallback onTapView;
  final VoidCallback? onTapFavorite;
  final VoidCallback? onTapDirection;

  const DriverCardWidget({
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

    final wishlistItem = WishlistItemModel.fromDriver(service);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    final isAvailable = service.statusText.toLowerCase() == 'available';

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
            // Image on left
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

            // Details on right
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Status Badge Row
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
                          color: isAvailable ? const Color(0xFFE2F9E5) : const Color(0xFFFFEAEA),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6.0,
                              color: isAvailable ? const Color(0xFF06800B) : AppColors.sosRed,
                            ),
                            const SizedBox(width: 3.0),
                            Text(
                              service.statusText,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: isAvailable ? const Color(0xFF06800B) : AppColors.sosRed,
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
                        '${service.rating} (${service.reviewCount})',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Icon(Icons.work_outline_rounded, color: cs.onSurfaceVariant, size: 13.0),
                      const SizedBox(width: 2.0),
                      Text(
                        service.experience,
                        style: TextStyle(
                          fontSize: 11.0,
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Expert In
                  Text(
                    'Expert In: ${service.servicesOffered.join(', ')}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6.0),

                  // Safe Driver, On-Time, Verified Badges
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        // Safe Driver
                        _buildFeatureBadge(context, AppIcons.verified, 'Safe Driver'),
                        const SizedBox(width: 6.0),
                        // On-Time
                        _buildFeatureBadge(context, AppIcons.fulltime, 'On-Time'),
                        const SizedBox(width: 6.0),
                        // Verified
                        _buildFeatureBadge(context, AppIcons.verifieddrive, 'Verified'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6.0),

                  // Distance Row above the 15-20 mins, directions and call icon row
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppIcons.bxsMap,
                        width: 12.0,
                        height: 12.0,
                        colorFilter: ColorFilter.mode(cs.onSurfaceVariant, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 3.0),
                      Text(
                        service.distanceText.contains('away') ? service.distanceText : '${service.distanceText} away',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),

                  // Bottom Action Row: ETA Tag Pill + Direction & Call Icon Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ETA Pill (15-20 mins)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0552EB),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              AppIcons.fullTime,
                              width: 10.0,
                              height: 10.0,
                              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                            ),
                            const SizedBox(width: 3.0),
                            Text(
                              service.etaText,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right side: Direction and Call Buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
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
                            onTap: onTapCall,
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

  Widget _buildFeatureBadge(BuildContext context, String iconPath, String label) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAssetImage(
            path: iconPath,
            width: 13.0,
            height: 13.0,
            color: cs.onSurface,
          ),
          const SizedBox(width: 4.0),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
