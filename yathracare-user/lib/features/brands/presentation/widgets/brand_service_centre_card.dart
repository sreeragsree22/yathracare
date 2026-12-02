import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';

class BrandServiceCentreCard extends StatelessWidget {
  final BrandServiceCentreItem item;
  final VoidCallback onTap;
  final VoidCallback? onCallTap;

  const BrandServiceCentreCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    final distanceDisplay = item.distanceText ??
        (item.distanceKm != null ? '${item.distanceKm!.toStringAsFixed(1)} km away' : null);

    final services = item.effectiveServices;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline.withAlpha(50)),
          boxShadow: isDark
              ? const []
              : [
                  BoxShadow(
                    color: cs.shadow.withAlpha(8),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Branch Image or Neutral Placeholder
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: Container(
                    width: 72.0,
                    height: 72.0,
                    color: cs.surface,
                    child: item.photoUrl != null && item.photoUrl!.isNotEmpty
                        ? AppAssetImage(
                            path: item.photoUrl!,
                            width: 72.0,
                            height: 72.0,
                            fit: BoxFit.contain,
                            fallbackWidget: _buildNeutralPlaceholder(cs),
                          )
                        : _buildNeutralPlaceholder(cs),
                  ),
                ),
                const SizedBox(width: 12.0),

                // Branch Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Branch Name & Authorized Badge
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.isAuthorized) ...[
                            const SizedBox(width: 4.0),
                            const Icon(Icons.verified_rounded, size: 15.0, color: Colors.blue),
                          ],
                        ],
                      ),
                      if (item.providerName != null && item.providerName!.isNotEmpty) ...[
                        const SizedBox(height: 2.0),
                        Text(
                          item.providerName!,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4.0),

                      // Rating & Status Row
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14.0, color: AppColors.starGold),
                          const SizedBox(width: 3.0),
                          Text(
                            item.rating > 0 ? item.rating.toStringAsFixed(1) : 'New',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          if (item.reviewCount > 0) ...[
                            const SizedBox(width: 2.0),
                            Text(
                              ' (${item.reviewCount})',
                              style: TextStyle(fontSize: 11.0, color: cs.onSurfaceVariant),
                            ),
                          ],
                          const SizedBox(width: 8.0),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: item.isOpen ? Colors.green.withAlpha(20) : Colors.red.withAlpha(20),
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            child: Text(
                              item.isOpen ? 'Open Now' : 'Closed',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: item.isOpen ? Colors.green.shade700 : Colors.red.shade700,
                              ),
                            ),
                          ),
                          if (distanceDisplay != null && distanceDisplay.isNotEmpty) ...[
                            const Spacer(),
                            Text(
                              distanceDisplay,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w500,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),

            // Address & Landmark
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined, size: 14.0, color: cs.onSurfaceVariant),
                const SizedBox(width: 4.0),
                Expanded(
                  child: Text(
                    () {
                      final addr = item.address.trim();
                      final land = item.landmark?.trim();
                      if (land != null && land.isNotEmpty) {
                        if (addr.toLowerCase().contains(land.toLowerCase())) {
                          return addr;
                        }
                        return addr.isNotEmpty ? '$addr (Near $land)' : land;
                      }
                      return addr;
                    }(),
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            if ((item.workingHours != null && item.workingHours!.isNotEmpty) ||
                (item.workingDays != null && item.workingDays!.isNotEmpty)) ...[
              const SizedBox(height: 4.0),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 13.0, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4.0),
                  Text(
                    item.workingDays != null && item.workingDays!.isNotEmpty
                        ? (item.workingHours != null && item.workingHours!.isNotEmpty
                            ? '${item.workingDays} • ${item.workingHours}'
                            : item.workingDays!)
                        : item.workingHours!,
                    style: TextStyle(fontSize: 11.0, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ],

            // Services Offered Section
            if (services.isNotEmpty) ...[
              const SizedBox(height: 8.0),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.build_circle_outlined, size: 13.0, color: cs.primary),
                  const SizedBox(width: 4.0),
                  Text(
                    'Services Offered: ',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: services.map((s) {
                          return Container(
                            margin: const EdgeInsets.only(right: 5.0),
                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: cs.primary.withAlpha(16),
                              borderRadius: BorderRadius.circular(4.0),
                              border: Border.all(color: cs.primary.withAlpha(40)),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: cs.primary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // Supported Brands & Call button row
            if (item.supportedBrands.isNotEmpty || (item.contactNumber != null && item.contactNumber!.isNotEmpty)) ...[
              const SizedBox(height: 8.0),
              Row(
                children: [
                  if (item.supportedBrands.isNotEmpty)
                    Expanded(
                      child: Wrap(
                        spacing: 5.0,
                        runSpacing: 4.0,
                        children: item.supportedBrands.take(3).map(
                          (b) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4.0),
                              border: Border.all(color: cs.outline.withAlpha(40)),
                            ),
                            child: Text(
                              b,
                              style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant),
                            ),
                          ),
                        ).toList(),
                      ),
                    )
                  else
                    const Spacer(),
                  if (item.contactNumber != null && item.contactNumber!.isNotEmpty)
                    InkWell(
                      onTap: onCallTap ?? () => PhoneDialerUtil.launchDialer(context, item.contactNumber),
                      borderRadius: BorderRadius.circular(4.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.phone, size: 12.0, color: AppColors.primary),
                            SizedBox(width: 4.0),
                            Text(
                              'Call',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNeutralPlaceholder(ColorScheme cs) {
    return Container(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.storefront_rounded,
          size: 32.0,
          color: cs.onSurfaceVariant.withAlpha(120),
        ),
      ),
    );
  }
}
