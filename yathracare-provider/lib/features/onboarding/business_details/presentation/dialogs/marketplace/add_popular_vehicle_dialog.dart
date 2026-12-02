import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';

/// Dialog for adding a popular vehicle to Marketplace.
class AddPopularVehicleDialog extends StatefulWidget {
  final ValueChanged<MarketplacePopularVehicleItem> onAdd;

  const AddPopularVehicleDialog({
    super.key,
    required this.onAdd,
  });

  @override
  State<AddPopularVehicleDialog> createState() =>
      _AddPopularVehicleDialogState();
}

class _AddPopularVehicleDialogState extends State<AddPopularVehicleDialog> {
  late final TextEditingController _nameController;
  String _selectedCategory = 'Sedan';
  String _selectedFuel = 'Petrol';
  String _selectedImagePath = AppImages.car1;

  final List<String> _categories = const [
    'Sedan',
    'Hatchback',
    'SUV',
    'Luxury',
    'Vans'
  ];
  final List<String> _fuelTypes = const [
    'Petrol',
    'Diesel',
    'Electric',
    'CNG',
    'Hybrid'
  ];
  final List<Map<String, String>> _sampleImages = const [
    {'label': 'Hatchback', 'path': AppImages.car1},
    {'label': 'Sedan', 'path': AppImages.car2},
    {'label': 'SUV', 'path': AppImages.car3},
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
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
            child: const Icon(Icons.directions_car,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Add Popular Vehicle',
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
                'Vehicle Name *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'e.g. Maruti Swift, Honda City',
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
                children: _categories.map((cat) {
                  final isSel = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    labelStyle: TextStyle(
                      fontSize: 10.5,
                      color: isSel ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                    ),
                    selected: isSel,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    onSelected: (val) {
                      if (val) {
                        setState(() => _selectedCategory = cat);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'Fuel Type *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _fuelTypes.map((fuel) {
                  final isSel = _selectedFuel == fuel;
                  return ChoiceChip(
                    label: Text(fuel),
                    labelStyle: TextStyle(
                      fontSize: 10.5,
                      color: isSel ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                    ),
                    selected: isSel,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    onSelected: (val) {
                      if (val) {
                        setState(() => _selectedFuel = fuel);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'Select Vehicle Image *',
                style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                    .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Row(
                children: _sampleImages.map((img) {
                  final isSelected = _selectedImagePath == img['path'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedImagePath = img['path']!);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                          color: isSelected
                              ? const Color(0xFFEFF5FF)
                              : Colors.white,
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 38,
                              child: Image.asset(
                                img['path']!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.directions_car,
                                    size: 24,
                                    color: AppColors.primary),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              img['label']!,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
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

            final newVehicle = MarketplacePopularVehicleItem(
              id: 'pv_${DateTime.now().millisecondsSinceEpoch}',
              name: name,
              category: _selectedCategory,
              fuelType: _selectedFuel,
              imagePath: _selectedImagePath,
            );

            widget.onAdd(newVehicle);
            Navigator.of(context).pop();
          },
          child: const Text('Add Vehicle'),
        ),
      ],
    );
  }
}
