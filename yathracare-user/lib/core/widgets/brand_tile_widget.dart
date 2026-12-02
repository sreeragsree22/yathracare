import 'package:flutter/material.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';

/// Reusable Brand Container widget for displaying vehicle/part brand logos.
/// Styled matching the Mechanic Details page specifications (65x40 container,
/// light grey background for logo visibility, rounded corners, and label text).
class BrandTileWidget extends StatelessWidget {
  final String name;
  final String logoPath;
  final VoidCallback? onTap;

  const BrandTileWidget({
    super.key,
    required this.name,
    required this.logoPath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70.0,
            height: 44.0,
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F4F7),
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: cs.outline, width: 0.8),
            ),
            alignment: Alignment.center,
            child: logoPath.isNotEmpty
                ? AppAssetImage(
                    path: logoPath,
                    width: 46.0,
                    height: 28.0,
                    fit: BoxFit.contain,
                  )
                : Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'B',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
          ),
          const SizedBox(height: 4.0),
          Text(
            name,
            style: TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
