import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_text_styles.dart';
import 'package:yathra_care/core/widgets/app_button.dart';
import 'package:yathra_care/core/widgets/app_text_field.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';

class PhoneInputSection extends ConsumerWidget {
  const PhoneInputSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24.0),
        AppTextField(
          hintText: 'Enter your Mobile Number',
          keyboardType: TextInputType.phone,
          onChanged: (val) => authNotifier.setPhoneNumber(val),
          prefixWidget: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(3.0),
                child: SvgPicture.asset(
                  AppIcons.indiaFlag,
                  width: 24.0,
                  height: 16.0,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8.0),
              const Text(
                '+91',
                style: AppTextStyles.countryCode,
              ),
              const SizedBox(width: 8.0),
              Container(
                width: 1.0,
                height: 20.0,
                color: AppColors.border,
              ),
            ],
          ),
        ),
        if (authState.errorMessage != null) ...[
          const SizedBox(height: 8.0),
          Text(
            authState.errorMessage!,
            style: const TextStyle(color: Colors.red, fontSize: 12.0),
          ),
        ],
        const SizedBox(height: 20.0),
        AppButton(
          text: 'SEND OTP',
          isLoading: authState.isLoading,
          onPressed: () => authNotifier.sendOtp(),
        ),
        const SizedBox(height: 32.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account? ",
              style: AppTextStyles.footerText,
            ),
            GestureDetector(
              onTap: () {
                // Navigate to register screen
              },
              child: const Text(
                'Register',
                style: AppTextStyles.footerLink,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
