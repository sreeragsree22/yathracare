import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/fuel_constants.dart';

/// Fuel Station-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Available Fuel Types (multi-select chips from [FuelConstants.defaultFuelTypes])
/// - Station Amenities multi-select chips with "+ Add Amenity" button
/// - Station Highlights multi-select chips with "+ Add Highlight" button
/// - Pre-Order / Re-Order Fuel Available toggle switch card
class FuelStationSection extends StatelessWidget {
  final List<String> availableFuelTypes;
  final ValueChanged<List<String>> onAvailableFuelTypesChanged;
  final List<String> availableAmenities;
  final List<String> selectedAmenities;
  final ValueChanged<List<String>> onAmenitiesChanged;
  final VoidCallback onAddAmenityTap;
  final List<String> availableHighlights;
  final List<String> selectedHighlights;
  final ValueChanged<List<String>> onHighlightsChanged;
  final VoidCallback onAddHighlightTap;
  final bool reorderFuelAvailable;
  final ValueChanged<bool> onReorderFuelAvailableChanged;

  const FuelStationSection({
    super.key,
    required this.availableFuelTypes,
    required this.onAvailableFuelTypesChanged,
    required this.availableAmenities,
    required this.selectedAmenities,
    required this.onAmenitiesChanged,
    required this.onAddAmenityTap,
    required this.availableHighlights,
    required this.selectedHighlights,
    required this.onHighlightsChanged,
    required this.onAddHighlightTap,
    required this.reorderFuelAvailable,
    required this.onReorderFuelAvailableChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Available Fuel Types
        Row(
          children: [
            const Icon(Icons.local_gas_station_outlined,
                size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              'Available Fuel Types',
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
          children: FuelConstants.defaultFuelTypes.map((fuel) {
            final isSelected = availableFuelTypes.contains(fuel);
            return _buildSelectableChip(
              label: fuel,
              isSelected: isSelected,
              onTap: () {
                final updated = List<String>.from(availableFuelTypes);
                if (isSelected) {
                  updated.remove(fuel);
                } else {
                  updated.add(fuel);
                }
                onAvailableFuelTypesChanged(updated);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Station Amenities
        Row(
          children: [
            const Icon(Icons.local_convenience_store_outlined,
                size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              'Station Amenities',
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
            ...availableAmenities.map((amenity) {
              final isSelected = selectedAmenities.contains(amenity);
              return _buildSelectableChip(
                label: amenity,
                isSelected: isSelected,
                onTap: () {
                  final updated = List<String>.from(selectedAmenities);
                  if (isSelected) {
                    updated.remove(amenity);
                  } else {
                    updated.add(amenity);
                  }
                  onAmenitiesChanged(updated);
                },
              );
            }),
            _buildAddMoreChip(
              label: 'Add Amenity',
              onTap: onAddAmenityTap,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Station Highlights
        Row(
          children: [
            const Icon(Icons.flash_on_outlined,
                size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              'Station Highlights',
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
            ...availableHighlights.map((highlight) {
              final isSelected = selectedHighlights.contains(highlight);
              return _buildSelectableChip(
                label: highlight,
                isSelected: isSelected,
                onTap: () {
                  final updated = List<String>.from(selectedHighlights);
                  if (isSelected) {
                    updated.remove(highlight);
                  } else {
                    updated.add(highlight);
                  }
                  onHighlightsChanged(updated);
                },
              );
            }),
            _buildAddMoreChip(
              label: 'Add Highlight',
              onTap: onAddHighlightTap,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Pre-order / Re-order Fuel toggle (Bulk / Big orders only, off by default)
        _buildToggleOptionCard(
          title: 'Pre-Order Fuel Available (Bulk Orders Only)',
          subtitle:
              'Allow users to place advance fuel requests for big / bulk amounts only (not for doorstep or small quantities)',
          value: reorderFuelAvailable,
          onChanged: onReorderFuelAvailableChanged,
          icon: Icons.local_gas_station_rounded,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildToggleOptionCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    IconData? icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: value
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.inputBorder),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: value
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon,
                  size: 16,
                  color: value ? AppColors.primary : AppColors.textSecondary),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(color: AppColors.textSecondary)
                      .copyWith(
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSelectableChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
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

  Widget _buildAddMoreChip(
      {required VoidCallback onTap, String label = 'Add More'}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
              label,
              style: AppTextStyles.bodySmall(color: AppColors.primary).copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
