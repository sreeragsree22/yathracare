import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class WishlistCardWidget extends ConsumerWidget {
  final WishlistItemModel item;

  const WishlistCardWidget({
    super.key,
    required this.item,
  });

  Future<void> _makeCall(BuildContext context, String phoneNumber) async {
    await PhoneDialerUtil.launchDialer(context, phoneNumber);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Image Stack with Favorite Heart badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Container(
                  width: 115.0,
                  height: 115.0,
                  color: cs.surface,
                  child: AppAssetImage(
                    path: item.imagePath,
                    width: 115.0,
                    height: 115.0,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 6.0,
                right: 6.0,
                child: GestureDetector(
                  onTap: () {
                    ref.read(wishlistProvider.notifier).toggleFavorite(item);
                  },
                  child: Container(
                    width: 22.0,
                    height: 22.0,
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
                    child: const Icon(
                      Icons.favorite,
                      color: AppColors.sosRed,
                      size: 13.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12.0),

          // Right Content Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + Verified checkmark badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.isVerified) ...[
                      const SizedBox(width: 4.0),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF0552EB),
                        size: 16.0,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3.0),

                // Rating & Distance Row
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                    const SizedBox(width: 2.0),
                    Text(
                      '${item.rating}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      ' (${item.reviewCount})',
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w400,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      '(${item.distanceText})',
                      style: TextStyle(
                        fontSize: 11.0,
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
                      width: 12.0,
                      height: 12.0,
                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 4.0),
                    Expanded(
                      child: Text(
                        item.locationText,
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
                const SizedBox(height: 6.0),

                // Feature Tags Row
                if (item.tags.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: item.tags.map((tag) {
                        return Container(
                          margin: const EdgeInsets.only(right: 6.0),
                          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.5),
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
                                  final lower = tag.toLowerCase();
                                  if (lower.contains('engine')) {
                                    return SvgPicture.asset(
                                      AppIcons.engine,
                                      width: 11.0,
                                      height: 11.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    );
                                  } else if (lower.contains('ac')) {
                                    return SvgPicture.asset(
                                      AppIcons.acIcon,
                                      width: 11.0,
                                      height: 11.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    );
                                  } else if (lower.contains('tyre')) {
                                    return SvgPicture.asset(
                                      AppIcons.tyre,
                                      width: 11.0,
                                      height: 11.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    );
                                  }
                                  return Icon(Icons.build_outlined, size: 11.0, color: cs.onSurface);
                                },
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                tag,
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
                const SizedBox(height: 8.0),

                // Bottom Row: ETA Pill + Directions & Call Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ETA Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0552EB),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(
                        item.etaText,
                        style: const TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    // Direction & Call circular buttons
                    Row(
                      children: [
                        InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(18.0),
                          child: Container(
                            width: 32.0,
                            height: 32.0,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: AppAssetImage(
                                path: AppIcons.direction,
                                width: 15.0,
                                height: 15.0,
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
    );
  }
}
