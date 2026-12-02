import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';

class ServiceHeroBanner extends StatelessWidget {
  const ServiceHeroBanner({
    super.key,
    required this.bannerPath,
  });

  final String? bannerPath;

  @override
  Widget build(BuildContext context) {
    final effectivePath =
        (bannerPath != null && bannerPath!.trim().isNotEmpty)
            ? bannerPath!
            : AppImages.workshopDetailsScreen;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          width: double.infinity,
          height: 200.0,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Image.asset(
            effectivePath,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200.0,
            errorBuilder: (context, error, stackTrace) => Container(
              color: AppColors.primaryLight,
              child: const Center(
                child: Icon(
                  Icons.storefront_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

