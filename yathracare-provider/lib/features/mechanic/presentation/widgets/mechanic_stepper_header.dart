import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class MechanicStepperHeader extends StatelessWidget {
  const MechanicStepperHeader({
    super.key,
    required this.currentStep,
  });

  final int currentStep;

  static const List<String> _stepLabels = [
    'Personal Info',
    'Specialized In',
    'Upload Documents',
    'Review',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_stepLabels.length * 2 - 1, (index) {
          if (index.isOdd) {
            final int leftStepIndex = index ~/ 2 + 1;
            final bool isPassed = currentStep > leftStepIndex;
            return Expanded(
              child: Container(
                height: 1.5,
                color: isPassed ? AppColors.primary : const Color(0xFFC7D7F5),
              ),
            );
          }

          final int stepIndex = index ~/ 2 + 1;
          final bool isCurrent = currentStep == stepIndex;
          final bool isCompleted = currentStep > stepIndex;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent
                      ? AppColors.primary
                      : (isCompleted
                          ? AppColors.primary
                          : const Color(0xFF90A3BF)),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(
                          Icons.check,
                          color: AppColors.textWhite,
                          size: 14,
                        )
                      : Text(
                          '$stepIndex',
                          style:
                              AppTextStyles.caption(color: AppColors.textWhite)
                                  .copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 65,
                child: Text(
                  _stepLabels[stepIndex - 1],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppTextStyles.caption(
                    color:
                        isCurrent ? AppColors.primary : AppColors.textSecondary,
                  ).copyWith(
                    fontSize: 8.5,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
