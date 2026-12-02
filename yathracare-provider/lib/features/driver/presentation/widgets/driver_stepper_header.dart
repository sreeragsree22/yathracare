import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class DriverStepperHeader extends StatelessWidget {
  const DriverStepperHeader({
    super.key,
    required this.currentStep,
  });

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Personal Info',
      'Upload Documents',
      'Review',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 1.5,
                      color: i < currentStep
                          ? AppColors.primary
                          : const Color(0xFFC7DCFF),
                    ),
                  ),
                _buildStepCircle(
                  stepNumber: i + 1,
                  isActive: i + 1 == currentStep,
                  isCompleted: i + 1 < currentStep,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < steps.length; i++)
                SizedBox(
                  width: 85,
                  child: Text(
                    steps[i],
                    textAlign: i == 0
                        ? TextAlign.left
                        : i == steps.length - 1
                            ? TextAlign.right
                            : TextAlign.center,
                    style: AppTextStyles.caption(
                      color: (i + 1) <= currentStep
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ).copyWith(
                      fontSize: 9.5,
                      fontWeight: (i + 1) == currentStep
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepCircle({
    required int stepNumber,
    required bool isActive,
    required bool isCompleted,
  }) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isCompleted || isActive
            ? AppColors.primary
            : const Color(0xFFE2ECFF),
        border:
            isActive ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      alignment: Alignment.center,
      child: isCompleted
          ? const Icon(
              Icons.check,
              size: 14,
              color: AppColors.textWhite,
            )
          : Text(
              '$stepNumber',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isCompleted || isActive
                    ? AppColors.textWhite
                    : AppColors.textSecondary,
              ),
            ),
    );
  }
}
