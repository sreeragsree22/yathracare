import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class AccessoryShopCardWidget extends ConsumerWidget {
  final AccessoryShopModel shop;
  final VoidCallback onTap;
  final VoidCallback onTapFavorite;
  final VoidCallback onTapCall;
  final VoidCallback onTapDirections;

  const AccessoryShopCardWidget({
    super.key,
    required this.shop,
    required this.onTap,
    required this.onTapFavorite,
    required this.onTapCall,
    required this.onTapDirections,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final wishlistItem = WishlistItemModel.fromAccessory(shop);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    final locationDisplay = shop.locationText.isNotEmpty
        ? '${shop.locationText}  (${shop.distanceText})'
        : shop.distanceText;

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
                      path: shop.imagePath,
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

            // Details on right
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Open/Closed Badge Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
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
                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: shop.isOpen ? const Color(0xFFE2F9E5) : const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 5.0,
                              color: shop.isOpen ? const Color(0xFF06800B) : const Color(0xFFE72A36),
                            ),
                            const SizedBox(width: 3.0),
                            Text(
                              shop.isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: shop.isOpen ? const Color(0xFF06800B) : const Color(0xFFE72A36),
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
                      const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                      const SizedBox(width: 2.0),
                      Text(
                        '${shop.rating}(${shop.reviewCount} reviews)',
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
                  const SizedBox(height: 4.0),

                  // Time Row (in red)
                  Builder(
                    builder: (context) {
                      final timingText = shop.closesAtText.isNotEmpty
                          ? shop.closesAtText
                          : shop.workingHours;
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

                  // Service Badges
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: shop.servicesOffered.map((srv) {
                        return Container(
                          margin: const EdgeInsets.only(right: 6.0),
                          padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Text(
                            srv,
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
                  const SizedBox(height: 8.0),

                  // Circular Action Buttons (Direction & Call)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0552EB),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: const Text(
                          '5 mins',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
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
                          child: SvgPicture.asset(
                            AppIcons.direction,
                            width: 15.0,
                            height: 15.0,
                            colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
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
      ),
    );
  }
}
