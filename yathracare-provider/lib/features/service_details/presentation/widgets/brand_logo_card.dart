import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/service_details/data/models/brand_item_model.dart';

class BrandLogoCard extends StatelessWidget {
  const BrandLogoCard({
    super.key,
    required this.brand,
  });

  final BrandItemModel brand;

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'B';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return trimmed.length >= 2
        ? trimmed.substring(0, 2).toUpperCase()
        : trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76.0,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Brand Logo or Initials Avatar
          SizedBox(
            height: 36.0,
            width: 36.0,
            child: _buildLogo(),
          ),
          const SizedBox(height: 6.0),

          // Brand Name
          Text(
            brand.name,
            style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 10.0,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    // 1. Predefined or custom local asset logo
    if (brand.logoAssetPath != null && brand.logoAssetPath!.isNotEmpty) {
      return Center(
        child: Image.asset(
          brand.logoAssetPath!,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildFallbackAvatar(),
        ),
      );
    }

    // 2. Custom uploaded network logo
    if (brand.logoNetworkUrl != null && brand.logoNetworkUrl!.isNotEmpty) {
      return Center(
        child: Image.network(
          brand.logoNetworkUrl!,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildFallbackAvatar(),
        ),
      );
    }

    // 3. Custom brand without logo -> Dynamic initials avatar
    return _buildFallbackAvatar();
  }

  Widget _buildFallbackAvatar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(8.0),
      ),
      alignment: Alignment.center,
      child: Text(
        _getInitials(brand.name),
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 12.0,
        ),
      ),
    );
  }
}

