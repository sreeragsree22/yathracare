import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/crop_image_dialog.dart';
import 'package:yathra_care/features/vehicles/providers/user_vehicles_providers.dart';

class AddVehicleBottomSheet extends ConsumerStatefulWidget {
  const AddVehicleBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (_) => const AddVehicleBottomSheet(),
    );
  }

  @override
  ConsumerState<AddVehicleBottomSheet> createState() => _AddVehicleBottomSheetState();
}

class _AddVehicleBottomSheetState extends ConsumerState<AddVehicleBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _regNumController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImageFile;
  bool _isSubmitting = false;
  String _selectedFuel = 'Petrol';
  String _selectedBody = 'Sedan';
  String _selectedYear = '2024';

  @override
  void dispose() {
    _nameController.dispose();
    _regNumController.dispose();
    super.dispose();
  }

  Future<void> _pickAndCropImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(source: source);
      if (picked == null) return;
      final file = File(picked.path);
      if (!mounted) return;
      final cropped = await CropImageDialog.show(context, file);
      if (cropped != null) {
        setState(() {
          _selectedImageFile = cropped;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick/crop image: $e')),
        );
      }
    }
  }

  void _showImageSourcePicker() {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt_rounded, color: cs.primary),
              title: const Text('Take Photo (Camera)'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndCropImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library_rounded, color: cs.primary),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndCropImage(ImageSource.gallery);
              },
            ),
            if (_selectedImageFile != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                title: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _selectedImageFile = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final nameVal = _nameController.text.trim();
    final regVal = _regNumController.text.trim().toUpperCase();

    final model = nameVal;
    final brand = nameVal;

    final newModel = UserVehicleModel(
      id: '',
      vehicleType: 'car',
      brand: brand,
      model: model,
      variant: _selectedBody,
      fuelType: _selectedFuel,
      registrationNumber: regVal,
      year: int.tryParse(_selectedYear) ?? 2024,
      isActive: true,
    );

    setState(() => _isSubmitting = true);

    try {
      final created = await ref.read(userVehiclesProvider.notifier).addVehicle(
        newModel,
        imageFile: _selectedImageFile,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${created.displayName} added successfully!'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        final errorMsg = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add vehicle: $errorMsg'),
            backgroundColor: AppColors.sosRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, bottomInset + 20.0),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add New Vehicle',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),

              // Image Upload Container (Croppable & Contained)
              InkWell(
                onTap: _showImageSourcePicker,
                borderRadius: BorderRadius.circular(12.0),
                child: Container(
                  width: double.infinity,
                  height: 110.0,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: cs.outline, width: 0.8),
                  ),
                  child: _selectedImageFile != null
                      ? Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12.0),
                                child: Image.file(
                                  _selectedImageFile!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(160),
                                  borderRadius: BorderRadius.circular(20.0),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.edit, size: 12.0, color: Colors.white),
                                    SizedBox(width: 4.0),
                                    Text(
                                      'Change Photo',
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: cs.primary, size: 28.0),
                            const SizedBox(height: 6.0),
                            Text(
                              'Upload / Crop Vehicle Photo (Optional)',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16.0),

              // Vehicle Name Input (Required)
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Vehicle Model / Name *',
                  hintText: 'e.g. Swift or Creta',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter vehicle name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14.0),

              // Registration Number Input (Required)
              TextFormField(
                controller: _regNumController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Registration Number *',
                  hintText: 'e.g. KL 01 AB1601',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter registration number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14.0),

              // Fuel Type (Required) & Body Type (Optional) Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedFuel,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Fuel Type *',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 12.0),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Petrol', child: Text('Petrol', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'Diesel', child: Text('Diesel', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'EV', child: Text('EV', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'CNG', child: Text('CNG', overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) => setState(() => _selectedFuel = val!),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedBody,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Body Type (Optional)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 12.0),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Sedan', child: Text('Sedan', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'Hatchback', child: Text('Hatchback', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'SUV', child: Text('SUV', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'Bike', child: Text('Bike', overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) => setState(() => _selectedBody = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14.0),

              // Year Dropdown (Optional)
              DropdownButtonFormField<String>(
                initialValue: _selectedYear,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Model Year (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 12.0),
                ),
                items: const [
                  DropdownMenuItem(value: '2024', child: Text('2024')),
                  DropdownMenuItem(value: '2023', child: Text('2023')),
                  DropdownMenuItem(value: '2022', child: Text('2022')),
                  DropdownMenuItem(value: '2021', child: Text('2021')),
                ],
                onChanged: (val) => setState(() => _selectedYear = val!),
              ),
              const SizedBox(height: 20.0),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20.0,
                          height: 20.0,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                        )
                      : const Text(
                          'Add Vehicle',
                          style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
