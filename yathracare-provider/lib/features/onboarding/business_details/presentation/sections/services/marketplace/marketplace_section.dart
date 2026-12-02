import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/marketplace_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/marketplace/marketplace_vehicle_card.dart';

/// Marketplace-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Popular Vehicles in Marketplace with "+ Add Vehicle" trigger and list/empty state
/// - Available Vehicle Types (multi-select chips from [MarketplaceConstants.defaultVehicleTypes])
/// - Why Choose Us (multi-select chips from [MarketplaceConstants.defaultWhyChoose]) with "+ Add Reason" trigger
/// - Vehicle Home Delivery Available toggle switch card
class MarketplaceSection extends StatelessWidget {
  final List<MarketplacePopularVehicleItem> popularVehicles;
  final VoidCallback onAddPopularVehicleTap;
  final ValueChanged<int> onDeletePopularVehicle;
  final List<String> availableVehicleTypes;
  final ValueChanged<List<String>> onAvailableVehicleTypesChanged;
  final List<String> availableWhyChoose;
  final List<String> selectedWhyChoose;
  final ValueChanged<List<String>> onWhyChooseChanged;
  final VoidCallback onAddWhyChooseTap;
  final bool deliveryAvailable;
  final ValueChanged<bool> onDeliveryAvailableChanged;

  const MarketplaceSection({
    super.key,
    required this.popularVehicles,
    required this.onAddPopularVehicleTap,
    required this.onDeletePopularVehicle,
    required this.availableVehicleTypes,
    required this.onAvailableVehicleTypesChanged,
    required this.availableWhyChoose,
    required this.selectedWhyChoose,
    required this.onWhyChooseChanged,
    required this.onAddWhyChooseTap,
    required this.deliveryAvailable,
    required this.onDeliveryAvailableChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Popular Vehicles Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.directions_car,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Popular Vehicles in Marketplace',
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
              onTap: onAddPopularVehicleTap,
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
                      'Add Vehicle',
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
          'Add popular cars with body type (Sedan, Hatchback, SUV) and fuel type (Petrol, Diesel, etc.)',
          style: AppTextStyles.caption(color: AppColors.textSecondary)
              .copyWith(fontSize: 9.5),
        ),
        const SizedBox(height: 10),
        if (popularVehicles.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: Column(
              children: [
                const Icon(Icons.directions_car_outlined,
                    size: 32, color: AppColors.textHint),
                const SizedBox(height: 6),
                Text(
                  'No vehicles added yet',
                  style:
                      AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                          .copyWith(fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap "+ Add Vehicle" to add popular marketplace cars',
                  style: AppTextStyles.caption(color: AppColors.textHint)
                      .copyWith(fontSize: 9.5),
                ),
              ],
            ),
          )
        else
          Column(
            children: popularVehicles.asMap().entries.map((entry) {
              final index = entry.key;
              final vehicle = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: MarketplaceVehicleCard(
                  vehicle: vehicle,
                  onDelete: () => onDeletePopularVehicle(index),
                ),
              );
            }).toList(),
          ),
        const SizedBox(height: 16),

        // Available Vehicle Types
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 2,
          children: [
            const Icon(Icons.car_rental_outlined,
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
          children: MarketplaceConstants.defaultVehicleTypes.map((type) {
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
                onAvailableVehicleTypesChanged(updated);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Why Choose Marketplace
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 2,
          children: [
            const Icon(Icons.verified_outlined,
                size: 15, color: AppColors.primary),
            Text(
              'Why Choose Us',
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
            ...availableWhyChoose.map((reason) {
              final isSelected = selectedWhyChoose.contains(reason);
              return _buildSelectableChip(
                label: reason,
                isSelected: isSelected,
                onTap: () {
                  final updated = List<String>.from(selectedWhyChoose);
                  if (isSelected) {
                    updated.remove(reason);
                  } else {
                    updated.add(reason);
                  }
                  onWhyChooseChanged(updated);
                },
              );
            }),
            _buildAddMoreChip(
              label: 'Add Reason',
              onTap: onAddWhyChooseTap,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Vehicle Home Delivery
        _buildToggleOptionCard(
          title: 'Vehicle Home Delivery Available',
          subtitle:
              'Doorstep test drives, inspection, or vehicle delivery to buyers',
          value: deliveryAvailable,
          onChanged: onDeliveryAvailableChanged,
          icon: Icons.local_shipping_outlined,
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
      {required VoidCallback onTap, String label = 'Add Brand'}) {
    return GestureDetector(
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
