import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Section for displaying and selecting supported vehicle types.
class SupportedVehicleTypesSection extends StatelessWidget {
  final List<String> availableVehicleTypes;
  final List<String> selectedVehicleTypes;
  final ValueChanged<List<String>> onVehicleTypesChanged;
  final VoidCallback onAddVehicleTypeTap;
  final String title;
  final String addLabel;

  const SupportedVehicleTypesSection({
    super.key,
    required this.availableVehicleTypes,
    required this.selectedVehicleTypes,
    required this.onVehicleTypesChanged,
    required this.onAddVehicleTypeTap,
    this.title = 'Vehicles Serviced / Supported',
    this.addLabel = 'Add Vehicle Type',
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
            const Icon(Icons.directions_car_filled_outlined,
                size: 15, color: AppColors.primary),
            Text(
              title,
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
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
          children: [
            ...availableVehicleTypes.map((vehicle) {
              final isSelected = selectedVehicleTypes.contains(vehicle);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  final updated = List<String>.from(selectedVehicleTypes);
                  if (isSelected) {
                    updated.remove(vehicle);
                  } else {
                    updated.add(vehicle);
                  }
                  onVehicleTypesChanged(updated);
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
                        vehicle,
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
              onTap: onAddVehicleTypeTap,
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
                      addLabel,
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
      ],
    );
  }
}
