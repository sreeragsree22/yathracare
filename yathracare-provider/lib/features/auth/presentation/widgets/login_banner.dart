import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class LoginBanner extends StatelessWidget {
  const LoginBanner({
    super.key,
    this.onHelpPressed,
  });

  final VoidCallback? onHelpPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 360,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFD6E8FD),
            Color(0xFFF4F8FD),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Hero Graphic Illustration (340 height)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 340,
            child: Image.asset(
              AppImages.loginHero,
              alignment: Alignment.topCenter,
              fit: BoxFit.fill,
              errorBuilder: (context, error, stackTrace) => const SizedBox(),
            ),
          ),

          // Header Row: Brand Logo (60x45) on Left, Need Help on Right
          Positioned(
            top: 10,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Yatra Care Official Brand Logo Image (60 x 45)
                Image.asset(
                  AppImages.yatraLogo,
                  width: 60,
                  height: 45,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Text(
                    'YATRA CARE',
                    style: AppTextStyles.headingSmall(
                        color: AppColors.textPrimary),
                  ),
                ),

                // Need Help ? Pill
                InkWell(
                  onTap: onHelpPressed,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.headset_mic_outlined,
                          size: 14,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Need Help ?',
                          style: AppTextStyles.bodySmall(
                                  color: AppColors.textPrimary)
                              .copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Text Overlay Section ("Partner With Yatra Care", "Grow Your Business", Subtitle)
          Positioned(
            top: 70,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Partner With Yatra Care',
                  style:
                      AppTextStyles.headingMedium(color: AppColors.textPrimary)
                          .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                Text(
                  'Grow Your Business',
                  style: AppTextStyles.headingMedium(color: AppColors.primary)
                      .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Join thousands of trusted service providers\nand reach more customers every day.',
                  style:
                      AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                          .copyWith(
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
