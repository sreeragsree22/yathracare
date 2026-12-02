import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class WorkshopCardWidget extends ConsumerWidget {
  final WorkshopModel workshop;
  final VoidCallback? onTap;
  final VoidCallback? onCallTap;
  final VoidCallback? onDirectionTap;

  const WorkshopCardWidget({
    super.key,
    required this.workshop,
    this.onTap,
    this.onCallTap,
    this.onDirectionTap,
  });

  String _getServiceIcon(String serviceName) {
    final name = serviceName.toLowerCase();
    if (name.contains('ac')) {
      return AppIcons.acIcon;
    } else if (name.contains('engine')) {
      return AppIcons.engine;
    } else if (name.contains('tyre')) {
      return AppIcons.tyre;
    } else if (name.contains('battery')) {
      return AppIcons.battery;
    } else if (name.contains('electrical')) {
      return AppIcons.electrical;
    }
    return AppIcons.generalService;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final w = workshop;
    final wishlistItem = WishlistItemModel.fromWorkshop(w);
    final isFavorite = ref.watch(wishlistProvider).any((item) => item.uniqueId == wishlistItem.uniqueId);

    // Parse services comma list into individual chips
    final serviceList = w.servicesOffered
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    // Distance text formatted with brackets: (2.4 km away)
    final formattedDistance = w.distanceText.contains('(')
        ? w.distanceText
        : '(${w.distanceText})';

    return InkWell(
      onTap: onTap,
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
                            path: w.imagePath,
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
                          ref.read(wishlistProvider.notifier).toggleFavorite(
                                WishlistItemModel.fromWorkshop(w),
                              );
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

            // Right Content Column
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
                                w.name,
                                style: TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (w.isVerified) ...[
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
                      const SizedBox(width: 6.0),
                    ],
                  ),
                  const SizedBox(height: 3.0),

                  // Rating Row
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.starGold,
                        size: 16.0,
                      ),
                      const SizedBox(width: 3.0),
                      Text(
                        '${w.rating}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 3.0),
                      Text(
                        '(${w.reviewCount})',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w400,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      Flexible(
                        child: Text(
                          formattedDistance,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w400,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3.0),

                  // Location Row
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: cs.onSurfaceVariant,
                        size: 14.0,
                      ),
                      const SizedBox(width: 3.0),
                      Expanded(
                        child: Text(
                          w.locationText,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w400,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),

                  // Services Offered Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: serviceList.map((serviceName) {
                        final iconPath = _getServiceIcon(serviceName);
                        return Container(
                          margin: const EdgeInsets.only(right: 6.0),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6.0,
                            vertical: 3.0,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(
                              color: cs.outline,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppAssetImage(
                                path: iconPath,
                                width: 12.0,
                                height: 12.0,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                serviceName,
                                style: TextStyle(
                                  fontSize: 10.0,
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
                  const SizedBox(height: 8.0),

                  // ETA Pill + Actions Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ETA Pill
                      if (w.etaText.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 4.0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0552EB),
                            borderRadius: BorderRadius.circular(6.0),
                          ),
                          child: Text(
                            w.etaText,
                            style: const TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),

                      // Action Buttons
                      Row(
                        children: [
                          InkWell(
                            onTap: onDirectionTap,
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
                            onTap: onCallTap ?? () => PhoneDialerUtil.launchDialer(context, w.phoneNumber),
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
