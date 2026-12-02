import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_vehicle_model.dart';

class MarketplaceVehicleCardWidget extends StatelessWidget {
  final MarketplaceVehicleModel vehicle;

  const MarketplaceVehicleCardWidget({
    super.key,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15.0)),
            child: Container(
              color: cs.surface,
              child: AppAssetImage(
                path: vehicle.imagePath,
                width: double.infinity,
                height: 100.0,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.name,
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6.0),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Category badge
                      Builder(
                        builder: (context) {
                          String categoryIconPath = AppIcons.tablerCar;
                          final catLower = vehicle.category.toLowerCase();
                          if (catLower.contains('hatchback')) {
                            categoryIconPath = AppIcons.hatchback;
                          } else if (catLower.contains('sedan')) {
                            categoryIconPath = AppIcons.sedan;
                          } else if (catLower.contains('suv')) {
                            categoryIconPath = AppIcons.suv;
                          }

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                            decoration: BoxDecoration(
                              color: cs.surface,
                              borderRadius: BorderRadius.circular(6.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  categoryIconPath,
                                  width: catLower.contains('suv') ? 9.5 : 12.0,
                                  height: catLower.contains('suv') ? 9.5 : 12.0,
                                  colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                ),
                                const SizedBox(width: 4.0),
                                Text(
                                  vehicle.category,
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 4.0),
                      // Fuel type badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(color: cs.outline, width: 0.8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              AppIcons.fuelFill,
                              width: 14.0,
                              height: 14.0,
                              colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              vehicle.fuelType,
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
