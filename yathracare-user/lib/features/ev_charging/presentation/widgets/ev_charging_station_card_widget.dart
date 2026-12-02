import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class EvChargingStationCardWidget extends ConsumerWidget {
  final EvChargingStationModel station;
  final VoidCallback? onTapDetails;
  final VoidCallback? onCallTap;
  final VoidCallback? onDirectionsTap;
  final VoidCallback? onFavoriteTap;

  const EvChargingStationCardWidget({
    super.key,
    required this.station,
    this.onTapDetails,
    this.onCallTap,
    this.onDirectionsTap,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final s = station;
    final wishlistItem = WishlistItemModel.fromEvCharging(s);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    return InkWell(
      onTap: onTapDetails,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: cs.outline,
            width: 0.8,
          ),
        ),
        padding: const EdgeInsets.all(10.0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Image with Heart Favorite Button Overlay Stack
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
                            path: s.imagePath,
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
                            isFav
                                ? Icons.favorite
                                : Icons.favorite_border_rounded,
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
                  // Title + Status Badge Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          s.name,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: s.isOpen
                              ? const Color(0xFFD7F5DD)
                              : const Color(0xFFFFDCDA),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5.0,
                              height: 5.0,
                              decoration: BoxDecoration(
                                color: s.isOpen
                                    ? const Color(0xFF00A82D)
                                    : const Color(0xFFE72A36),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              s.isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w600,
                                color: s.isOpen
                                    ? const Color(0xFF00A82D)
                                    : const Color(0xFFE72A36),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Rating & Slots Text Row
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.starGold,
                        size: 14.0,
                      ),
                      const SizedBox(width: 2.0),
                      Text(
                        '${s.rating}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        '• ${s.effectiveSlotsText}',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Location Row: Vengode, TVM (2.4 km away)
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
                          s.locationText,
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

                  // Amenities Chips Row
                  SizedBox(
                    height: 26.0,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: s.amenities.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6.0),
                      itemBuilder: (context, index) {
                        final amenity = s.amenities[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7.0, vertical: 3.0),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(color: cs.outline, width: 0.6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _getAmenityIcon(amenity, cs.onSurface),
                              const SizedBox(width: 4.0),
                              Text(
                                amenity,
                                style: TextStyle(
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.w500,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Bottom Row: Time Away Pill + Directions & Phone Call Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (s.timeAway.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9.0, vertical: 4.0),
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
                                s.timeAway,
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
                            onTap: onDirectionsTap ?? () {},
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
                            onTap: onCallTap ?? () => PhoneDialerUtil.launchDialer(context, s.phoneNumber),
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

  Widget _getAmenityIcon(String amenity, Color color) {
    final a = amenity.toLowerCase();
    if (a.contains('cafe')) {
      return AppAssetImage(
        path: AppIcons.cafe,
        width: 12.0,
        height: 12.0,
        color: color,
      );
    } else if (a.contains('parlour')) {
      return AppAssetImage(
        path: AppIcons.parlour,
        width: 12.0,
        height: 12.0,
        color: color,
      );
    } else if (a.contains('lounge') || a.contains('waiting')) {
      return AppAssetImage(
        path: AppIcons.waitingLounge,
        width: 12.0,
        height: 12.0,
        color: color,
      );
    }
    return Icon(Icons.check_circle_outline_rounded, size: 12.0, color: color);
  }
}
