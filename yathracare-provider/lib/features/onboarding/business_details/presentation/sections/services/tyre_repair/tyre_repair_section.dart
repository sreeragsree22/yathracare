import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Tyre Repair-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Supported Tyre Brands multi-select chips with "+ Add Brand" action.
class TyreRepairSection extends StatelessWidget {
  final List<String> availableTyreBrands;
  final List<String> selectedTyreBrands;
  final ValueChanged<List<String>> onTyreBrandsChanged;
  final VoidCallback onAddTyreBrandTap;

  const TyreRepairSection({
    super.key,
    required this.availableTyreBrands,
    required this.selectedTyreBrands,
    required this.onTyreBrandsChanged,
    required this.onAddTyreBrandTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle_outlined,
                size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              'Supported Tyre Brands',
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 3),
            const Text('*',
                style: TextStyle(
                    color: AppColors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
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
          children: [
            ...availableTyreBrands.map((brand) {
              final isSelected = selectedTyreBrands.contains(brand);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  final updated = List<String>.from(selectedTyreBrands);
                  if (isSelected) {
                    updated.remove(brand);
                  } else {
                    updated.add(brand);
                  }
                  onTyreBrandsChanged(updated);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFEFF5FF)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.inputBorder,
                      width: isSelected ? 1.2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        brand,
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
            }),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAddTyreBrandTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Add Brand',
                      style: AppTextStyles.bodySmall(color: AppColors.primary)
                          .copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
