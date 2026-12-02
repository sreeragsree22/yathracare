import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/taxi_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/taxi/taxi_vehicle_card.dart';

/// Taxi-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Available Vehicle Types (multi-select chip list from [TaxiConstants.defaultVehicleTypes])
/// - Taxi Fleet Cars header with "+ Add Car" button
/// - Empty state or list of [TaxiVehicleCard]s
class TaxiSection extends StatelessWidget {
  final List<String> availableVehicleTypes;
  final ValueChanged<List<String>> onVehicleTypesChanged;
  final List<TaxiVehicleItem> taxiVehicles;
  final VoidCallback onAddTaxiCar;
  final ValueChanged<int> onDeleteTaxiCar;
  final void Function(int index, bool isAvailable) onToggleVehicleAvailable;

  const TaxiSection({
    super.key,
    required this.availableVehicleTypes,
    required this.onVehicleTypesChanged,
    required this.taxiVehicles,
    required this.onAddTaxiCar,
    required this.onDeleteTaxiCar,
    required this.onToggleVehicleAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Available Vehicle Types
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 2,
          children: [
            const Icon(Icons.category_outlined,
                size: 15, color: AppColors.primary),
            Text(
              'Available Vehicle Types',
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
          children: TaxiConstants.defaultVehicleTypes.map((type) {
            final isSelected = availableVehicleTypes.contains(type);
            return _buildSelectableChip(
              label: type,
              isSelected: isSelected,
              onTap: () {
                final updated = List<String>.from(availableVehicleTypes);
                if (isSelected) {
                  updated.remove(type);
                } else {
                  updated.add(type);
                }
                onVehicleTypesChanged(updated);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Taxi Fleet Cars
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.local_taxi,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Taxi Fleet Cars',
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTextStyles.inputLabel(color: AppColors.textPrimary)
                              .copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Text('*',
                      style: TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onAddTaxiCar,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 13, color: AppColors.primary),
                    const SizedBox(width: 3),
                    Text(
                      'Add Car',
                      style: AppTextStyles.caption(color: AppColors.primary)
                          .copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Add your commercial fleet vehicles with model name, registration number, category, and capacity',
          style: AppTextStyles.caption(color: AppColors.textSecondary)
              .copyWith(fontSize: 9.5),
        ),
        const SizedBox(height: 10),
        if (taxiVehicles.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: Column(
              children: [
                const Icon(Icons.local_taxi_outlined,
                    size: 28, color: AppColors.textHint),
                const SizedBox(height: 4),
                Text(
                  'No taxi cars added yet',
                  style:
                      AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                          .copyWith(fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap "+ Add Car" to add your fleet vehicles',
                  style: AppTextStyles.caption(color: AppColors.textHint)
                      .copyWith(fontSize: 9.5),
                ),
              ],
            ),
          )
        else
          Column(
            children: taxiVehicles.asMap().entries.map((entry) {
              final index = entry.key;
              final car = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TaxiVehicleCard(
                  vehicle: car,
                  onDelete: () => onDeleteTaxiCar(index),
                  onToggleAvailable: (newAvailable) =>
                      onToggleVehicleAvailable(index, newAvailable),
                ),
              );
            }).toList(),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSelectableChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF5FF) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.inputBorder,
            width: isSelected ? 1.2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.bodySmall(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ).copyWith(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check, size: 13, color: AppColors.primary),
            ],
          ],
        ),
      ),
    );
  }
}
