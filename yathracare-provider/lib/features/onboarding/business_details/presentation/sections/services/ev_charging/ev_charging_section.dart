import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// EV Charging-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Total EV Charging Slots text field
/// - Available EV Slots text field
/// - Station Amenities multi-select chips with "+ Add Amenity" button
/// - Station Highlights multi-select chips with "+ Add Highlight" button
class EVChargingSection extends StatelessWidget {
  final TextEditingController totalEvSlotsController;
  final ValueChanged<String>? onTotalEvSlotsChanged;
  final TextEditingController? availableEvSlotsController;
  final ValueChanged<String>? onAvailableEvSlotsChanged;

  final List<String> availableAmenities;
  final List<String> selectedAmenities;
  final ValueChanged<List<String>> onAmenitiesChanged;
  final VoidCallback onAddAmenityTap;

  final List<String> availableHighlights;
  final List<String> selectedHighlights;
  final ValueChanged<List<String>> onHighlightsChanged;
  final VoidCallback onAddHighlightTap;

  const EVChargingSection({
    super.key,
    required this.totalEvSlotsController,
    this.onTotalEvSlotsChanged,
    this.availableEvSlotsController,
    this.onAvailableEvSlotsChanged,
    required this.availableAmenities,
    required this.selectedAmenities,
    required this.onAmenitiesChanged,
    required this.onAddAmenityTap,
    required this.availableHighlights,
    required this.selectedHighlights,
    required this.onHighlightsChanged,
    required this.onAddHighlightTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total EV Charging Slots (Required)
        _buildFieldLabel('Total EV Charging Slots', isRequired: true),
        const SizedBox(height: 6),
        _buildTextField(
          controller: totalEvSlotsController,
          hintText: 'e.g. 5',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onTotalEvSlotsChanged,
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
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.bolt_rounded, size: 16, color: AppColors.primary),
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
      ],
    );
  }

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 3,
      runSpacing: 1,
      children: [
        Text(
          label,
          style:
              AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (isRequired)
          const Text(
            '*',
            style: TextStyle(
                color: AppColors.error,
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
          .copyWith(fontSize: 12),
      decoration: InputDecoration(
        hintText: hintText,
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
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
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
      {required VoidCallback onTap, String label = 'Add Amenity'}) {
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
