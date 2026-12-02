import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/rental/rental_vehicle_card.dart';

/// Presentation section for Rental configuration (Car Rental and Bike Rental options).
class RentalSection extends StatelessWidget {
  final List<String> availableCarTypes;
  final List<String> selectedCarTypes;
  final ValueChanged<List<String>> onCarTypesChanged;
  final VoidCallback onAddCarTypeTap;

  final List<RentalVehicleItem> popularCars;
  final VoidCallback onAddRentalCarTap;
  final ValueChanged<int> onDeletePopularCar;

  final List<String> availableCarWhyChoose;
  final List<String> selectedCarWhyChoose;
  final ValueChanged<List<String>> onCarWhyChooseChanged;
  final VoidCallback onAddCarWhyChooseTap;

  final bool carDeliveryAvailable;
  final ValueChanged<bool> onCarDeliveryChanged;

  final List<String> availableBikeTypes;
  final List<String> selectedBikeTypes;
  final ValueChanged<List<String>> onBikeTypesChanged;
  final VoidCallback onAddBikeTypeTap;

  final List<RentalVehicleItem> popularBikes;
  final VoidCallback onAddRentalBikeTap;
  final ValueChanged<int> onDeletePopularBike;

  final List<String> availableBikeWhyChoose;
  final List<String> selectedBikeWhyChoose;
  final ValueChanged<List<String>> onBikeWhyChooseChanged;
  final VoidCallback onAddBikeWhyChooseTap;

  final bool bikeDeliveryAvailable;
  final ValueChanged<bool> onBikeDeliveryChanged;

  const RentalSection({
    super.key,
    required this.availableCarTypes,
    required this.selectedCarTypes,
    required this.onCarTypesChanged,
    required this.onAddCarTypeTap,
    required this.popularCars,
    required this.onAddRentalCarTap,
    required this.onDeletePopularCar,
    required this.availableCarWhyChoose,
    required this.selectedCarWhyChoose,
    required this.onCarWhyChooseChanged,
    required this.onAddCarWhyChooseTap,
    required this.carDeliveryAvailable,
    required this.onCarDeliveryChanged,
    required this.availableBikeTypes,
    required this.selectedBikeTypes,
    required this.onBikeTypesChanged,
    required this.onAddBikeTypeTap,
    required this.popularBikes,
    required this.onAddRentalBikeTap,
    required this.onDeletePopularBike,
    required this.availableBikeWhyChoose,
    required this.selectedBikeWhyChoose,
    required this.onBikeWhyChooseChanged,
    required this.onAddBikeWhyChooseTap,
    required this.bikeDeliveryAvailable,
    required this.onBikeDeliveryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ================= CAR RENTAL OPTIONS =================
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.directions_car,
                        color: AppColors.primary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Car Rental Configuration',
                    style:
                        AppTextStyles.headingSmall(color: AppColors.textPrimary)
                            .copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Available Car Types
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 2,
                children: [
                  const Icon(Icons.directions_car_outlined,
                      size: 14, color: AppColors.primary),
                  Text(
                    'Available Car Types',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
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
                  ...availableCarTypes.map((type) {
                    final isSelected = selectedCarTypes.contains(type);
                    return _buildSelectableChip(
                      label: type,
                      isSelected: isSelected,
                      onTap: () {
                        final updated = List<String>.from(selectedCarTypes);
                        if (isSelected) {
                          updated.remove(type);
                        } else {
                          updated.add(type);
                        }
                        onCarTypesChanged(updated);
                      },
                    );
                  }),
                  _buildAddMoreChip(
                    label: 'Add Car Type',
                    onTap: onAddCarTypeTap,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Popular Rental Cars
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.directions_car,
                            size: 15, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Popular Rental Cars',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.inputLabel(
                                    color: AppColors.textPrimary)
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
                    onTap: onAddRentalCarTap,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add,
                              size: 13, color: AppColors.primary),
                          const SizedBox(width: 3),
                          Text(
                            'Add Car',
                            style:
                                AppTextStyles.caption(color: AppColors.primary)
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
                'Add rental cars with category (Hatchback, Sedan, SUV, Luxury) and fuel type',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontSize: 9.5),
              ),
              const SizedBox(height: 10),
              if (popularCars.isEmpty)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.directions_car_outlined,
                          size: 26, color: AppColors.textHint),
                      const SizedBox(height: 4),
                      Text(
                        'No rental cars added yet',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textSecondary)
                            .copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap "+ Add Car" to list popular rental cars',
                        style: AppTextStyles.caption(color: AppColors.textHint)
                            .copyWith(fontSize: 9.5),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: popularCars.asMap().entries.map((entry) {
                    final index = entry.key;
                    final car = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: RentalVehicleCard(
                        vehicle: car,
                        onDelete: () => onDeletePopularCar(index),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 14),

              // Why Choose Us - Car Rental
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 2,
                children: [
                  const Icon(Icons.verified_outlined,
                      size: 14, color: AppColors.primary),
                  Text(
                    'Why Choose Us - Car Rental',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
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
                  ...availableCarWhyChoose.map((reason) {
                    final isSelected = selectedCarWhyChoose.contains(reason);
                    return _buildSelectableChip(
                      label: reason,
                      isSelected: isSelected,
                      onTap: () {
                        final updated = List<String>.from(selectedCarWhyChoose);
                        if (isSelected) {
                          updated.remove(reason);
                        } else {
                          updated.add(reason);
                        }
                        onCarWhyChooseChanged(updated);
                      },
                    );
                  }),
                  _buildAddMoreChip(
                    label: 'Add Reason',
                    onTap: onAddCarWhyChooseTap,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Doorstep Car Delivery Available
              _buildToggleOptionCard(
                title: 'Doorstep Car Delivery Available',
                subtitle:
                    'Deliver rental car directly to customer doorstep or chosen pickup spot',
                value: carDeliveryAvailable,
                onChanged: onCarDeliveryChanged,
                icon: Icons.car_rental_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ================= BIKE RENTAL OPTIONS =================
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.motorcycle,
                        color: AppColors.primary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Bike Rental Configuration',
                    style:
                        AppTextStyles.headingSmall(color: AppColors.textPrimary)
                            .copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Available Bike Types
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 2,
                children: [
                  const Icon(Icons.motorcycle_outlined,
                      size: 14, color: AppColors.primary),
                  Text(
                    'Available Bike Types',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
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
                  ...availableBikeTypes.map((type) {
                    final isSelected = selectedBikeTypes.contains(type);
                    return _buildSelectableChip(
                      label: type,
                      isSelected: isSelected,
                      onTap: () {
                        final updated = List<String>.from(selectedBikeTypes);
                        if (isSelected) {
                          updated.remove(type);
                        } else {
                          updated.add(type);
                        }
                        onBikeTypesChanged(updated);
                      },
                    );
                  }),
                  _buildAddMoreChip(
                    label: 'Add Bike Type',
                    onTap: onAddBikeTypeTap,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Available / Popular Bikes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.motorcycle,
                            size: 15, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Available / Popular Rental Bikes',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.inputLabel(
                                    color: AppColors.textPrimary)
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
                    onTap: onAddRentalBikeTap,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add,
                              size: 13, color: AppColors.primary),
                          const SizedBox(width: 3),
                          Text(
                            'Add Bike',
                            style:
                                AppTextStyles.caption(color: AppColors.primary)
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
                'Add rental bikes with category (Scooter, Cruiser, Sports) and fuel type',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontSize: 9.5),
              ),
              const SizedBox(height: 10),
              if (popularBikes.isEmpty)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.motorcycle_outlined,
                          size: 26, color: AppColors.textHint),
                      const SizedBox(height: 4),
                      Text(
                        'No rental bikes added yet',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textSecondary)
                            .copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap "+ Add Bike" to list available bikes',
                        style: AppTextStyles.caption(color: AppColors.textHint)
                            .copyWith(fontSize: 9.5),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: popularBikes.asMap().entries.map((entry) {
                    final index = entry.key;
                    final bike = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: RentalVehicleCard(
                        vehicle: bike,
                        onDelete: () => onDeletePopularBike(index),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 14),

              // Why Choose Us - Bike Rental
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 2,
                children: [
                  const Icon(Icons.verified_outlined,
                      size: 14, color: AppColors.primary),
                  Text(
                    'Why Choose Us - Bike Rental',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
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
                  ...availableBikeWhyChoose.map((reason) {
                    final isSelected = selectedBikeWhyChoose.contains(reason);
                    return _buildSelectableChip(
                      label: reason,
                      isSelected: isSelected,
                      onTap: () {
                        final updated =
                            List<String>.from(selectedBikeWhyChoose);
                        if (isSelected) {
                          updated.remove(reason);
                        } else {
                          updated.add(reason);
                        }
                        onBikeWhyChooseChanged(updated);
                      },
                    );
                  }),
                  _buildAddMoreChip(
                    label: 'Add Reason',
                    onTap: onAddBikeWhyChooseTap,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Doorstep Bike Delivery Available
              _buildToggleOptionCard(
                title: 'Doorstep Bike Delivery Available',
                subtitle:
                    'Deliver rental bike directly to customer doorstep or chosen pickup spot',
                value: bikeDeliveryAvailable,
                onChanged: onBikeDeliveryChanged,
                icon: Icons.two_wheeler_outlined,
              ),
            ],
          ),
        ),
      ],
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
      {required VoidCallback onTap, String label = 'Add Brand'}) {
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
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
            inactiveThumbColor: AppColors.textHint,
            inactiveTrackColor: AppColors.inputBorder,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
