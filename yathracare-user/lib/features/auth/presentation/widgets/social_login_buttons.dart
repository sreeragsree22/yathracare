import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';

class SocialLoginButtons extends StatelessWidget {
  final VoidCallback? onGoogleTap;
  final VoidCallback? onGmailTap;

  const SocialLoginButtons({
    super.key,
    this.onGoogleTap,
    this.onGmailTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialCard(
          iconPath: AppIcons.google,
          onTap: onGoogleTap,
        ),
        const SizedBox(width: 16.0),
        _buildSocialCard(
          iconPath: AppIcons.gmail,
          onTap: onGmailTap,
        ),
      ],
    );
  }

  Widget _buildSocialCard({
    required String iconPath,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.0),
      child: Container(
        width: 60.0,
        height: 54.0,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(
            color: AppColors.border,
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.all(12.0),
        child: SvgPicture.asset(
          iconPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
