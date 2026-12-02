import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Section for entering the About / Description text for a business or service.
class AboutSection extends StatelessWidget {
  final bool isRequired;
  final String categoryTitle;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const AboutSection({
    super.key,
    required this.isRequired,
    required this.categoryTitle,
    required this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRequired)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'About $categoryTitle',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                '*',
                style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ],
          )
        else
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 1,
            children: [
              Text(
                'About $categoryTitle',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '(Optional)',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontSize: 10.5),
              ),
            ],
          ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: 3,
          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
              .copyWith(fontSize: 12),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: 'Enter description about your $categoryTitle services...',
            hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
                .copyWith(fontSize: 11.5),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.inputBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
