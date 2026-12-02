import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class BusinessPartnerBanner extends StatelessWidget {
  const BusinessPartnerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double bannerWidth = constraints.maxWidth;
        // Native aspect ratio of login.png hero illustration is ~1.15
        final double bannerHeight = bannerWidth * 0.95;

        return SizedBox(
          width: bannerWidth,
          height: bannerHeight,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // 1. Edge-to-Edge Hero Image (login.png) with negative insets to eliminate all top corner gaps
              Positioned(
                top: -16,
                left: -10,
                right: -10,
                bottom: 0,
                child: Image.asset(
                  AppImages.loginHero,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),

              // 2. Headline, Subtitle & Badge positioned over the top sky area of login.png
              Positioned(
                top: 18,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Become a Yatra Care\n',
                            style: AppTextStyles.headingLarge(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          TextSpan(
                            text: 'Service Partner',
                            style: AppTextStyles.headingLarge(
                                    color: AppColors.primary)
                                .copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Join thousands of trusted service providers\nand grow your business with them.',
                      style: AppTextStyles.bodyMedium(
                              color: AppColors.textSecondary)
                          .copyWith(
                        fontSize: 10.5,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Trusted by 10k+ Partners Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.badgeBackground.withAlpha(230),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.badgeBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            AppIcons.verified,
                            size: 13,
                            color: AppColors.badgeText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Trusted by 10k+ Partners',
                            style: AppTextStyles.bodySmall(
                                    color: AppColors.badgeText)
                                .copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 9.5,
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
      },
    );
  }
}
