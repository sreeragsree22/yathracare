import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/constants/app_text_styles.dart';

class MechanicHeaderWidget extends StatelessWidget {
  const MechanicHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16.0),
        const Text(
          'Welcome!',
          style: AppTextStyles.titleBold,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6.0),
        const Text(
          'Login to Continue',
          style: AppTextStyles.subtitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24.0),
        Container(
          width: 220.0,
          height: 220.0,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.transparent,
          ),
          child: Image.asset(
            AppImages.mechanicAvatar,
            width: 220.0,
            height: 220.0,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
