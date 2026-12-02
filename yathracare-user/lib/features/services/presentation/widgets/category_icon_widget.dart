import 'package:flutter/material.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';

class CategoryIconWidget extends StatelessWidget {
  final String? iconUrl;
  final String? fallbackAssetPath;
  final double size;
  final BoxFit fit;

  const CategoryIconWidget({
    super.key,
    this.iconUrl,
    this.fallbackAssetPath,
    this.size = 44.0,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cleanUrl = iconUrl?.trim() ?? '';

    if (cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')) {
      return Image.network(
        cleanUrl,
        width: size,
        height: size,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildFallback(context),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          if (fallbackAssetPath != null && fallbackAssetPath!.isNotEmpty) {
            return _buildFallback(context);
          }
          return SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SizedBox(
                width: 14.0,
                height: 14.0,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: cs.primary.withAlpha(120),
                ),
              ),
            ),
          );
        },
      );
    }

    return _buildFallback(context);
  }

  Widget _buildFallback(BuildContext context) {
    if (fallbackAssetPath != null && fallbackAssetPath!.isNotEmpty) {
      return AppAssetImage(
        path: fallbackAssetPath!,
        width: size,
        height: size,
        fit: fit,
      );
    }

    return Icon(
      Icons.directions_car_rounded,
      size: size * 0.75,
      color: Theme.of(context).colorScheme.primary,
    );
  }
}

