import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/parking/data/models/parking_spot_model.dart';
import 'package:yathra_care/features/parking/providers/parking_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class ParkingSpotCardWidget extends ConsumerWidget {
  final ParkingSpotModel spot;
  final VoidCallback onTap;
  final VoidCallback onTapFavorite;
  final VoidCallback onTapCall;
  final VoidCallback onTapDirections;

  const ParkingSpotCardWidget({
    super.key,
    required this.spot,
    required this.onTap,
    required this.onTapFavorite,
    required this.onTapCall,
    required this.onTapDirections,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final wishlistItem = WishlistItemModel.fromParking(spot);
    final isFav = ref.watch(wishlistProvider).any((item) => item.uniqueId == wishlistItem.uniqueId);

    final isAvailable = spot.availableSlots > 0;
    final statusColor = isAvailable ? const Color(0xFF06800B) : const Color(0xFFE72A36);
    final locationDisplay = spot.locationText.isNotEmpty
        ? '${spot.locationText}  (${spot.distanceText})'
        : spot.distanceText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row with closing time info (if available from API)
            if (spot.closesAtText.trim().isNotEmpty &&
                !spot.closesAtText.toLowerCase().contains('24/7') &&
                !spot.closesAtText.toLowerCase().contains('24x7'))
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.access_time_outlined,
                        size: 12.0,
                        color: Color(0xFFE72A36),
                      ),
                      const SizedBox(width: 3.0),
                      Text(
                        spot.closesAtText,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFE72A36),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Row(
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
                          path: spot.imagePath,
                          width: 110.0,
                          height: 110.0,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    // Favorite heart button
                    Positioned(
                      top: 6.0,
                      right: 6.0,
                      child: InkWell(
                        onTap: () {
                          ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                          ref.read(parkingSpotsProvider.notifier).toggleFavorite(spot.id);
                          onTapFavorite();
                        },
                        borderRadius: BorderRadius.circular(100.0),
                        child: Container(
                          padding: const EdgeInsets.all(5.0),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4.0,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border_rounded,
                            size: 14.0,
                            color: isFav ? AppColors.sosRed : Colors.grey,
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
                      // Title + Verified Icon + Status Pill
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    spot.name,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (spot.isVerified) ...[
                                  const SizedBox(width: 4.0),
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF0552EB),
                                    size: 16.0,
                                  ),
                                ],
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
                            '${spot.rating} (${spot.reviewCount})',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurface,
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
                      const SizedBox(height: 8.0),

                      // Amenities Chips Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: spot.amenities.map((amenity) {
                            return Container(
                              margin: const EdgeInsets.only(right: 6.0),
                              padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                              decoration: BoxDecoration(
                                color: cs.surface,
                                borderRadius: BorderRadius.circular(6.0),
                                border: Border.all(color: cs.outline, width: 0.8),
                              ),
                              child: Text(
                                amenity,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10.0),

                      // Bottom Action Row: Slots Tag + Direction & Call Circular Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0552EB),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: const Text(
                              '15–20 mins',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: onTapDirections,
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
          ],
        ),
      ),
    );
  }
}
