import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class AppAssetImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final Widget? fallbackWidget;

  const AppAssetImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.fallbackWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return _buildFallback(context);
    }

    final normalized = normalizeImageUrl(path) ?? path;

    final isNetwork = normalized.startsWith('http://') || normalized.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        normalized,
        width: width,
        height: height,
        fit: fit,
        color: color,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => _buildFallback(context),
      );
    }

    final isSvg = normalized.toLowerCase().endsWith('.svg');

    if (isSvg) {
      return SvgPicture.asset(
        normalized,
        width: width,
        height: height,
        fit: fit,
        colorFilter: color != null
            ? ColorFilter.mode(color!, BlendMode.srcIn)
            : null,
        errorBuilder: (context, error, stackTrace) => _buildFallback(context),
      );
    }

    return Image.asset(
      normalized,
      width: width,
      height: height,
      fit: fit,
      color: color,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => _buildFallback(context),
    );
  }

  Widget _buildFallback(BuildContext context) {
    if (fallbackWidget != null) return fallbackWidget!;
    final rawSize = (width != null && width!.isFinite)
        ? width
        : ((height != null && height!.isFinite) ? height : 23.0);
    final iconSize = (rawSize != null && rawSize.isFinite) ? rawSize.clamp(12.0, 48.0) : 23.0;
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.directions_car_rounded,
        color: AppColors.primary,
        size: iconSize,
      ),
    );
  }
}
