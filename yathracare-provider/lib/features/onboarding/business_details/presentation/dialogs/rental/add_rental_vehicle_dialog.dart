import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_custom_option_dialog.dart';

/// Dialog for adding a new rental vehicle (car or bike).
class AddRentalVehicleDialog extends StatefulWidget {
  final bool isCar;
  final List<String> initialCategories;
  final List<String> initialFuelTypes;
  final ValueChanged<RentalVehicleItem> onAdd;
  final ValueChanged<String>? onCategoryAdded;
  final ValueChanged<String>? onFuelTypeAdded;

  const AddRentalVehicleDialog({
    super.key,
    required this.isCar,
    required this.initialCategories,
    required this.initialFuelTypes,
    required this.onAdd,
    this.onCategoryAdded,
    this.onFuelTypeAdded,
  });

  @override
  State<AddRentalVehicleDialog> createState() => _AddRentalVehicleDialogState();
}

class _AddRentalVehicleDialogState extends State<AddRentalVehicleDialog> {
  late final TextEditingController _nameController;
  late final List<String> _categoryList;
  late final List<String> _fuelList;
  late String _selectedCategory;
  late String _selectedFuel;
  String? _vehiclePhotoPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _categoryList = List<String>.from(widget.initialCategories);
    _fuelList = List<String>.from(widget.initialFuelTypes);
    _selectedCategory = _categoryList.first;
    _selectedFuel = _fuelList.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              widget.isCar ? Icons.directions_car : Icons.motorcycle,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.isCar ? 'Add Rental Car' : 'Add Rental Bike',
              style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                  .copyWith(fontSize: 15),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isCar ? 'Car Name / Model *' : 'Bike Name / Model *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(fontSize: 12),
                decoration: InputDecoration(
                  hintText: widget.isCar
                      ? 'e.g. Maruti Swift, Hyundai Creta'
                      : 'e.g. Royal Enfield Classic, Activa',
                  hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
                      .copyWith(fontSize: 11.5),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Category / Body Type *',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
                            .copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AddCustomOptionDialog(
                          title: widget.isCar
                              ? 'Add Car Category'
                              : 'Add Bike Category',
                          hint: widget.isCar
                              ? 'e.g. Luxury, Convertible, Minivan'
                              : 'e.g. Superbike, Electric Scooter',
                          onAdded: (newCat) {
                            setState(() {
                              if (!_categoryList.contains(newCat))
                                _categoryList.add(newCat);
                              _selectedCategory = newCat;
                            });
                            widget.onCategoryAdded?.call(newCat);
                          },
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_circle_outline,
                              size: 13, color: AppColors.primary),
                          const SizedBox(width: 3),
                          Text(
                            '+ Add Category',
                            style:
                                AppTextStyles.caption(color: AppColors.primary)
                                    .copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _categoryList.map((cat) {
                  final isSel = _selectedCategory == cat;
                  return InkWell(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: isSel
                                ? AppColors.primary
                                : AppColors.inputBorder),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSel
                              ? AppColors.textWhite
                              : AppColors.textPrimary,
                          fontWeight:
                              isSel ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Fuel Type *',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
                            .copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AddCustomOptionDialog(
                          title: 'Add Fuel Type',
                          hint: 'e.g. Hybrid, CNG, Bio-Fuel',
                          onAdded: (newFuel) {
                            setState(() {
                              if (!_fuelList.contains(newFuel))
                                _fuelList.add(newFuel);
                              _selectedFuel = newFuel;
                            });
                            widget.onFuelTypeAdded?.call(newFuel);
                          },
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_circle_outline,
                              size: 13, color: AppColors.primary),
                          const SizedBox(width: 3),
                          Text(
                            '+ Add Fuel Type',
                            style:
                                AppTextStyles.caption(color: AppColors.primary)
                                    .copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _fuelList.map((fuel) {
                  final isSel = _selectedFuel == fuel;
                  return InkWell(
                    onTap: () => setState(() => _selectedFuel = fuel),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: isSel
                                ? AppColors.primary
                                : AppColors.inputBorder),
                      ),
                      child: Text(
                        fuel,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSel
                              ? AppColors.textWhite
                              : AppColors.textPrimary,
                          fontWeight:
                              isSel ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    widget.isCar ? 'Car Photo' : 'Bike Photo',
                    style:
                        AppTextStyles.inputLabel(color: AppColors.textPrimary)
                            .copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text('(Optional)',
                      style:
                          AppTextStyles.caption(color: AppColors.textSecondary)
                              .copyWith(fontSize: 10)),
                ],
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () {
                  setState(() {
                    _vehiclePhotoPath = _vehiclePhotoPath == null
                        ? (widget.isCar
                            ? AppImages.car1
                            : 'assets/images/bike.png')
                        : null;
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: _vehiclePhotoPath != null
                        ? AppColors.primary.withValues(alpha: 0.05)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _vehiclePhotoPath != null
                          ? AppColors.primary
                          : AppColors.inputBorder,
                      width: _vehiclePhotoPath != null ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _vehiclePhotoPath != null
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : const Color(0xFFEFF0F3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          _vehiclePhotoPath != null
                              ? Icons.check_circle
                              : (widget.isCar
                                  ? Icons.add_a_photo_outlined
                                  : Icons.motorcycle_outlined),
                          size: 18,
                          color: _vehiclePhotoPath != null
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _vehiclePhotoPath != null
                                  ? (widget.isCar
                                      ? 'Car Photo Attached'
                                      : 'Bike Photo Attached')
                                  : (widget.isCar
                                      ? 'Add Car Photo'
                                      : 'Add Bike Photo'),
                              style: AppTextStyles.bodyMedium(
                                      color: AppColors.textPrimary)
                                  .copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _vehiclePhotoPath != null
                                  ? 'Tap to remove photo'
                                  : 'Tap to attach photo (Optional)',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: _vehiclePhotoPath != null
                                    ? AppColors.primary
                                    : AppColors.textHint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textWhite,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please enter vehicle name'),
                    backgroundColor: AppColors.error),
              );
              return;
            }

            final newVehicle = RentalVehicleItem(
              id: 'rv_${DateTime.now().millisecondsSinceEpoch}',
              name: name,
              vehicleType: widget.isCar ? 'Car' : 'Bike',
              category: _selectedCategory,
              fuelType: _selectedFuel,
              pricePerDay: null,
              imagePath: _vehiclePhotoPath ??
                  (widget.isCar ? AppImages.car1 : 'assets/images/bike.png'),
            );

            widget.onAdd(newVehicle);
            Navigator.of(context).pop();
          },
          child: Text(widget.isCar ? 'Add Car' : 'Add Bike'),
        ),
      ],
    );
  }
}
