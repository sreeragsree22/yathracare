import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/taxi_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/custom_input_dialog.dart';

/// Dialog for adding a fleet car to Taxi Service.
class AddTaxiCarDialog extends StatefulWidget {
  final ValueChanged<TaxiVehicleItem> onAdd;

  const AddTaxiCarDialog({
    super.key,
    required this.onAdd,
  });

  @override
  State<AddTaxiCarDialog> createState() => _AddTaxiCarDialogState();
}

class _AddTaxiCarDialogState extends State<AddTaxiCarDialog> {
  late final TextEditingController _modelController;
  late final List<String> _vehicleTypes;
  late final List<int> _seatingCapacities;
  late final List<String> _colors;

  late String _selectedType;
  late int _selectedSeats;
  late String _selectedColor;
  String? _taxiPhotoPath;

  @override
  void initState() {
    super.initState();
    _modelController = TextEditingController();
    _vehicleTypes = List<String>.from(TaxiConstants.defaultVehicleTypes);
    _seatingCapacities = List<int>.from(TaxiConstants.defaultSeatingCapacities);
    _colors = List<String>.from(TaxiConstants.defaultColors);

    _selectedType = _vehicleTypes.first;
    _selectedSeats = _seatingCapacities.first;
    _selectedColor = _colors.first;
  }

  @override
  void dispose() {
    _modelController.dispose();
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
            child: const Icon(Icons.local_taxi_outlined,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Add Taxi Fleet Car',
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
                'Car / Model Name *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _modelController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'e.g. Toyota Innova Crysta, Maruti Dzire',
                  hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
                      .copyWith(fontSize: 11.5),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Vehicle Type / Category *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ..._vehicleTypes.map((type) {
                    final isSel = _selectedType == type;
                    return InkWell(
                      onTap: () => setState(() => _selectedType = type),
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
                          type,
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
                  }),
                  InkWell(
                    onTap: () async {
                      final customVal = await showDialog<String>(
                        context: context,
                        builder: (_) => const CustomInputDialog(
                          title: 'Add Custom Vehicle Type',
                          hint: 'e.g. Minivan, Compact SUV',
                        ),
                      );
                      if (customVal != null && customVal.isNotEmpty) {
                        setState(() {
                          if (!_vehicleTypes.contains(customVal)) {
                            _vehicleTypes.add(customVal);
                          }
                          _selectedType = customVal;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 13, color: AppColors.primary),
                          SizedBox(width: 3),
                          Text(
                            'Add Type',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Seating Capacity *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ..._seatingCapacities.map((seats) {
                    final isSel = _selectedSeats == seats;
                    return InkWell(
                      onTap: () => setState(() => _selectedSeats = seats),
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
                          '$seats Seater',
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
                  }),
                  InkWell(
                    onTap: () async {
                      final customVal = await showDialog<String>(
                        context: context,
                        builder: (_) => const CustomInputDialog(
                          title: 'Add Custom Seating Capacity',
                          hint: 'e.g. 10',
                          isNumeric: true,
                        ),
                      );
                      if (customVal != null && customVal.isNotEmpty) {
                        final parsed = int.tryParse(customVal);
                        if (parsed != null && parsed > 0) {
                          setState(() {
                            if (!_seatingCapacities.contains(parsed)) {
                              _seatingCapacities.add(parsed);
                              _seatingCapacities.sort();
                            }
                            _selectedSeats = parsed;
                          });
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 13, color: AppColors.primary),
                          SizedBox(width: 3),
                          Text(
                            'Add Seats',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Car Color *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ..._colors.map((color) {
                    final isSel = _selectedColor == color;
                    return InkWell(
                      onTap: () => setState(() => _selectedColor = color),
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
                          color,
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
                  }),
                  InkWell(
                    onTap: () async {
                      final customVal = await showDialog<String>(
                        context: context,
                        builder: (_) => const CustomInputDialog(
                          title: 'Add Custom Color',
                          hint: 'e.g. Matte Black, Golden, Navy',
                        ),
                      );
                      if (customVal != null && customVal.isNotEmpty) {
                        setState(() {
                          if (!_colors.contains(customVal)) {
                            _colors.add(customVal);
                          }
                          _selectedColor = customVal;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 13, color: AppColors.primary),
                          SizedBox(width: 3),
                          Text(
                            'Add Color',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Car Photo',
                    style: AppTextStyles.inputLabel(
                            color: AppColors.textPrimary)
                        .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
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
                    _taxiPhotoPath = _taxiPhotoPath == null
                        ? 'assets/images/car1.png'
                        : null;
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: _taxiPhotoPath != null
                        ? AppColors.primary.withValues(alpha: 0.05)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _taxiPhotoPath != null
                          ? AppColors.primary
                          : AppColors.inputBorder,
                      width: _taxiPhotoPath != null ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _taxiPhotoPath != null
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : const Color(0xFFEFF0F3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          _taxiPhotoPath != null
                              ? Icons.check_circle
                              : Icons.add_a_photo_outlined,
                          size: 18,
                          color: _taxiPhotoPath != null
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
                              _taxiPhotoPath != null
                                  ? 'Car Photo Attached'
                                  : 'Add Car Photo',
                              style: AppTextStyles.bodyMedium(
                                      color: AppColors.textPrimary)
                                  .copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _taxiPhotoPath != null
                                  ? 'Tap to remove photo'
                                  : 'Tap to attach photo (Optional)',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: _taxiPhotoPath != null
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
            final model = _modelController.text.trim();
            if (model.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please enter car model name'),
                    backgroundColor: AppColors.error),
              );
              return;
            }

            final newTaxi = TaxiVehicleItem(
              id: 'taxi_${DateTime.now().millisecondsSinceEpoch}',
              modelName: model,
              carNumber: '',
              vehicleType: _selectedType,
              seatingCapacity: _selectedSeats,
              color: _selectedColor,
              isAvailable: true,
              imagePath: _taxiPhotoPath ?? '',
            );

            widget.onAdd(newTaxi);
            Navigator.of(context).pop();
          },
          child: const Text('Add Car'),
        ),
      ],
    );
  }
}
