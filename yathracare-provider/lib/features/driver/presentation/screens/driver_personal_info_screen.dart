import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/driver/presentation/widgets/driver_stepper_header.dart';
import 'package:yathracare_provider/features/driver/providers/driver_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/vehicle_brand_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/brands_selection_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/providers/vehicle_brand_catalog_provider.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_map_picker_sheet.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/language_selector_widget.dart';

class DriverPersonalInfoScreen extends ConsumerStatefulWidget {
  const DriverPersonalInfoScreen({super.key});

  @override
  ConsumerState<DriverPersonalInfoScreen> createState() => _DriverPersonalInfoScreenState();
}

class _DriverPersonalInfoScreenState extends ConsumerState<DriverPersonalInfoScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;
  late TextEditingController _addressController;
  late TextEditingController _idNumberController;
  late TextEditingController _aboutController;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    final model = ref.read(driverPersonalInfoProvider);
    _nameController = TextEditingController(text: model.fullName);
    _phoneController = TextEditingController(text: model.mobileNumber);
    _emailController = TextEditingController(text: model.emailAddress);
    _ageController = TextEditingController(text: model.age);
    _addressController = TextEditingController(text: model.address);
    _idNumberController = TextEditingController(text: model.idNumber);
    _aboutController = TextEditingController(text: model.aboutMe);
    _latitude = model.latitude;
    _longitude = model.longitude;

    if (model.id == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hydrateFromBackend();
      });
    }
  }

  Future<void> _hydrateFromBackend() async {
    final res = await ref
        .read(driverProfileUpdateProvider.notifier)
        .fetchProfileIfNeeded();
    if (!mounted || res == null || !res.success || res.data?.id == null) {
      return;
    }
    final hydrated = ref.read(driverPersonalInfoProvider);
    setState(() {
      _nameController.text = hydrated.fullName;
      _phoneController.text = hydrated.mobileNumber;
      _emailController.text = hydrated.emailAddress;
      _ageController.text = hydrated.age;
      _addressController.text = hydrated.address;
      _idNumberController.text = hydrated.idNumber;
      _aboutController.text = hydrated.aboutMe;
      _latitude = hydrated.latitude;
      _longitude = hydrated.longitude;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _idNumberController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _onNextPressed() async {
    final updateState = ref.read(driverProfileUpdateProvider);
    if (updateState.isLoading) {
      return;
    }

    final nameVal = _nameController.text.trim();
    final phoneVal = _phoneController.text.trim();
    final emailVal = _emailController.text.trim();
    final ageVal = _ageController.text.trim();
    final addressVal = _addressController.text.trim();
    final idNumberVal = _idNumberController.text.trim();
    final aboutVal = _aboutController.text.trim();

    if (nameVal.isEmpty || phoneVal.isEmpty || ageVal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields (Name, Mobile, Age)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final currentModel = ref.read(driverPersonalInfoProvider);
    final updatedModel = currentModel.copyWith(
      fullName: nameVal,
      mobileNumber: phoneVal,
      emailAddress: emailVal,
      age: ageVal,
      address: addressVal,
      latitude: _latitude,
      longitude: _longitude,
      idNumber: idNumberVal,
      aboutMe: aboutVal,
    );

    ref.read(driverPersonalInfoProvider.notifier).setFromModel(updatedModel);

    final response = await ref
        .read(driverProfileUpdateProvider.notifier)
        .submitProfile(updatedModel);

    if (!mounted) return;

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Driver profile saved successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pushNamed(AppRouter.driverUploadDocuments);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Failed to save driver profile. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showAddCustomDialog({
    required String title,
    required String hint,
    required ValueChanged<String> onAdd,
  }) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: AppTextStyles.headingSmall(color: AppColors.textPrimary)),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.inputHint(color: AppColors.textHint),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final val = textController.text.trim();
              if (val.isNotEmpty) {
                onAdd(val);
              }
              Navigator.pop(ctx);
            },
            child: const Text('ADD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showMockPhotoPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profile Photo (Mock)',
                      style: AppTextStyles.headingSmall(color: AppColors.textPrimary).copyWith(fontSize: 15),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Ready for API',
                        style: AppTextStyles.caption(color: AppColors.primary).copyWith(fontSize: 9.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF5FD),
                    child: Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                  ),
                  title: Text('Take Photo (Mock)', style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)),
                  subtitle: Text('Capture profile picture using camera', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                  onTap: () {
                    ref.read(driverPersonalInfoProvider.notifier).updateProfileImage(AppImages.driver);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Mock photo updated successfully!'), duration: Duration(seconds: 1)),
                    );
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF5FD),
                    child: Icon(Icons.photo_library_outlined, color: AppColors.primary),
                  ),
                  title: Text('Choose from Gallery (Mock)', style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)),
                  subtitle: Text('Select an image from local storage', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                  onTap: () {
                    ref.read(driverPersonalInfoProvider.notifier).updateProfileImage(AppImages.driver);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Mock photo selected from gallery!'), duration: Duration(seconds: 1)),
                    );
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.error.withValues(alpha: 0.1),
                    child: const Icon(Icons.delete_outline, color: AppColors.error),
                  ),
                  title: Text('Remove Photo', style: AppTextStyles.bodyMedium(color: AppColors.error)),
                  onTap: () {
                    ref.read(driverPersonalInfoProvider.notifier).updateProfileImage(null);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(driverPersonalInfoProvider);
    final notifier = ref.read(driverPersonalInfoProvider.notifier);
    final isSubmitting = ref.watch(driverProfileUpdateProvider).isLoading;
    final brandCatalogAsync = ref.watch(vehicleBrandCatalogProvider);
    final brandCatalogCategories =
        brandCatalogAsync.valueOrNull?.categories ?? const <VehicleBrandCategoryGroup>[];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.businessType,
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title (No top back arrow)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personal Info',
                    style: AppTextStyles.headingMedium(color: AppColors.textPrimary).copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    "Let's get to know you better",
                    style: AppTextStyles.bodySmall(color: AppColors.textSecondary).copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 3-Step Stepper Header (Step 1 active)
              const DriverStepperHeader(currentStep: 1),

              const SizedBox(height: 16),

              // Circular Photo Upload Box with mock data & API integration readiness
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _showMockPhotoPicker(context),
                      child: Stack(
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFEFF5FD),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            child: model.profileImagePath != null
                                ? ClipOval(
                                    child: Image.asset(
                                      model.profileImagePath!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  )
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.camera_alt_outlined, color: AppColors.primary, size: 26),
                                      SizedBox(height: 4),
                                      Text(
                                        'Upload Photo',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildRequiredLabel('Upload a clear photo of yours'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Full Name Field
              _buildRequiredLabel('Full Name'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _nameController,
                hintText: 'Enter your Full Name',
              ),

              const SizedBox(height: 14),

              // Mobile Number Field with +91 prefix
              _buildRequiredLabel('Mobile Number'),
              const SizedBox(height: 6),
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F5FB),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '+91',
                            style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down, size: 16, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(fontSize: 11.5),
                        decoration: const InputDecoration(
                          hintText: 'Enter your mobile number',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Email Address Field
              _buildRequiredLabel('Email Address'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _emailController,
                hintText: 'Enter your email Address',
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 14),

              // Age Field (Required)
              _buildRequiredLabel('Age'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _ageController,
                hintText: 'Enter your age (e.g. 28)',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 14),

              // Gender Options
              _buildRequiredLabel('Gender'),
              const SizedBox(height: 6),
              Row(
                children: ['Male', 'Female', 'Prefer not to say'].map((g) {
                  final isSel = model.gender == g;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => notifier.updateGender(g),
                      child: Container(
                        height: 38,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFFEFF5FD) : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSel ? AppColors.primary : AppColors.inputBorder,
                            width: isSel ? 1.2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          g,
                          style: AppTextStyles.bodySmall(
                            color: isSel ? AppColors.primary : AppColors.textPrimary,
                          ).copyWith(
                            fontSize: 10.5,
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 14),

              // Address Field
              _buildRequiredLabel('Address'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _addressController,
                hintText: 'Enter your address with pincode',
              ),

              const SizedBox(height: 8),
              BusinessLocationMapCard(
                latitude: _latitude,
                longitude: _longitude,
                address: _addressController.text.isNotEmpty ? _addressController.text : null,
                onPickLocation: () async {
                  final result = await showBusinessMapPicker(
                    context: context,
                    initialLatitude: _latitude,
                    initialLongitude: _longitude,
                    initialAddress: _addressController.text.trim(),
                  );
                  if (result != null) {
                    setState(() {
                      _latitude = result.latitude;
                      _longitude = result.longitude;
                      if (_addressController.text.trim().isEmpty && result.formattedAddress != null) {
                        _addressController.text = result.formattedAddress!;
                      }
                    });
                  }
                },
                onClearLocation: () {
                  setState(() {
                    _latitude = null;
                    _longitude = null;
                  });
                },
              ),

              const SizedBox(height: 14),

              // Aadhar Number / Driving License No
              _buildRequiredLabel('Aadhar Number/ Driving License No'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _idNumberController,
                hintText: 'Enter any of your ID Number',
              ),

              const SizedBox(height: 14),

              // Years Of Experience Dropdown
              _buildRequiredLabel('Years Of Experience'),
              const SizedBox(height: 6),
              _buildDropdownField<String>(
                value: model.yearsOfExperience,
                items: const ['1-3 years', '3-5 years', '5-10 years', '10+ years'],
                onChanged: (val) {
                  if (val != null) notifier.updateYearsOfExperience(val);
                },
              ),

              const SizedBox(height: 14),

              // Availability Dropdown
              _buildRequiredLabel('Availability'),
              const SizedBox(height: 6),
              _buildDropdownField<String>(
                value: model.availability,
                items: const ['Full time', 'Part time', 'Weekend', 'Shift'],
                onChanged: (val) {
                  if (val != null) notifier.updateAvailability(val);
                },
              ),

              const SizedBox(height: 14),

              // Language Section with checkboxes
              LanguageSelectorWidget(
                languages: model.languages,
                onAddLanguage: (lang) => notifier.addLanguage(lang),
                onRemoveLanguage: (lang) => notifier.removeLanguage(lang),
                label: 'Language',
                isRequired: true,
              ),

              const SizedBox(height: 14),

              // Brands Experienced With Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: BrandsSelectionSection(
                  title: 'Brands Experienced With',
                  isRequired: true,
                  availableBrands: const [
                    'Maruti Suzuki',
                    'Hyundai',
                    'Tata',
                    'Honda',
                    'Toyota',
                    'Mahindra',
                  ],
                  selectedBrands: model.brandsExperienced,
                  selectedVehicleCategories: model.vehicleCategories,
                  filterByVehicleCategories: true,
                  categoryGroups: brandCatalogCategories,
                  isLoadingCatalog: brandCatalogAsync.isLoading,
                  onBrandsChanged: notifier.setBrandsExperienced,
                  onAddBrandTap: () {
                    _showAddCustomDialog(
                      title: 'Add Brand',
                      hint: 'e.g. BMW, Audi, Volvo',
                      onAdd: (b) => notifier.addCustomBrand(b),
                    );
                  },
                ),
              ),

              const SizedBox(height: 14),

              // ================= VEHICLE CATEGORIES SECTION =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_car_outlined, size: 16, color: AppColors.primary),
                            const SizedBox(width: 6),
                            _buildRequiredLabel('Vehicle Categories'),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            _showAddCustomDialog(
                              title: 'Add Vehicle Category',
                              hint: 'e.g. Vintage Cars, Luxury Van, Bus',
                              onAdd: (cat) => notifier.addCustomVehicleCategory(cat),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add, size: 12, color: AppColors.primary),
                                SizedBox(width: 2),
                                Text(
                                  'Add Other',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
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
                      'Select the vehicle categories you are eligible & available to drive',
                      style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...{
                          ...VehicleBrandCatalogData.canonicalCategories,
                          'Hatchback',
                          'Sedan',
                          'SUV',
                          'Luxury Cars',
                          'MUV / Van',
                          'Auto / Three Wheeler',
                          'Commercial Vehicle',
                          ...model.vehicleCategories,
                        }.map((cat) {
                          final isSel = model.vehicleCategories.contains(cat);
                          return GestureDetector(
                            onTap: () => notifier.toggleVehicleCategory(cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFFEFF5FD) : AppColors.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSel ? AppColors.primary : AppColors.inputBorder,
                                  width: isSel ? 1.2 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    cat,
                                    style: AppTextStyles.bodySmall(
                                      color: isSel ? AppColors.primary : AppColors.textPrimary,
                                    ).copyWith(
                                      fontSize: 10.5,
                                      fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                                    ),
                                  ),
                                  if (isSel) ...[
                                    const SizedBox(width: 4),
                                    const Icon(Icons.check_circle, size: 14, color: AppColors.primary),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ================= SERVICES OFFERED SECTION =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.miscellaneous_services_outlined, size: 16, color: AppColors.primary),
                            const SizedBox(width: 6),
                            _buildRequiredLabel('Services Offered'),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            _showAddCustomDialog(
                              title: 'Add Other Driver Service',
                              hint: 'e.g. Night Shift Driving, Valet Parking',
                              onAdd: (srv) => notifier.addCustomServiceOffered(srv),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add, size: 12, color: AppColors.primary),
                                SizedBox(width: 2),
                                Text(
                                  'Add Other',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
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
                      'Check all the services you offer as a driver',
                      style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 10),
                    ...{
                      'Local Rides',
                      'Outstation',
                      'Airport Drop',
                      'Cooperate Rides',
                      ...model.servicesOffered,
                    }.map((service) {
                      final isChecked = model.servicesOffered.contains(service);
                      return _buildCheckboxOptionRow(
                        title: service,
                        value: isChecked,
                        onChanged: (_) => notifier.toggleServiceOffered(service),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ================= SERVICE HIGHLIGHTS & ASSURANCES =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_outlined, size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Service Assurances & Features',
                          style: AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Check the quality assurances you provide to passengers',
                      style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 10),
                    _buildCheckboxOptionRow(
                      title: 'Safe and Trusted',
                      subtitle: 'Clean background check, safe driving and verified experience',
                      value: model.safeAndTrusted,
                      icon: Icons.shield_outlined,
                      onChanged: (val) => notifier.toggleSafeAndTrusted(val),
                    ),
                    _buildCheckboxOptionRow(
                      title: 'On Time Service',
                      subtitle: 'Punctual arrival and on-time trip schedule guarantee',
                      value: model.onTimeService,
                      icon: Icons.access_time_outlined,
                      onChanged: (val) => notifier.toggleOnTimeService(val),
                    ),
                    _buildCheckboxOptionRow(
                      title: 'Clean and Hygiene',
                      subtitle: 'Clean and well-maintained ride and hygiene standards',
                      value: model.cleanAndHygiene,
                      icon: Icons.clean_hands_outlined,
                      onChanged: (val) => notifier.toggleCleanAndHygiene(val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // About Me Textarea
              _buildRequiredLabel('About Me'),
              const SizedBox(height: 6),
              Container(
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _aboutController,
                        maxLines: null,
                        maxLength: 150,
                        style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(fontSize: 11),
                        decoration: const InputDecoration(
                          hintText: 'Tell customers a little about yourself.',
                          border: InputBorder.none,
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (text) => setState(() {}),
                      ),
                    ),
                    Text(
                      '${_aboutController.text.length}/150',
                      style: AppTextStyles.caption(color: AppColors.textHint).copyWith(fontSize: 9.5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Bottom Navigation Row: [BACK] on left, [NEXT →] on right
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRouter.businessType,
                          (route) => false,
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary, width: 1.2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'BACK',
                          style: AppTextStyles.headingSmall(color: AppColors.primary).copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: isSubmitting ? 'SAVING...' : 'NEXT →',
                      height: 48,
                      borderRadius: 12,
                      isLoading: isSubmitting,
                      onPressed: isSubmitting ? null : _onNextPressed,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildRequiredLabel(String label) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.inputBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Center(
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(fontSize: 11.5),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.inputHint(color: AppColors.textHint).copyWith(fontSize: 11),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.inputBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textPrimary),
          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(fontSize: 11),
          onChanged: onChanged,
          items: items.map((T item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text('$item'),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCheckboxOptionRow({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    IconData? icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: value ? const Color(0xFFF0F5FF) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value ? AppColors.primary.withValues(alpha: 0.5) : AppColors.inputBorder,
          width: value ? 1.2 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: value ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(
                      fontSize: 11.5,
                      fontWeight: value ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Checkbox(
              value: value,
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (val) => onChanged(val ?? false),
            ),
          ],
        ),
      ),
    );
  }
}
