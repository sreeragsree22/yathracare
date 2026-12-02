import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class RentalCardWidget extends ConsumerWidget {
  final RentalProviderModel provider;
  final VoidCallback onTapCall;
  final VoidCallback onTapView;
  final VoidCallback onTapFavorite;
  final VoidCallback? onTapDirection;

  const RentalCardWidget({
    super.key,
    required this.provider,
    required this.onTapCall,
    required this.onTapView,
    required this.onTapFavorite,
    this.onTapDirection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final wishlistItem = WishlistItemModel.fromRental(provider);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    final locationDisplay = provider.locationText.isNotEmpty
        ? '${provider.locationText}  (${provider.distanceText} away)'
        : '${provider.distanceText} away';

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
                    color: cs.surface,
                    child: AppAssetImage(
                      path: provider.imagePath,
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
                    onTapFavorite();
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
                  // Title + Open/Closed badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          provider.name,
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
                          color: provider.isOpen ? const Color(0xFFE2F9E5) : const Color(0xFFFFEAEA),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6.0,
                              color: provider.isOpen ? const Color(0xFF06800B) : AppColors.sosRed,
                            ),
                            const SizedBox(width: 3.0),
                            Text(
                              provider.isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: provider.isOpen ? const Color(0xFF06800B) : AppColors.sosRed,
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
                        '${provider.rating}(${provider.reviewCount} reviews)',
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
                  const SizedBox(height: 3.0),

                  // Time in red color
                  Builder(
                    builder: (context) {
                      final timingText = provider.closesAtText.isNotEmpty
                          ? provider.closesAtText
                          : (provider.openingHours.isNotEmpty
                              ? provider.openingHours
                              : provider.workingHours);
                      if (timingText.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time_outlined,
                              size: 12.0,
                              color: Color(0xFFE72A36),
                            ),
                            const SizedBox(width: 3.0),
                            Expanded(
                              child: Text(
                                timingText,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFE72A36),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Vehicles Type Badges
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: provider.vehicleTypesAvailable.map((type) {
                        final isBike = type.toLowerCase().contains('bike') || type.toLowerCase().contains('scooter') || type.toLowerCase().contains('cruiser') || type.toLowerCase().contains('commuter') || type.toLowerCase().contains('sports');
                        String? categoryIconPath;
                        final typeLower = type.toLowerCase();
                        if (typeLower.contains('hatchback')) {
                          categoryIconPath = AppIcons.hatchback;
                        } else if (typeLower.contains('sedan')) {
                          categoryIconPath = AppIcons.sedan;
                        } else if (typeLower.contains('suv')) {
                          categoryIconPath = AppIcons.suv;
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
                              if (categoryIconPath != null)
                                SvgPicture.asset(
                                  categoryIconPath,
                                  width: typeLower.contains('suv') ? 9.5 : 12.0,
                                  height: typeLower.contains('suv') ? 9.5 : 12.0,
                                  colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                )
                              else
                                Icon(
                                  isBike ? Icons.motorcycle_outlined : Icons.directions_car_filled_outlined,
                                  size: 11.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              const SizedBox(width: 4.0),
                              Text(
                                type,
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

                  // Bottom Action Row: ETA Tag Pill + Direction & Call Circular Buttons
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
                              provider.etaText,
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
                          // Direction Circular Button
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
                          // Phone Call Circular Button
                          InkWell(
                            onTap: () => PhoneDialerUtil.launchDialer(context, provider.phoneNumber),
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

