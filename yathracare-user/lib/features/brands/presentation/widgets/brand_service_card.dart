import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_model.dart';

class BrandServiceCard extends StatelessWidget {
  final BrandServiceModel service;
  final VoidCallback? onTap;
  final VoidCallback? onBookTap;

  const BrandServiceCard({
    super.key,
    required this.service,
    this.onTap,
    this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      elevation: isDark ? 0 : 2,
      shadowColor: cs.shadow.withAlpha(15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: cs.outline, width: 0.8),
      ),
      color: cs.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Row: Icon Container + Badge Tag
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: cs.primary.withAlpha(40),
                        width: 0.8,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: service.iconPath != null
                        ? AppAssetImage(
                            path: service.iconPath!,
                            width: 24.0,
                            height: 24.0,
                            color: cs.primary,
                          )
                        : Icon(
                            Icons.car_repair_rounded,
                            size: 24.0,
                            color: cs.primary,
                          ),
                  ),
                  if (service.badgeTag != null)
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          service.badgeTag!,
                          style: const TextStyle(
                            fontSize: 9.0,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10.0),

              // Title & Features summary
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3.0),
                  Text(
                    service.description,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w400,
                      color: cs.onSurfaceVariant,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              const SizedBox(height: 10.0),

              // Duration Chip + Rating Row
              Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 13.0,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    service.durationText,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.star_rounded,
                    size: 13.0,
                    color: AppColors.starGold,
                  ),
                  const SizedBox(width: 2.0),
                  Text(
                    service.rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Divider(color: cs.outline.withAlpha(50), height: 1.0),
              const SizedBox(height: 8.0),

              // Bottom Row: Starting Price + Book Button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Starts at',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '₹${service.startingPrice.toInt()}',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                            if (service.originalPrice != null) ...[
                              const SizedBox(width: 4.0),
                              Flexible(
                                child: Text(
                                  '₹${service.originalPrice!.toInt()}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: cs.onSurfaceVariant,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onBookTap ?? onTap,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      backgroundColor: cs.primary,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Book',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 2.0),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 12.0,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
