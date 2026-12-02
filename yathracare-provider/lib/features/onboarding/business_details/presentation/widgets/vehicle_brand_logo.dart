import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';

class VehicleBrandLogo extends StatelessWidget {
  final String logoUrl;
  final String brandName;
  final double size;

  const VehicleBrandLogo({
    super.key,
    required this.logoUrl,
    required this.brandName,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = logoUrl.trim();
    if (cleanUrl.isEmpty) {
      return _buildFallback();
    }

    final isSvg = cleanUrl.toLowerCase().split('?').first.endsWith('.svg');
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: size,
        height: size,
        child: isSvg
            ? SvgPicture.network(
                cleanUrl,
                width: size,
                height: size,
                fit: BoxFit.contain,
                placeholderBuilder: (_) => _buildFallback(),
              )
            : Image.network(
                cleanUrl,
                width: size,
                height: size,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => _buildFallback(),
              ),
      ),
    );
  }

  Widget _buildFallback() {
    final letter = brandName.trim().isNotEmpty
        ? brandName.trim()[0].toUpperCase()
        : 'V';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: size * 0.56,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
