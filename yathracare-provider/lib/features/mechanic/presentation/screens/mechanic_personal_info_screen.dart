import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/mechanic/presentation/widgets/mechanic_stepper_header.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_map_picker_sheet.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/language_selector_widget.dart';

class MechanicPersonalInfoScreen extends ConsumerStatefulWidget {
  const MechanicPersonalInfoScreen({super.key});

  @override
  ConsumerState<MechanicPersonalInfoScreen> createState() =>
      _MechanicPersonalInfoScreenState();
}

class _MechanicPersonalInfoScreenState
    extends ConsumerState<MechanicPersonalInfoScreen> {
  late TextEditingController _nameController;
  late TextEditingController _contactController;
  late TextEditingController _whatsappController;
  late TextEditingController _workAreaController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _idNumberController;
  late TextEditingController _aboutController;
  bool _sameAsContact = false;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    final model = ref.read(mechanicPersonalInfoProvider);
    _nameController = TextEditingController(text: model.fullName);
    final initialContact = model.contactNumber.isNotEmpty
        ? model.contactNumber
        : model.mobileNumber;
    _contactController = TextEditingController(text: initialContact);
    _whatsappController = TextEditingController(
        text: model.whatsappNumber.isNotEmpty
            ? model.whatsappNumber
            : initialContact);
    _workAreaController = TextEditingController(text: model.workAreaName);
    _sameAsContact = _whatsappController.text.isNotEmpty &&
        _whatsappController.text == _contactController.text;
    _emailController = TextEditingController(text: model.emailAddress);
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
        .read(mechanicProfileUpdateProvider.notifier)
        .fetchProfileIfNeeded();
    if (!mounted || res == null || !res.success || res.profileModel?.id == null) {
      return;
    }
    final hydrated = ref.read(mechanicPersonalInfoProvider);
    setState(() {
      _nameController.text = hydrated.fullName;
      final contact = hydrated.contactNumber.isNotEmpty
          ? hydrated.contactNumber
          : hydrated.mobileNumber;
      _contactController.text = contact;
      _whatsappController.text = hydrated.whatsappNumber.isNotEmpty
          ? hydrated.whatsappNumber
          : contact;
      _workAreaController.text = hydrated.workAreaName;
      _sameAsContact = _whatsappController.text.isNotEmpty &&
          _whatsappController.text == _contactController.text;
      _emailController.text = hydrated.emailAddress;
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
    _contactController.dispose();
    _whatsappController.dispose();
    _workAreaController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _idNumberController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _onNextPressed() async {
    final updateState = ref.read(mechanicProfileUpdateProvider);
    if (updateState.isLoading) {
      return;
    }

    final nameVal = _nameController.text.trim();
    final contactVal = _contactController.text.trim();
    final whatsappVal =
        _sameAsContact ? contactVal : _whatsappController.text.trim();
    final workAreaVal = _workAreaController.text.trim();
    final emailVal = _emailController.text.trim();
    final addressVal = _addressController.text.trim();
    final idNumberVal = _idNumberController.text.trim();
    final aboutVal = _aboutController.text.trim();

    if (nameVal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your full name'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (contactVal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your contact number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (workAreaVal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your work area name'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (emailVal.isNotEmpty &&
        (!emailVal.contains('@') || !emailVal.contains('.'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final currentModel = ref.read(mechanicPersonalInfoProvider);
    final updatedModel = currentModel.copyWith(
      fullName: nameVal,
      mobileNumber: contactVal,
      contactNumber: contactVal,
      whatsappNumber: whatsappVal,
      workAreaName: workAreaVal,
      emailAddress: emailVal,
      address: addressVal,
      latitude: _latitude,
      longitude: _longitude,
      idNumber: idNumberVal,
      aboutMe: aboutVal,
    );

    ref.read(mechanicPersonalInfoProvider.notifier).setFromModel(updatedModel);

    final response = await ref
        .read(mechanicProfileUpdateProvider.notifier)
        .submitProfile(updatedModel);

    if (!mounted) return;

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Mechanic profile updated successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pushNamed(AppRouter.mechanicSpecialization);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Failed to update mechanic profile. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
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
                      style: AppTextStyles.headingSmall(
                              color: AppColors.textPrimary)
                          .copyWith(fontSize: 15),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Ready for API',
                        style: AppTextStyles.caption(color: AppColors.primary)
                            .copyWith(
                                fontSize: 9.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF5FD),
                    child: Icon(Icons.camera_alt_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text('Take Photo (Mock)',
                      style: AppTextStyles.bodyMedium(
                          color: AppColors.textPrimary)),
                  subtitle: Text('Capture profile picture using camera',
                      style: AppTextStyles.caption(
                          color: AppColors.textSecondary)),
                  onTap: () {
                    ref
                        .read(mechanicPersonalInfoProvider.notifier)
                        .updateProfileImage(AppImages.mechanic);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Mock photo updated successfully!'),
                          duration: Duration(seconds: 1)),
                    );
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF5FD),
                    child: Icon(Icons.photo_library_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text('Choose from Gallery (Mock)',
                      style: AppTextStyles.bodyMedium(
                          color: AppColors.textPrimary)),
                  subtitle: Text('Select an image from local storage',
                      style: AppTextStyles.caption(
                          color: AppColors.textSecondary)),
                  onTap: () {
                    ref
                        .read(mechanicPersonalInfoProvider.notifier)
                        .updateProfileImage(AppImages.mechanic);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Mock photo selected from gallery!'),
                          duration: Duration(seconds: 1)),
                    );
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.error.withValues(alpha: 0.1),
                    child: const Icon(Icons.delete_outline,
                        color: AppColors.error),
                  ),
                  title: Text('Remove Photo',
                      style: AppTextStyles.bodyMedium(color: AppColors.error)),
                  onTap: () {
                    ref
                        .read(mechanicPersonalInfoProvider.notifier)
                        .updateProfileImage(null);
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
    final personalInfo = ref.watch(mechanicPersonalInfoProvider);
    final notifier = ref.read(mechanicPersonalInfoProvider.notifier);
    final updateState = ref.watch(mechanicProfileUpdateProvider);
    final isSubmitting = updateState.isLoading;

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
                    style: AppTextStyles.headingMedium(
                            color: AppColors.textPrimary)
                        .copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    "Let's get to know you better",
                    style:
                        AppTextStyles.bodySmall(color: AppColors.textSecondary)
                            .copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 4-Step Stepper Header (Step 1 active)
              const MechanicStepperHeader(currentStep: 1),

              const SizedBox(height: 14),

              // Photo Upload Circle with mock data & API integration readiness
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
                              color: const Color(0xFFEFF5FF),
                              border: Border.all(
                                  color: AppColors.primary, width: 2),
                            ),
                            child: personalInfo.profileImagePath != null
                                ? ClipOval(
                                    child: Image.asset(
                                      personalInfo.profileImagePath!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  )
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.camera_alt_outlined,
                                          color: AppColors.primary, size: 28),
                                      SizedBox(height: 4),
                                      Text(
                                        'Upload Photo',
                                        style: TextStyle(
                                            fontSize: 8.5,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600),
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
                                border:
                                    Border.all(color: Colors.white, width: 2),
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
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Upload a clear photo of yours',
                            style: AppTextStyles.bodySmall(
                                    color: AppColors.textSecondary)
                                .copyWith(
                              fontSize: 10,
                            ),
                          ),
                          const TextSpan(
                            text: ' *',
                            style:
                                TextStyle(color: AppColors.error, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Full Name Field
              _buildRequiredLabel('Full Name'),
              const SizedBox(height: 6),
              _buildTextField(
                  controller: _nameController,
                  hintText: 'Enter your Full Name'),

              const SizedBox(height: 14),

              // Contact Number Field
              _buildRequiredLabel('Contact Number'),
              const SizedBox(height: 6),
              _buildPhoneField(
                controller: _contactController,
                hintText: 'Enter your 10-digit contact number',
                onChanged: (val) {
                  if (_sameAsContact) {
                    setState(() {
                      _whatsappController.text = val;
                    });
                  }
                },
              ),

              const SizedBox(height: 14),

              // WhatsApp Number Field
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildRequiredLabel('WhatsApp Number'),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _sameAsContact = !_sameAsContact;
                        if (_sameAsContact) {
                          _whatsappController.text = _contactController.text;
                        }
                      });
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: Checkbox(
                            value: _sameAsContact,
                            activeColor: AppColors.primary,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            onChanged: (val) {
                              setState(() {
                                _sameAsContact = val ?? false;
                                if (_sameAsContact) {
                                  _whatsappController.text =
                                      _contactController.text;
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Same as Contact',
                          style: AppTextStyles.caption(
                                  color: AppColors.textSecondary)
                              .copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _buildPhoneField(
                controller: _whatsappController,
                hintText: 'Enter your 10-digit WhatsApp number',
                readOnly: _sameAsContact,
              ),

              const SizedBox(height: 14),

              // Email Address Field
              _buildRequiredLabel('Email Address'),
              const SizedBox(height: 6),
              _buildTextField(
                  controller: _emailController,
                  hintText: 'Enter your email Address',
                  keyboardType: TextInputType.emailAddress),

              const SizedBox(height: 14),

              // Gender Selection Pills
              _buildRequiredLabel('Gender'),
              const SizedBox(height: 6),
              Row(
                children: ['Male', 'Female', 'Prefer not to say'].map((g) {
                  final isSelected = personalInfo.gender == g;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3.0),
                      child: GestureDetector(
                        onTap: () => notifier.updateGender(g),
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEFF5FF)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.inputBorder,
                              width: isSelected ? 1.2 : 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            g,
                            style: AppTextStyles.bodySmall(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ).copyWith(
                              fontSize: 10.5,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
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
              Container(
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: TextField(
                  controller: _addressController,
                  maxLines: 3,
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(fontSize: 11.5),
                  decoration: InputDecoration(
                    hintText: 'Enter your address with pincode',
                    hintStyle:
                        AppTextStyles.inputHint(color: AppColors.textHint)
                            .copyWith(fontSize: 11),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),

              const SizedBox(height: 8),
              BusinessLocationMapCard(
                latitude: _latitude,
                longitude: _longitude,
                address: _addressController.text.isNotEmpty
                    ? _addressController.text
                    : null,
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
                      if (_addressController.text.trim().isEmpty &&
                          result.formattedAddress != null) {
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

              // Work Area Name Field
              _buildRequiredLabel('Work Area Name'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _workAreaController,
                hintText: 'e.g. Kakkanad, Kochi / Venjaramoodu, TVM',
              ),

              const SizedBox(height: 14),

              // Aadhar Number / Driving License No
              _buildRequiredLabel('Aadhar Number/ Driving License No'),
              const SizedBox(height: 6),
              _buildTextField(
                  controller: _idNumberController,
                  hintText: 'Enter any of your ID Number'),

              const SizedBox(height: 14),

              // Language Section with checkboxes
              LanguageSelectorWidget(
                languages: personalInfo.languages,
                onAddLanguage: (lang) => notifier.addLanguage(lang),
                onRemoveLanguage: (lang) => notifier.removeLanguage(lang),
                label: 'Language',
                isRequired: true,
              ),

              const SizedBox(height: 14),

              // Do you own a Vehicle
              _buildRequiredLabel('Do you own a Vehicle'),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => notifier.updateOwnsVehicle(true),
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: personalInfo.ownsVehicle
                              ? const Color(0xFFEFF5FF)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: personalInfo.ownsVehicle
                                ? AppColors.primary
                                : AppColors.inputBorder,
                            width: personalInfo.ownsVehicle ? 1.2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Yes',
                          style: AppTextStyles.bodySmall(
                            color: personalInfo.ownsVehicle
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ).copyWith(
                            fontSize: 11,
                            fontWeight: personalInfo.ownsVehicle
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => notifier.updateOwnsVehicle(false),
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: !personalInfo.ownsVehicle
                              ? const Color(0xFFEFF5FF)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: !personalInfo.ownsVehicle
                                ? AppColors.primary
                                : AppColors.inputBorder,
                            width: !personalInfo.ownsVehicle ? 1.2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'No',
                          style: AppTextStyles.bodySmall(
                            color: !personalInfo.ownsVehicle
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ).copyWith(
                            fontSize: 11,
                            fontWeight: !personalInfo.ownsVehicle
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // About Me
              _buildRequiredLabel('About Me'),
              const SizedBox(height: 6),
              Container(
                height: 85,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _aboutController,
                        maxLines: 3,
                        maxLength: 150,
                        onChanged: (val) => setState(() {}),
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(fontSize: 11),
                        decoration: InputDecoration(
                          hintText: 'Tell customers a little about yourself.',
                          hintStyle:
                              AppTextStyles.inputHint(color: AppColors.textHint)
                                  .copyWith(fontSize: 10.5),
                          border: InputBorder.none,
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    Text(
                      '${_aboutController.text.length}/150',
                      style: AppTextStyles.bodySmall(color: AppColors.textHint)
                          .copyWith(fontSize: 9.5),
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
                          border:
                              Border.all(color: AppColors.primary, width: 1.2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'BACK',
                          style: AppTextStyles.headingSmall(
                                  color: AppColors.primary)
                              .copyWith(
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
            style:
                AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const TextSpan(
            text: ' *',
            style: TextStyle(
                color: AppColors.error,
                fontSize: 12,
                fontWeight: FontWeight.bold),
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
          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
              .copyWith(fontSize: 11.5),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
                .copyWith(fontSize: 11),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField({
    required TextEditingController controller,
    required String hintText,
    ValueChanged<String>? onChanged,
    bool readOnly = false,
  }) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: readOnly ? const Color(0xFFF6F8FA) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: Row(
              children: [
                Text(
                  '+91',
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down,
                    size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
          const VerticalDivider(width: 1, color: AppColors.inputBorder),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              keyboardType: TextInputType.phone,
              onChanged: onChanged,
              style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                  .copyWith(fontSize: 11.5),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
                    .copyWith(fontSize: 11),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
