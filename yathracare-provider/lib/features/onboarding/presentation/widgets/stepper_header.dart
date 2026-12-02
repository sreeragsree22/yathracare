import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class StepperHeader extends StatelessWidget {
  const StepperHeader({
    super.key,
    this.currentStep = 1,
  });

  final int currentStep;

  static const List<String> _stepTitles = [
    'Business\nType',
    'Business\nDetails',
    'Services\n& Photos',
    'Staffs\n& Availabilty',
    'Document\nVerification',
  ];

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(5, (index) {
            final int stepNumber = index + 1;
            final bool isCurrent = stepNumber == currentStep;

            return Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      if (index > 0)
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: const Color(0xFFC7D4E5),
                          ),
                        ),
                      Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCurrent
                              ? AppColors.primary
                              : const Color(0xFF9EABB9),
                        ),
                        child: Center(
                          child: Text(
                            '$stepNumber',
                            style: AppTextStyles.bodySmall(
                              color: AppColors.textWhite,
                            ).copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ),
                      if (index < 4)
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: const Color(0xFFC7D4E5),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _stepTitles[index],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: AppTextStyles.bodySmall(
                      color: isCurrent
                          ? AppColors.primary
                          : const Color(0xFF1E293B),
                    ).copyWith(
                      fontSize: 8.5,
                      height: 1.15,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
