import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/mechanics/data/models/mechanic_model.dart';
import 'package:yathra_care/features/mechanics/providers/mechanic_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class MechanicCardWidget extends ConsumerWidget {
  final MechanicModel mechanic;
  final VoidCallback? onTap;
  final VoidCallback? onCallTap;
  final VoidCallback? onFavoriteTap;
  final bool isHorizontal;

  const MechanicCardWidget({
    super.key,
    required this.mechanic,
    this.onTap,
    this.onCallTap,
    this.onFavoriteTap,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final wishlistItem = WishlistItemModel.fromMechanic(mechanic);
    final isFav = ref.watch(wishlistProvider).any((item) => item.uniqueId == wishlistItem.uniqueId);

    final cardWidth = isHorizontal ? 320.0 : double.infinity;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        width: cardWidth,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: cs.outline,
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 20 : 6),
              blurRadius: 6.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10.0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Image with Heart / Overlay Badge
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
                            path: mechanic.photoPath,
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
                          ref.read(mechanicsProvider.notifier).toggleFavorite(mechanic.id);
                          if (onFavoriteTap != null) onFavoriteTap!();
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
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 14.0,
                            color: isFav ? AppColors.sosRed : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
              const SizedBox(width: 10.0),

            // Right Info Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Name + Status Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          mechanic.name,
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: mechanic.isAvailable
                              ? const Color(0xFFE2F9E5)
                              : const Color(0xFFFFEAEA),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6.0,
                              color: mechanic.isAvailable
                                  ? const Color(0xFF06800B)
                                  : AppColors.sosRed,
                            ),
                            const SizedBox(width: 3.0),
                            Text(
                              mechanic.isAvailable ? 'Available' : 'Busy',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: mechanic.isAvailable
                                    ? const Color(0xFF06800B)
                                    : AppColors.sosRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3.0),

                  // Rating + Jobs Completed Row
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.starGold,
                        size: 14.0,
                      ),
                      const SizedBox(width: 2.0),
                      Text(
                        '${mechanic.rating}',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        ' (${mechanic.reviewCount})',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        '• ${mechanic.experienceYears} yrs exp',
                        style: TextStyle(
                          fontSize: 11.0,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3.0),

                  // Work Area / Location
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppIcons.bxsMap,
                        width: 12.0,
                        height: 12.0,
                        colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 3.0),
                      Expanded(
                        child: Text(
                          '${mechanic.workArea} (${mechanic.distanceText})',
                          style: TextStyle(
                            fontSize: 11.0,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5.0),

                  // Specialization Tags Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: mechanic.skillsList.map((skill) {
                        return Container(
                          margin: const EdgeInsets.only(right: 4.0),
                          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Text(
                            skill,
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

                  // Bottom Action Row: ETA Badge + Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0552EB),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          mechanic.etaText,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Row(
                        children: [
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
                          InkWell(
                            onTap: onCallTap,
                            borderRadius: BorderRadius.circular(20.0),
                            child: Container(
                              width: 32.0,
                              height: 32.0,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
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
