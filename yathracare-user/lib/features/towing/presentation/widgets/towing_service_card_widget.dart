import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class TowingServiceCardWidget extends ConsumerWidget {
  final TowingServiceModel service;
  final VoidCallback onCallTap;
  final VoidCallback onTapDetails;
  final VoidCallback? onFavoriteTap;

  const TowingServiceCardWidget({
    super.key,
    required this.service,
    required this.onCallTap,
    required this.onTapDetails,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final wishlistItem = WishlistItemModel.fromTowing(service);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    final cleanDistance = service.distanceText
        .replaceAll(' away', '')
        .replaceAll(' Away', '')
        .trim();

    final formattedDistance = cleanDistance.isEmpty
        ? service.locationText
        : 'Vengode, TVM ($cleanDistance away)';

    final serviceBadges = ['Car Towing', 'Bike Recovery', 'Flatbed', 'Heavy Vehicle'];

    return InkWell(
      onTap: onTapDetails,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        padding: const EdgeInsets.all(10.0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Image with Heart Favorite Button Stack
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 110.0,
                  height: 110.0,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14.0),
                        child: Container(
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
                          if (onFavoriteTap != null) onFavoriteTap!();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4.0),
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
                ),
              ),
              const SizedBox(width: 10.0),

            // Right Column Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Verified Icon Row
                  Row(
                    children: [
                      Flexible(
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
                      const SizedBox(width: 4.0),
                      const AppAssetImage(
                        path: AppIcons.verified,
                        width: 14.0,
                        height: 14.0,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Rating, Distance & Available Status Row (Wrapped in FittedBox to avoid overflow)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.starGold,
                          size: 14.0,
                        ),
                        const SizedBox(width: 2.0),
                        Text(
                          '${service.rating}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        if (cleanDistance.isNotEmpty) ...[
                          const SizedBox(width: 4.0),
                          Text(
                            '• $cleanDistance Away',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(width: 6.0),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            color: service.isAvailable
                                ? (isDark ? const Color(0xFF1E3A23) : const Color(0xFFD7F5DD))
                                : (isDark ? const Color(0xFF3B1E1E) : const Color(0xFFFCDCDC)),
                            borderRadius: BorderRadius.circular(6.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5.0,
                                height: 5.0,
                                decoration: BoxDecoration(
                                  color: service.isAvailable ? const Color(0xFF00A82D) : AppColors.sosRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                service.isAvailable ? 'Available' : 'Busy',
                                style: TextStyle(
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.w600,
                                  color: service.isAvailable ? const Color(0xFF00A82D) : AppColors.sosRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4.0),

                  // Location Row: Vengode, TVM (1.8 km away)
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: cs.onSurface,
                        size: 13.0,
                      ),
                      const SizedBox(width: 3.0),
                      Expanded(
                        child: Text(
                          formattedDistance,
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w400,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),

                  // Service Badges Row (Horizontal Scroll, text only)
                  SizedBox(
                    height: 26.0,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: serviceBadges.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6.0),
                      itemBuilder: (context, index) {
                        final badge = serviceBadges[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(color: cs.outline, width: 0.6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurface,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Bottom Row: ETA Badge + Direction Button + Call Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (service.etaText.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.access_time_filled_rounded,
                                size: 11.0,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                service.etaText,
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      Row(
                        children: [
                          // Direction Button
                          InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(20.0),
                            child: Container(
                              width: 32.0,
                              height: 32.0,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const AppAssetImage(
                                path: AppIcons.direction,
                                width: 15.0,
                                height: 15.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          // Phone Call Button
                          InkWell(
                            onTap: onCallTap ?? () => PhoneDialerUtil.launchDialer(context, service.phoneNumber),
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
    ),
  );
  }
}
