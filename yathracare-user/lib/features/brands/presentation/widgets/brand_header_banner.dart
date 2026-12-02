import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';

class BrandHeaderBanner extends StatelessWidget {
  final String brandName;
  final String brandLogoPath;
  final String? brandLogoUrl;

  const BrandHeaderBanner({
    super.key,
    required this.brandName,
    required this.brandLogoPath,
    this.brandLogoUrl,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: cs.outline, width: 0.8),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: cs.shadow.withAlpha(12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Brand Logo Badge
              Container(
                width: 54.0,
                height: 54.0,
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F4F7),
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.outline, width: 1.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: AppAssetImage(
                  path: (brandLogoUrl != null && brandLogoUrl!.isNotEmpty)
                      ? brandLogoUrl!
                      : brandLogoPath,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '$brandName Services',
                            style: TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Icon(
                          Icons.verified_rounded,
                          color: cs.primary,
                          size: 18.0,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      'Factory Authorized Service & Genuine Spare Parts',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.0),
          Divider(color: cs.outline.withAlpha(60), height: 1.0),
          const SizedBox(height: 12.0),
          // Features chips row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildInfoBadge(
                  context,
                  icon: Icons.star_rounded,
                  iconColor: AppColors.starGold,
                  label: '4.9 (2.4k+ Reviews)',
                ),
                const SizedBox(width: 8.0),
                _buildInfoBadge(
                  context,
                  icon: Icons.workspace_premium_rounded,
                  iconColor: cs.primary,
                  label: 'Warranty Assured',
                ),
                const SizedBox(width: 8.0),
                _buildInfoBadge(
                  context,
                  icon: Icons.local_shipping_rounded,
                  iconColor: AppColors.statusOpen,
                  label: 'Free Doorstep Pick & Drop',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: cs.outline.withAlpha(80), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.0, color: iconColor),
          const SizedBox(width: 5.0),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
