import 'dart:io';
import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class VehicleImageWidget extends StatelessWidget {
  final File? customImageFile;
  final String? networkImageUrl;
  final double width;
  final double height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double iconSize;

  const VehicleImageWidget({
    super.key,
    this.customImageFile,
    this.networkImageUrl,
    this.width = 100.0,
    this.height = 70.0,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.iconSize = 32.0,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = borderRadius ?? BorderRadius.circular(10.0);

    Widget content;

    if (customImageFile != null && customImageFile!.existsSync()) {
      content = Image.file(
        customImageFile!,
        width: width,
        height: height,
        fit: fit,
      );
    } else {
      final normalized = normalizeImageUrl(networkImageUrl);
      if (normalized != null && normalized.isNotEmpty) {
        content = Image.network(
          normalized,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildPlaceholder(
              cs,
              isLoading: true,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder(
              cs,
              isError: true,
            );
          },
        );
      } else {
        content = _buildPlaceholder(cs);
      }
    }

    return ClipRRect(
      borderRadius: radius,
      child: content,
    );
  }

  Widget _buildPlaceholder(
    ColorScheme cs, {
    bool isLoading = false,
    bool isError = false,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: borderRadius ?? BorderRadius.circular(10.0),
        border: Border.all(color: cs.outline.withAlpha(60), width: 0.8),
      ),
      alignment: Alignment.center,
      child: isLoading
          ? SizedBox(
              width: iconSize * 0.7,
              height: iconSize * 0.7,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                color: AppColors.primary.withAlpha(180),
              ),
            )
          : Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.directions_car_outlined,
                  size: iconSize,
                  color: isError
                      ? cs.onSurfaceVariant.withAlpha(120)
                      : cs.onSurfaceVariant.withAlpha(140),
                ),
                if (isError)
                  Positioned(
                    right: 4.0,
                    bottom: 4.0,
                    child: Container(
                      padding: const EdgeInsets.all(2.0),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.outline.withAlpha(80), width: 0.5),
                      ),
                      child: Icon(
                        Icons.cloud_off_rounded,
                        size: 10.0,
                        color: cs.onSurfaceVariant.withAlpha(160),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
