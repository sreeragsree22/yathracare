import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/marketplace/providers/marketplace_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class MarketplaceCardWidget extends ConsumerWidget {
  final MarketplaceItemModel item;
  final VoidCallback onTap;

  const MarketplaceCardWidget({
    super.key,
    required this.item,
    required this.onTap,
  });

  Future<void> _makeCall(BuildContext context, String phoneNumber) async {
    await PhoneDialerUtil.launchDialer(context, phoneNumber);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final wishlistItem = WishlistItemModel.fromMarketplace(item);
    final isFavorite = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Showroom Image Stack with Heart Button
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
                            path: item.imagePath,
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
                          ref.read(marketplaceItemsProvider.notifier).toggleFavorite(item.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4.0),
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
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? AppColors.sosRed : Colors.grey,
                            size: 14.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
              const SizedBox(width: 12.0),

            // Right Info Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Open/Closed Badge Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: item.isOpen ? const Color(0xFFE2F9E5) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6.0,
                              color: item.isOpen ? const Color(0xFF06800B) : const Color(0xFFDC2626),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              item.isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: item.isOpen ? const Color(0xFF06800B) : const Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3.0),

                  // Rating Row
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.starGold, size: 15.0),
                      const SizedBox(width: 2.0),
                      Text(
                        '${item.rating}',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '(${item.reviewCount} reviews)',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w400,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3.0),

                  // Location Row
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
                          '${item.locationText} (${item.distanceText} away)',
                          style: TextStyle(
                            fontSize: 11.5,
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

                  // Hours Row (Red)
                  if ((item.openingHours.isNotEmpty ? item.openingHours : item.workingHours).isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_outlined,
                          size: 13.0,
                          color: Color(0xFFE72A36),
                        ),
                        const SizedBox(width: 3.0),
                        Expanded(
                          child: Text(
                            item.openingHours.isNotEmpty ? item.openingHours : item.workingHours,
                            style: const TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFE72A36),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                  ] else
                    const SizedBox(height: 6.0),

                  // Vehicle Type Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: item.vehicleTypesAvailable.map((type) {
                        return Container(
                          margin: const EdgeInsets.only(right: 6.0),
                          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Builder(
                                builder: (context) {
                                  String? catIcon;
                                  final lower = type.toLowerCase();
                                  if (lower.contains('hatchback')) {
                                    catIcon = AppIcons.hatchback;
                                  } else if (lower.contains('sedan')) {
                                    catIcon = AppIcons.sedan;
                                  } else if (lower.contains('suv')) {
                                    catIcon = AppIcons.suv;
                                  } else if (lower.contains('bike')) {
                                    catIcon = AppIcons.bikeTowing;
                                  } else if (lower.contains('caravan')) {
                                    catIcon = AppIcons.caravan;
                                  }

                                  if (catIcon != null) {
                                    return SvgPicture.asset(
                                      catIcon,
                                      width: lower.contains('suv') ? 9.5 : 12.0,
                                      height: lower.contains('suv') ? 9.5 : 12.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    );
                                  }

                                  return Icon(Icons.directions_car_filled_outlined,
                                      size: 12.0, color: cs.onSurface);
                                },
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                type,
                                style: TextStyle(
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Bottom Actions: 5 mins badge (Left) + Directions & Call Buttons (Right)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 5 mins badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0552EB),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.access_time_filled, size: 12.0, color: Colors.white),
                            const SizedBox(width: 4.0),
                            Text(
                              item.etaText,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Direction & Call circular buttons
                      Row(
                        children: [
                          InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(18.0),
                            child: Container(
                              width: 34.0,
                              height: 34.0,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppAssetImage(
                                  path: AppIcons.direction,
                                  width: 16.0,
                                  height: 16.0,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          InkWell(
                            onTap: () => _makeCall(context, item.phoneNumber),
                            borderRadius: BorderRadius.circular(18.0),
                            child: Container(
                              width: 34.0,
                              height: 34.0,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.phone,
                                color: cs.primary,
                                size: 16.0,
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
