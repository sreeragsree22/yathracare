import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Section for selecting accepted payment methods.
class PaymentMethodsSection extends StatelessWidget {
  final bool isRequired;
  final List<String> availablePaymentMethods;
  final List<String> selectedPaymentMethods;
  final ValueChanged<List<String>> onPaymentMethodsChanged;

  const PaymentMethodsSection({
    super.key,
    required this.isRequired,
    this.availablePaymentMethods = const [
      'Cash',
      'UPI',
      'Card',
      'Net Banking',
    ],
    required this.selectedPaymentMethods,
    required this.onPaymentMethodsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 2,
          children: [
            const Icon(Icons.payment_outlined,
                size: 15, color: AppColors.primary),
            Text(
              'Payment Methods Accepted',
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isRequired)
              const Text('*',
                  style: TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
            Text(
              '(Select all that apply)',
              style: AppTextStyles.caption(color: AppColors.textSecondary)
                  .copyWith(
                fontSize: 10.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: availablePaymentMethods.map((method) {
            final isSelected = selectedPaymentMethods.contains(method);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final updated = List<String>.from(selectedPaymentMethods);
                if (isSelected) {
                  updated.remove(method);
                } else {
                  updated.add(method);
                }
                onPaymentMethodsChanged(updated);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color:
                      isSelected ? const Color(0xFFEFF5FF) : AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.inputBorder,
                    width: isSelected ? 1.2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      method,
                      style: AppTextStyles.bodySmall(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ).copyWith(
                        fontSize: 10.5,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.check,
                          size: 13, color: AppColors.primary),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
