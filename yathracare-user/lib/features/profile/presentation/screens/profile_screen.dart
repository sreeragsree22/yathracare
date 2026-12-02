import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/providers/theme_provider.dart';
import 'package:yathra_care/core/widgets/crop_image_dialog.dart';
import 'package:yathra_care/core/widgets/vehicle_image_widget.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';
import 'package:yathra_care/features/dashboard/presentation/screens/vehicle_documents_screen.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/vehicles/providers/user_vehicles_providers.dart';
import 'package:yathra_care/features/auth/presentation/screens/login_screen.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';
import 'package:yathra_care/features/profile/data/models/notification_preferences_model.dart';
import 'package:yathra_care/features/profile/data/models/service_history_summary_model.dart';
import 'package:yathra_care/features/profile/data/models/support_info_model.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // If profile is already cached in memory, refresh silently in the background
      // so the screen renders instantly without a blank loading state.
      final hasProfile = ref.read(userProfileStateNotifierProvider).hasValue;
      ref.read(userProfileStateNotifierProvider.notifier).loadProfile(silent: hasProfile);
      ref.read(addressesProvider.notifier).loadAddresses();
      ref.read(userVehiclesProvider.notifier).loadVehicles();
      final hasContacts = ref.read(emergencyContactsProvider).hasValue;
      ref.read(emergencyContactsProvider.notifier).loadContacts(silent: hasContacts);
      ref.read(notificationPreferencesProvider.notifier).loadPreferences();
      _checkAndPromptProfileCompletion();
    });
  }

  Future<void> _checkAndPromptProfileCompletion() async {
    final dismissed = await AuthSession.instance.isProfilePromptDismissed();
    if (dismissed || !mounted) return;

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final user = ref.read(userProfileProvider);
    final personalInfo = ref.read(personalInfoProvider);
    final email = personalInfo['email']?.trim().isNotEmpty == true
        ? personalInfo['email']!
        : user.email.trim();
    final dob = personalInfo['dob']?.trim().isNotEmpty == true
        ? personalInfo['dob']!
        : user.dob.trim();
    final gender = personalInfo['gender']?.trim().isNotEmpty == true
        ? personalInfo['gender']!
        : user.gender.trim();

    final isIncomplete = email.isEmpty || dob.isEmpty || gender.isEmpty;
    if (isIncomplete && mounted) {
      _showProfileCompletionDialog();
    }
  }

  void _showProfileCompletionDialog() {
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        backgroundColor: cs.surface,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person_outline_rounded, color: cs.primary, size: 24.0),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                'Complete Your Profile',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Fill in your personal details (Email, Date of Birth, and Gender) so service centers can assist you faster and provide accurate roadside support.',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.4,
            color: cs.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              AuthSession.instance.setProfilePromptDismissed(true);
              ref.read(profilePromptDismissedProvider.notifier).state = true;
              Navigator.pop(ctx);
            },
            child: Text(
              'Maybe Later',
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              AuthSession.instance.setProfilePromptDismissed(true);
              ref.read(profilePromptDismissedProvider.notifier).state = true;
              Navigator.pop(ctx);
              _showEditProfileSheet(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
            ),
            child: const Text('Fill Details', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // 1. Pick & Crop Profile Avatar Image (Camera / Gallery option)
  Future<void> _pickProfileAvatar(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(source: source);
      if (picked == null) return;
      final file = File(picked.path);
      if (!mounted) return;
      final cropped = await CropImageDialog.show(context, file);
      if (cropped != null) {
        ref.read(profileAvatarFileProvider.notifier).state = cropped;
        try {
          await ref.read(userProfileStateNotifierProvider.notifier).updateProfile(
            avatar: cropped,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile picture updated successfully!')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to save profile picture to server: $e')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick/crop image: $e')),
        );
      }
    }
  }

  void _showProfileAvatarOptions() {
    final currentFile = ref.read(profileAvatarFileProvider);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Take Photo (Camera)'),
              onTap: () {
                Navigator.pop(ctx);
                _pickProfileAvatar(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickProfileAvatar(ImageSource.gallery);
              },
            ),
            if (currentFile != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                title: const Text('Remove Profile Picture', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(profileAvatarFileProvider.notifier).state = null;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile picture removed.')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // 2. Document Upload & Preview Handler
  // 3. Edit Personal Information Sheet (Empty fields prior as requested)
  void _showEditProfileSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final info = ref.read(personalInfoProvider);
    final user = ref.read(userProfileProvider);
    final nameCtrl = TextEditingController(text: info['fullName']?.isNotEmpty == true ? info['fullName']! : user.fullName);
    final emailCtrl = TextEditingController(text: info['email']?.isNotEmpty == true ? info['email']! : user.email);
    final dobCtrl = TextEditingController(text: info['dob']?.isNotEmpty == true ? info['dob']! : user.dob);
    final genderCtrl = TextEditingController(text: info['gender']?.isNotEmpty == true ? info['gender']! : user.gender);
    final phoneCtrl = TextEditingController(text: info['phone']?.isNotEmpty == true ? info['phone']! : user.phone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 20.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Personal Information',
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'Update your personal information details below.',
                  style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter full name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'Enter email address',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: dobCtrl,
                  readOnly: true,
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(now.year - 20, now.month, now.day),
                      firstDate: DateTime(1940),
                      lastDate: now,
                    );
                    if (picked != null) {
                      const months = [
                        'January', 'February', 'March', 'April', 'May', 'June',
                        'July', 'August', 'September', 'October', 'November', 'December'
                      ];
                      dobCtrl.text = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    hintText: 'e.g. 11 July 2001',
                    suffixIcon: Icon(Icons.calendar_month_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: genderCtrl,
                  readOnly: true,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
                      ),
                      builder: (ctx) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('Male'),
                              leading: const Icon(Icons.male_rounded),
                              onTap: () {
                                genderCtrl.text = 'Male';
                                Navigator.pop(ctx);
                              },
                            ),
                            ListTile(
                              title: const Text('Female'),
                              leading: const Icon(Icons.female_rounded),
                              onTap: () {
                                genderCtrl.text = 'Female';
                                Navigator.pop(ctx);
                              },
                            ),
                            ListTile(
                              title: const Text('Other'),
                              leading: const Icon(Icons.person_outline_rounded),
                              onTap: () {
                                genderCtrl.text = 'Other';
                                Navigator.pop(ctx);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    hintText: 'Select Gender',
                    suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: phoneCtrl,
                  readOnly: true,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (Read-only)',
                    hintText: '+91 0000000000',
                    border: OutlineInputBorder(),
                    helperText: 'Mobile number is verified and cannot be changed.',
                  ),
                ),
                const SizedBox(height: 20.0),
                SizedBox(
                  width: double.infinity,
                  height: 48.0,
                  child: ElevatedButton(
                    onPressed: () async {
                      final nameVal = nameCtrl.text.trim();
                      final emailVal = emailCtrl.text.trim();
                      final dobVal = dobCtrl.text.trim();
                      final genderVal = genderCtrl.text.trim();

                      try {
                        await ref.read(userProfileStateNotifierProvider.notifier).updateProfile(
                          name: nameVal.isNotEmpty ? nameVal : null,
                          email: emailVal.isNotEmpty ? emailVal : null,
                          dob: dobVal.isNotEmpty ? dobVal : null,
                          gender: genderVal.isNotEmpty ? genderVal : null,
                        );

                        final current = Map<String, String>.from(ref.read(personalInfoProvider));
                        if (nameVal.isNotEmpty) current['fullName'] = nameVal;
                        if (emailVal.isNotEmpty) current['email'] = emailVal;
                        if (dobVal.isNotEmpty) {
                          current['dob'] = dobVal;
                          await AuthSession.instance.saveDob(dobVal);
                        }
                        if (genderVal.isNotEmpty) {
                          current['gender'] = genderVal;
                          await AuthSession.instance.saveGender(genderVal);
                        }

                        ref.read(personalInfoProvider.notifier).state = current;

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Personal Information updated successfully!')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to update profile: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditPersonalAddressSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final addresses = ref.read(addressesProvider);
    final defaultAddr = addresses.isNotEmpty
        ? addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first)
        : null;
    final currentAddress = ref.read(personalAddressProvider);
    final houseCtrl = TextEditingController(text: defaultAddr != null && defaultAddr.addressLine1.isNotEmpty ? defaultAddr.addressLine1 : currentAddress.houseName);
    final streetCtrl = TextEditingController(text: defaultAddr != null && (defaultAddr.addressLine2?.isNotEmpty ?? false) ? defaultAddr.addressLine2! : currentAddress.street);
    final cityCtrl = TextEditingController(text: defaultAddr != null && defaultAddr.city.isNotEmpty ? defaultAddr.city : currentAddress.city);
    final stateCtrl = TextEditingController(text: defaultAddr != null && defaultAddr.state.isNotEmpty ? defaultAddr.state : currentAddress.state);
    final pincodeCtrl = TextEditingController(text: defaultAddr != null && defaultAddr.pincode.isNotEmpty ? defaultAddr.pincode : currentAddress.pincode);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 20.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Personal Address',
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'Update your personal home address details.',
                  style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: houseCtrl,
                  decoration: const InputDecoration(
                    labelText: 'House / Building Name *',
                    hintText: 'e.g. Nellikal House',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: streetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Street / Area *',
                    hintText: 'e.g. Vengode Road, Kazhakootam',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'City *',
                    hintText: 'e.g. Trivandrum',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: stateCtrl,
                  decoration: const InputDecoration(
                    labelText: 'State *',
                    hintText: 'e.g. Kerala',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: pincodeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Pincode *',
                    hintText: 'e.g. 695026',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20.0),
                SizedBox(
                  width: double.infinity,
                  height: 48.0,
                  child: ElevatedButton(
                    onPressed: () async {
                      final houseVal = houseCtrl.text.trim();
                      final streetVal = streetCtrl.text.trim();
                      final cityVal = cityCtrl.text.trim();
                      final stateVal = stateCtrl.text.trim();
                      final pincodeVal = pincodeCtrl.text.trim();

                      if (houseVal.isEmpty ||
                          streetVal.isEmpty ||
                          cityVal.isEmpty ||
                          stateVal.isEmpty ||
                          pincodeVal.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill in all address fields.')),
                        );
                        return;
                      }

                      try {
                        if (defaultAddr != null && defaultAddr.id.isNotEmpty && !defaultAddr.id.startsWith('mock_')) {
                          final updated = defaultAddr.copyWith(
                            addressLine1: houseVal,
                            addressLine2: streetVal,
                            city: cityVal,
                            state: stateVal,
                            pincode: pincodeVal,
                            isDefault: true,
                          );
                          await ref.read(addressesProvider.notifier).updateAddress(updated);
                        } else {
                          final newAddr = AddressModel(
                            id: '',
                            label: 'Home',
                            addressLine1: houseVal,
                            addressLine2: streetVal,
                            city: cityVal,
                            state: stateVal,
                            pincode: pincodeVal,
                            isDefault: true,
                          );
                          await ref.read(addressesProvider.notifier).addAddress(newAddr);
                        }

                        final updated = UserPersonalAddressState(
                          houseName: houseVal,
                          street: streetVal,
                          city: cityVal,
                          state: stateVal,
                          pincode: pincodeVal,
                        );

                        ref.read(personalAddressProvider.notifier).state = updated;

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Profile Address updated successfully!')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to save address: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Save Address'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 4. Edit Emergency Contact Sheet (User can edit/add Emergency Contact)
  void _showEditEmergencyContactSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final primaryContact = ref.read(primaryEmergencyContactProvider);
    final isEditing = primaryContact != null;
    final nameCtrl = TextEditingController(text: primaryContact?.name ?? '');
    final relCtrl = TextEditingController(text: primaryContact?.relation ?? '');
    final initialPhone = primaryContact?.phone ?? '';
    final cleanInitialPhone = initialPhone.replaceAll(RegExp(r'\D'), '');
    final formattedInitial = (cleanInitialPhone.startsWith('91') && cleanInitialPhone.length == 12)
        ? cleanInitialPhone.substring(2)
        : cleanInitialPhone;
    final phoneCtrl = TextEditingController(text: formattedInitial);
    String? phoneError;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 20.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Edit Emergency Contact' : 'Add Emergency Contact',
                          style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                        ),
                        if (isEditing)
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                            tooltip: 'Delete Contact',
                            onPressed: isSaving
                                ? null
                                : () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Delete Emergency Contact'),
                                        content: const Text('Are you sure you want to remove this emergency contact?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx, false),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () => Navigator.pop(ctx, true),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      setModalState(() => isSaving = true);
                                      try {
                                        await ref.read(emergencyContactsProvider.notifier).deleteContact(primaryContact.id);
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Emergency contact deleted successfully.')),
                                          );
                                        }
                                      } catch (e) {
                                        setModalState(() => isSaving = false);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Failed to delete contact: $e')),
                                          );
                                        }
                                      }
                                    }
                                  },
                          ),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    Text(
                      'Update your primary emergency contact info.',
                      style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16.0),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: relCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Relationship',
                        hintText: 'e.g. Brother, Sister, Parent',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Alternate Phone Number',
                        hintText: '10-digit mobile number',
                        prefixText: '+91 ',
                        errorText: phoneError,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (val) {
                        if (phoneError != null) {
                          setModalState(() => phoneError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 20.0),
                    SizedBox(
                      width: double.infinity,
                      height: 48.0,
                      child: ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final name = nameCtrl.text.trim();
                                final rel = relCtrl.text.trim();
                                final phone = phoneCtrl.text.trim();
                                if (name.isEmpty || rel.isEmpty || phone.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please fill all fields.')),
                                  );
                                  return;
                                }

                                final cleanDigits = phone.replaceAll(RegExp(r'\D'), '');
                                final final10 = (cleanDigits.startsWith('91') && cleanDigits.length == 12)
                                    ? cleanDigits.substring(2)
                                    : cleanDigits;

                                if (final10.length != 10) {
                                  setModalState(() => phoneError = 'Phone number must be exactly 10 digits');
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please enter a valid 10-digit phone number.')),
                                  );
                                  return;
                                }

                                final formattedPhone = '+91 $final10';
                                setModalState(() => isSaving = true);
                                try {
                                  if (isEditing) {
                                    await ref.read(emergencyContactsProvider.notifier).updateContact(
                                      id: primaryContact.id,
                                      name: name,
                                      phone: formattedPhone,
                                      relation: rel,
                                      isPrimary: true,
                                    );
                                  } else {
                                    await ref.read(emergencyContactsProvider.notifier).addContact(
                                      name: name,
                                      phone: formattedPhone,
                                      relation: rel,
                                      isPrimary: true,
                                    );
                                  }
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(isEditing
                                            ? 'Emergency Contact updated!'
                                            : 'Emergency Contact added!'),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setModalState(() => isSaving = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Failed to save contact: $e')),
                                    );
                                  }
                                }
                              },
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Save Contact'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 5. Add / Edit Vehicle Sheet (With image cropper support & camera/gallery selection)
  void _showAddEditVehicleSheet({ProfileVehicleState? initialVehicle}) {
    final cs = Theme.of(context).colorScheme;
    final isEdit = initialVehicle != null;
    final nameCtrl = TextEditingController(text: initialVehicle?.name ?? '');
    final regCtrl = TextEditingController(text: initialVehicle?.regNumber ?? '');
    final specsCtrl = TextEditingController(text: initialVehicle?.specs ?? '');
    File? selectedImageFile = initialVehicle?.customImageFile;
    String? assetImagePath = initialVehicle?.assetImagePath;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> pickAndCropImage(ImageSource source) async {
              try {
                final picked = await _imagePicker.pickImage(source: source);
                if (picked == null) return;
                final file = File(picked.path);
                if (!context.mounted) return;
                final cropped = await CropImageDialog.show(context, file);
                if (cropped != null) {
                  setModalState(() {
                    selectedImageFile = cropped;
                  });
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to pick/crop image: $e')),
                  );
                }
              }
            }

            void showImageSourcePicker() {
              showModalBottomSheet(
                context: context,
                builder: (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.camera_alt_rounded),
                        title: const Text('Take Photo (Camera)'),
                        onTap: () {
                          Navigator.pop(ctx);
                          pickAndCropImage(ImageSource.camera);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo_library_rounded),
                        title: const Text('Choose from Gallery'),
                        onTap: () {
                          Navigator.pop(ctx);
                          pickAndCropImage(ImageSource.gallery);
                        },
                      ),
                      if (selectedImageFile != null || (assetImagePath != null && assetImagePath!.isNotEmpty))
                        ListTile(
                          leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                          title: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                          onTap: () {
                            Navigator.pop(ctx);
                            setModalState(() {
                              selectedImageFile = null;
                              assetImagePath = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              );
            }

            final bool hasImage = selectedImageFile != null || (assetImagePath != null && assetImagePath!.isNotEmpty);

            return Padding(
              padding: EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 20.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? 'Edit Vehicle' : 'Add New Vehicle',
                          style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: cs.onSurface),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // Image Picker / Preview Container
                    InkWell(
                      onTap: showImageSourcePicker,
                      borderRadius: BorderRadius.circular(12.0),
                      child: Container(
                        width: double.infinity,
                        height: 110.0,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: cs.outline, width: 0.8),
                        ),
                        child: hasImage
                            ? Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12.0),
                                      child: selectedImageFile != null
                                          ? Image.file(selectedImageFile!, fit: BoxFit.cover)
                                          : (initialVehicle?.networkImageUrl != null && initialVehicle!.networkImageUrl!.isNotEmpty
                                              ? Image.network(
                                                  initialVehicle!.networkImageUrl!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => Container(
                                                    color: cs.surfaceContainerHighest,
                                                    alignment: Alignment.center,
                                                    child: Icon(Icons.directions_car_outlined, size: 36.0, color: cs.onSurfaceVariant),
                                                  ),
                                                )
                                              : Container(
                                                  color: cs.surfaceContainerHighest,
                                                  alignment: Alignment.center,
                                                  child: Icon(Icons.directions_car_outlined, size: 36.0, color: cs.onSurfaceVariant),
                                                )),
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
                                          Text('Change Image', style: TextStyle(fontSize: 11.0, color: Colors.white, fontWeight: FontWeight.w600)),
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
                                    'Upload / Crop Vehicle Image (Optional)',
                                    style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.primary),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 14.0),

                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Vehicle Name / Model *',
                        hintText: 'e.g. Swift or Creta',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: regCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Registration Number *',
                        hintText: 'e.g. KL 01 CB 4521',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: specsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Specs / Fuel Type *',
                        hintText: 'e.g. Petrol • Manual • 2022',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    SizedBox(
                      width: double.infinity,
                      height: 48.0,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25.0)),
                        ),
                        onPressed: isSaving
                            ? null
                            : () async {
                                final nameVal = nameCtrl.text.trim();
                                final regVal = regCtrl.text.trim();
                                final specsVal = specsCtrl.text.trim();

                                if (nameVal.isEmpty || regVal.isEmpty || specsVal.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please fill in all required fields (Vehicle Name, Registration Number, Specs/Fuel Type).'),
                                    ),
                                  );
                                  return;
                                }

                                setModalState(() => isSaving = true);

                                // Model and brand match the user-entered text (no automatic brand prepending)
                                final model = nameVal;
                                final brand = nameVal;

                                // Parse specs
                                String fuelType = 'Petrol';
                                int? year = 2024;
                                String? variant;
                                final specParts = specsVal.split('•').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                                for (final p in specParts) {
                                  final lp = p.toLowerCase();
                                  if (['petrol', 'diesel', 'electric', 'cng', 'hybrid'].contains(lp)) {
                                    fuelType = p;
                                  } else if (int.tryParse(p) != null) {
                                    year = int.tryParse(p);
                                  } else {
                                    variant = p;
                                  }
                                }

                                try {
                                  if (isEdit && initialVehicle != null && initialVehicle.id.isNotEmpty && !initialVehicle.id.startsWith('v1')) {
                                    final updatedModel = UserVehicleModel(
                                      id: initialVehicle.id,
                                      vehicleType: 'car',
                                      brand: brand,
                                      model: model,
                                      variant: variant,
                                      fuelType: fuelType,
                                      registrationNumber: regVal,
                                      year: year,
                                      imageUrl: initialVehicle.networkImageUrl,
                                      isActive: true,
                                    );
                                    await ref.read(userVehiclesProvider.notifier).updateVehicle(
                                      updatedModel,
                                      imageFile: selectedImageFile,
                                    );
                                  } else {
                                    final newModel = UserVehicleModel(
                                      id: '',
                                      vehicleType: 'car',
                                      brand: brand,
                                      model: model,
                                      variant: variant,
                                      fuelType: fuelType,
                                      registrationNumber: regVal,
                                      year: year,
                                      isActive: true,
                                    );
                                    await ref.read(userVehiclesProvider.notifier).addVehicle(
                                      newModel,
                                      imageFile: selectedImageFile,
                                    );
                                  }
                                } catch (e) {
                                  debugPrint('ℹ️ [UserVehicles save API error]: $e');
                                }

                                final vehicleId = initialVehicle?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

                                final updatedVehicle = ProfileVehicleState(
                                  id: vehicleId,
                                  name: nameVal,
                                  regNumber: regVal,
                                  specs: specsVal,
                                  assetImagePath: selectedImageFile == null ? assetImagePath : null,
                                  customImageFile: selectedImageFile,
                                );

                                final currentList = List<ProfileVehicleState>.from(ref.read(userVehiclesListProvider));
                                if (isEdit) {
                                  final idx = currentList.indexWhere((v) => v.id == vehicleId);
                                  if (idx != -1) {
                                    currentList[idx] = updatedVehicle;
                                  } else {
                                    currentList.insert(0, updatedVehicle);
                                  }
                                } else {
                                  currentList.insert(0, updatedVehicle);
                                }

                                ref.read(userVehiclesListProvider.notifier).state = currentList;

                                final currentSelected = ref.read(profileVehicleProvider);
                                if (!isEdit || currentSelected.id == vehicleId) {
                                  ref.read(profileVehicleProvider.notifier).state = updatedVehicle;
                                }

                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isEdit ? 'Vehicle updated successfully!' : 'Vehicle added successfully!'),
                                  ),
                                );
                              },
                        child: isSaving
                            ? const SizedBox(
                                width: 20.0,
                                height: 20.0,
                                child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
                              )
                            : Text(isEdit ? 'Update Vehicle' : 'Save Vehicle'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 6. View All Vehicles Modal Sheet (Shows vehicles list with Edit & Delete actions)
  void _showUserVehiclesListModalSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final vehiclesList = ref.watch(userVehiclesListProvider);
            final activeVehicle = ref.watch(profileVehicleProvider);

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Vehicles List',
                        style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showAddEditVehicleSheet();
                        },
                        icon: const Icon(Icons.add, size: 18.0),
                        label: const Text('Add Vehicle'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),
                  if (vehiclesList.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          'No vehicles added yet.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: vehiclesList.length,
                        separatorBuilder: (_, __) => Divider(height: 20.0, color: cs.outline),
                        itemBuilder: (context, index) {
                          final item = vehiclesList[index];
                          final isSelected = item.id == activeVehicle.id;

                          return InkWell(
                            onTap: () {
                              ref.read(profileVehicleProvider.notifier).state = item;
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VehicleDocumentsScreen(vehicleId: item.id),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                VehicleImageWidget(
                                  customImageFile: item.customImageFile,
                                  networkImageUrl: item.networkImageUrl,
                                  width: 70.0,
                                  height: 50.0,
                                  iconSize: 26.0,
                                ),
                                const SizedBox(width: 12.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                                      ),
                                      if (item.regNumber.isNotEmpty)
                                        Text(
                                          item.regNumber,
                                          style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
                                        ),
                                      if (item.specs.isNotEmpty)
                                        Text(
                                          item.specs,
                                          style: TextStyle(fontSize: 11.0, color: cs.onSurfaceVariant),
                                        ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4.0),
                                    child: Icon(Icons.check_circle, color: cs.primary, size: 20.0),
                                  ),

                                PopupMenuButton<String>(
                                  icon: Icon(Icons.more_vert_rounded, color: cs.onSurfaceVariant),
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      Navigator.pop(context);
                                      _showAddEditVehicleSheet(initialVehicle: item);
                                    } else if (action == 'delete') {
                                      _confirmDeleteVehicle(context, ref, item);
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_outlined, size: 18.0),
                                          SizedBox(width: 8.0),
                                          Text('Edit Vehicle'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline_rounded, size: 18.0, color: Colors.red),
                                          SizedBox(width: 8.0),
                                          Text('Delete Vehicle', style: TextStyle(color: Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteVehicle(BuildContext context, WidgetRef ref, ProfileVehicleState vehicle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: Text('Are you sure you want to delete "${vehicle.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                if (vehicle.id.isNotEmpty && !vehicle.id.startsWith('v1')) {
                  await ref.read(userVehiclesProvider.notifier).deleteVehicle(vehicle.id);
                }
              } catch (e) {
                debugPrint('ℹ️ [Delete vehicle API error]: $e');
              }

              final currentList = List<ProfileVehicleState>.from(ref.read(userVehiclesListProvider));
              currentList.removeWhere((v) => v.id == vehicle.id);
              ref.read(userVehiclesListProvider.notifier).state = currentList;

              final active = ref.read(profileVehicleProvider);
              if (currentList.isEmpty) {
                // No vehicles left — reset selected vehicle to a blank placeholder
                ref.read(profileVehicleProvider.notifier).state = const ProfileVehicleState(
                  id: '',
                  name: '',
                  regNumber: '',
                  specs: '',
                );
              } else if (active.id == vehicle.id) {
                // The displayed vehicle was deleted — show the first remaining one
                ref.read(profileVehicleProvider.notifier).state = currentList.first;
              }

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vehicle deleted successfully!')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // 7. Interactive Theme Selection Dialog (Light / Dark Mode Selection)
  void _showThemeSelectionDialog(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) {
        final currentTheme = ref.watch(themeModeProvider);

        return AlertDialog(
          title: Text('Select App Theme', style: TextStyle(color: cs.onSurface)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.light_mode_rounded, color: Colors.orange),
                title: Text('Light Mode', style: TextStyle(color: cs.onSurface)),
                trailing: currentTheme == ThemeMode.light
                    ? Icon(Icons.check_circle_rounded, color: cs.primary)
                    : null,
                onTap: () {
                  ref.read(themeModeProvider.notifier).state = ThemeMode.light;
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_rounded, color: Colors.indigo),
                title: Text('Dark Mode', style: TextStyle(color: cs.onSurface)),
                trailing: currentTheme == ThemeMode.dark
                    ? Icon(Icons.check_circle_rounded, color: cs.primary)
                    : null,
                onTap: () {
                  ref.read(themeModeProvider.notifier).state = ThemeMode.dark;
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final user = ref.watch(userProfileProvider);
    final personalInfo = ref.watch(personalInfoProvider);
    final personalAddress = ref.watch(personalAddressProvider);
    final profileAvatarFile = ref.watch(profileAvatarFileProvider);
    final primaryContact = ref.watch(primaryEmergencyContactProvider);
    final notifPrefsAsync = ref.watch(notificationPreferencesProvider);
    final notifPrefs = notifPrefsAsync.value ?? const NotificationPreferencesModel();
    final serviceHistoryAsync = ref.watch(serviceHistorySummaryProvider);
    final serviceSummary = serviceHistoryAsync.value ?? const ServiceHistorySummary();
    final userVehiclesList = ref.watch(userVehiclesListProvider);
    final vehicleState = ref.watch(profileVehicleProvider);
    final hasVehicles = userVehiclesList.isNotEmpty;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12.0),
            PageHeaderWithSubtitle(
              title: 'User Profile',
              centerTitle: true,
              onBackPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  ref.read(currentTabProvider.notifier).state = 0;
                }
              },
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

              // 1. Profile Header Card
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A2540),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 36.0,
                          backgroundImage: profileAvatarFile != null
                              ? FileImage(profileAvatarFile) as ImageProvider
                              : (user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                                  ? NetworkImage(user.avatarUrl!) as ImageProvider
                                  : const AssetImage(AppImages.mechanicAvatar)),
                          onBackgroundImageError: (_, __) {},
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: InkWell(
                            onTap: _showProfileAvatarOptions,
                            child: Container(
                              width: 28.0,
                              height: 28.0,
                              decoration: BoxDecoration(
                                color: cs.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14.0,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                personalInfo['fullName']?.trim().isNotEmpty == true
                                    ? personalInfo['fullName']!
                                    : (user.fullName.trim().isNotEmpty ? user.fullName : 'User'),
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              if (user.isPhoneVerified) ...[
                                const SizedBox(width: 6.0),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF00A82D),
                                  size: 16.0,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            personalInfo['phone']?.trim().isNotEmpty == true
                                ? personalInfo['phone']!
                                : (user.phone.trim().isNotEmpty ? user.phone : 'Not Available'),
                            style: const TextStyle(
                              fontSize: 12.0,
                              color: Color(0xFFC0D5FF),
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            personalInfo['email']?.trim().isNotEmpty == true
                                ? personalInfo['email']!
                                : (user.email.trim().isNotEmpty ? user.email : 'Not Available'),
                            style: const TextStyle(
                              fontSize: 12.0,
                              color: Color(0xFFC0D5FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // Profile Incomplete Banner Card
              if (!ref.watch(profilePromptDismissedProvider)) ...[
                Builder(
                  builder: (context) {
                    final email = personalInfo['email']?.trim().isNotEmpty == true
                        ? personalInfo['email']!
                        : user.email.trim();
                    final dob = personalInfo['dob']?.trim().isNotEmpty == true
                        ? personalInfo['dob']!
                        : user.dob.trim();
                    final gender = personalInfo['gender']?.trim().isNotEmpty == true
                        ? personalInfo['gender']!
                        : user.gender.trim();
                    final isIncomplete = email.isEmpty || dob.isEmpty || gender.isEmpty;
                    if (!isIncomplete) return const SizedBox.shrink();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16.0),
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withAlpha(80),
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: cs.primary.withAlpha(80), width: 1.0),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded, color: cs.primary, size: 22.0),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Complete your profile',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2.0),
                                Text(
                                  'Add your email, DOB and gender for seamless booking and personalized support.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8.0),
                                InkWell(
                                  onTap: () => _showEditProfileSheet(context),
                                  child: Text(
                                    'Fill Details Now →',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, size: 16.0, color: cs.onSurfaceVariant),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              ref.read(profilePromptDismissedProvider.notifier).state = true;
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],

              // 2. Personal Information Section
              _buildSectionContainer(
                context,
                icon: Icons.person_rounded,
                title: 'Personal Information',
                onEdit: () => _showEditProfileSheet(context),
                child: Column(
                  children: [
                    _ProfileInfoRow(
                      label: 'Full Name',
                      value: personalInfo['fullName']?.trim().isNotEmpty == true
                          ? personalInfo['fullName']!
                          : (user.fullName.trim().isNotEmpty ? user.fullName : 'Not Available'),
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Email Address',
                      value: personalInfo['email']?.trim().isNotEmpty == true
                          ? personalInfo['email']!
                          : (user.email.trim().isNotEmpty ? user.email : 'Not Available'),
                      trailing: (personalInfo['email']?.trim().isNotEmpty == true || user.email.trim().isNotEmpty)
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                              decoration: BoxDecoration(
                                color: user.isEmailVerified ? Colors.green.withAlpha(25) : Colors.amber.withAlpha(25),
                                borderRadius: BorderRadius.circular(4.0),
                                border: Border.all(color: user.isEmailVerified ? Colors.green : Colors.amber.shade700, width: 0.6),
                              ),
                              child: Text(
                                user.isEmailVerified ? 'Verified' : 'Unverified',
                                style: TextStyle(
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.bold,
                                  color: user.isEmailVerified ? Colors.green.shade800 : Colors.amber.shade900,
                                ),
                              ),
                            )
                          : null,
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Date of Birth',
                      value: personalInfo['dob']?.trim().isNotEmpty == true
                          ? personalInfo['dob']!
                          : (user.dob.trim().isNotEmpty ? user.dob : 'Not Available'),
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Gender',
                      value: personalInfo['gender']?.trim().isNotEmpty == true
                          ? personalInfo['gender']!
                          : (user.gender.trim().isNotEmpty ? user.gender : 'Not Available'),
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Phone Number',
                      value: personalInfo['phone']?.trim().isNotEmpty == true
                          ? personalInfo['phone']!
                          : (user.phone.trim().isNotEmpty ? user.phone : 'Not Available'),
                    ),
                    if (user.createdAt != null && user.createdAt!.trim().isNotEmpty) ...[
                      Divider(height: 20.0, color: cs.outline),
                      _ProfileInfoRow(
                        label: 'Member Since',
                        value: () {
                          try {
                            final dt = DateTime.parse(user.createdAt!);
                            final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                            return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
                          } catch (_) {
                            return user.createdAt!;
                          }
                        }(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // 3. Address Section (Personal User Address - Independent of top bar location)
              _buildSectionContainer(
                context,
                icon: Icons.location_on_rounded,
                title: 'Address',
                onEdit: () => _showEditPersonalAddressSheet(context),
                child: Column(
                  children: [
                    _ProfileInfoRow(
                      label: 'Home Address',
                      value: personalAddress.isEmpty ? 'Not Available' : personalAddress.homeAddressString,
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'City',
                      value: personalAddress.isEmpty ? 'Not Available' : personalAddress.city,
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'State',
                      value: personalAddress.isEmpty ? 'Not Available' : personalAddress.state,
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Pincode',
                      value: personalAddress.isEmpty ? 'Not Available' : personalAddress.pincode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // 4. My Vehicle Section
              _buildSectionContainer(
                context,
                icon: Icons.directions_car_rounded,
                title: 'My Vehicle',
                actionWidget: InkWell(
                  onTap: () => _showAddEditVehicleSheet(),
                  child: Text(
                    '+ Add New',
                    style: TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
                child: !hasVehicles
                    // ── Empty state: no vehicles ──
                    ? InkWell(
                        onTap: () => _showAddEditVehicleSheet(),
                        borderRadius: BorderRadius.circular(12.0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: cs.primary.withValues(alpha: 0.3),
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.directions_car_outlined,
                                size: 36.0,
                                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                              ),
                              const SizedBox(height: 10.0),
                              Text(
                                'No vehicles added yet',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                'Tap here or "+ Add New" to add your vehicle',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12.0),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  borderRadius: BorderRadius.circular(20.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.add_rounded, size: 16.0, color: cs.onPrimary),
                                    const SizedBox(width: 6.0),
                                    Text(
                                      'Add Vehicle',
                                      style: TextStyle(
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    // ── Vehicle card: at least one vehicle exists ──
                    : Column(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VehicleDocumentsScreen(vehicleId: vehicleState.id),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(10.0),
                            child: Row(
                              children: [
                                VehicleImageWidget(
                                  customImageFile: vehicleState.customImageFile,
                                  networkImageUrl: vehicleState.networkImageUrl,
                                  width: 80.0,
                                  height: 55.0,
                                  iconSize: 28.0,
                                ),
                                const SizedBox(width: 12.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vehicleState.name,
                                        style: TextStyle(
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSurface,
                                        ),
                                      ),
                                      if (vehicleState.regNumber.isNotEmpty) ...[
                                        const SizedBox(height: 2.0),
                                        Text(
                                          vehicleState.regNumber,
                                          style: TextStyle(
                                            fontSize: 12.0,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                      if (vehicleState.specs.isNotEmpty) ...[
                                        const SizedBox(height: 2.0),
                                        Text(
                                          vehicleState.specs,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          InkWell(
                            onTap: () => _showUserVehiclesListModalSheet(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'View All Vehicles',
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16.0),

              // 5. Emergency Contact Section
              _buildSectionContainer(
                context,
                icon: Icons.phone_in_talk_rounded,
                title: 'Emergency Contact',
                onEdit: () => _showEditEmergencyContactSheet(context),
                child: Column(
                  children: [
                    _ProfileInfoRow(
                      label: 'Full Name',
                      value: primaryContact?.name.trim().isNotEmpty == true
                          ? primaryContact!.name
                          : 'Not Available',
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Relationship',
                      value: primaryContact?.relation.trim().isNotEmpty == true
                          ? primaryContact!.relation
                          : 'Not Available',
                    ),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(
                      label: 'Alternate Phone Number',
                      value: primaryContact?.phone.trim().isNotEmpty == true
                          ? primaryContact!.phone
                          : 'Not Available',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // 7. Notifications Section
              _buildSectionContainer(
                context,
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                child: Column(
                  children: [
                    _buildSwitchRow(
                      context,
                      'Push Notifications',
                      Icons.notifications_none_rounded,
                      notifPrefs.pushEnabled,
                      (val) {
                        ref.read(notificationPreferencesProvider.notifier).togglePush(val);
                      },
                    ),
                    Divider(height: 16.0, color: cs.outline),
                    _buildSwitchRow(
                      context,
                      'SMS Notification',
                      Icons.chat_bubble_outline_rounded,
                      notifPrefs.smsEnabled,
                      (val) {
                        ref.read(notificationPreferencesProvider.notifier).toggleSms(val);
                      },
                    ),
                    Divider(height: 16.0, color: cs.outline),
                    _buildSwitchRow(
                      context,
                      'Email Notification',
                      Icons.mail_outline_rounded,
                      notifPrefs.emailEnabled,
                      (val) {
                        ref.read(notificationPreferencesProvider.notifier).toggleEmail(val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // 8. Service History Section
              _buildSectionContainer(
                context,
                icon: Icons.assignment_rounded,
                title: 'Service History',
                child: Column(
                  children: [
                    _ProfileInfoRow(label: 'Completed Service', value: serviceSummary.completed.toString()),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(label: 'Pending Requests', value: serviceSummary.pending.toString()),
                    Divider(height: 20.0, color: cs.outline),
                    _ProfileInfoRow(label: 'Cancelled Requests', value: serviceSummary.cancelled.toString()),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // 9. Support Section
              _buildSectionContainer(
                context,
                icon: Icons.headset_mic_rounded,
                title: 'Support',
                child: Column(
                  children: [
                    _buildLinkRow(context, 'Help Centre', onTap: () => _showHelpCentreSheet(context)),
                    Divider(height: 16.0, color: cs.outline),
                    _buildLinkRow(context, 'Contact Support', onTap: () => _showHelpCentreSheet(context)),
                    Divider(height: 16.0, color: cs.outline),
                    _buildLinkRow(context, 'FAQ', onTap: () => _showFaqSheet(context)),
                    Divider(height: 16.0, color: cs.outline),
                    _buildLinkRow(context, 'Report an Issue', onTap: () => _showReportIssueSheet(context)),
                    Divider(height: 16.0, color: cs.outline),
                    _buildLinkRow(context, 'About the App', onTap: () => _showAboutAppDialog(context)),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // 10. App Settings Section (Theme Selector Dialog)
              _buildSectionContainer(
                context,
                icon: Icons.settings_rounded,
                title: 'App Settings',
                child: Column(
                  children: [
                    _buildLinkRow(context, 'Language', trailingText: 'English'),
                    Divider(height: 16.0, color: cs.outline),
                    // Theme Switch Dialog Row
                    InkWell(
                      onTap: () => _showThemeSelectionDialog(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Theme',
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  isDark ? 'Dark Mode' : 'Light Mode',
                                  style: TextStyle(
                                    fontSize: 13.0,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 4.0),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Divider(height: 16.0, color: cs.outline),
                    _buildLinkRow(
                      context,
                      'Delete Account',
                      onTap: () => _showDeleteAccountDialog(context),
                    ),
                    Divider(height: 16.0, color: cs.outline),
                    _buildLinkRow(
                      context,
                      'Logout',
                      isRed: true,
                      iconData: Icons.logout_rounded,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32.0),
            ],
          ),
        ),
      ),
    ],
  ),
),
);
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to log out of YathraCare?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sosRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(profileRepositoryProvider).logout();
              } catch (e) {
                debugPrint('ℹ️ Server logout error: $e');
              }
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
          'Are you sure you want to permanently delete your account? This action cannot be undone and all your data will be erased.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(profileRepositoryProvider).deleteAccount();
                await ref.read(authNotifierProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete account: $e')),
                  );
                }
              }
            },
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }

  void _showHelpCentreSheet(BuildContext context) {
    final supportAsync = ref.read(supportInfoProvider);
    final support = supportAsync.value ?? const SupportInfoModel();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Help Centre & Support', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.phone_rounded, color: Colors.green),
                title: const Text('Toll-Free Helpline'),
                subtitle: Text(support.helpline),
              ),
              ListTile(
                leading: const Icon(Icons.email_rounded, color: Colors.blue),
                title: const Text('Email Support'),
                subtitle: Text(support.email),
              ),
              ListTile(
                leading: const Icon(Icons.chat_rounded, color: Colors.teal),
                title: const Text('WhatsApp Assistance'),
                subtitle: Text(support.whatsapp),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFaqSheet(BuildContext context) {
    final supportAsync = ref.read(supportInfoProvider);
    final support = supportAsync.value ?? const SupportInfoModel();
    final faqs = support.faqs.isNotEmpty
        ? support.faqs
        : const [
            FaqItem(
              question: 'How do I add a new vehicle?',
              answer: 'Go to User Profile > My Vehicle and tap "+ Add New" to add your vehicle details.',
            ),
            FaqItem(
              question: 'How do I request emergency SOS?',
              answer: 'Tap the SOS button in the bottom navigation bar to trigger immediate roadside assistance.',
            ),
            FaqItem(
              question: 'How do I update notification preferences?',
              answer: 'Toggle Push, SMS, or Email switches in the Notifications section on your profile.',
            ),
          ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Frequently Asked Questions (FAQ)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  itemCount: faqs.length,
                  itemBuilder: (_, index) {
                    final item = faqs[index];
                    return ExpansionTile(
                      title: Text(item.question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Text(item.answer, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReportIssueSheet(BuildContext context) {
    final issueCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 20.0,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Report an Issue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Please describe the problem you are experiencing:', style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 12),
            TextField(
              controller: issueCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Describe the issue here...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (issueCtrl.text.trim().isNotEmpty) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Issue reported successfully. Our team will contact you shortly.')),
                    );
                  }
                },
                child: const Text('Submit Report'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'YathraCare User App',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.directions_car_rounded, size: 40, color: Color(0xFF003882)),
      children: const [
        Text('YathraCare is your complete digital automobile companion for roadside assistance, digital garage, and vehicle maintenance services.'),
      ],
    );
  }

  Widget _buildVehiclePlaceholder(double width, double height, ColorScheme cs) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: cs.outline.withAlpha(60), width: 0.8),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.directions_car_outlined,
        size: (height * 0.5).clamp(20.0, 32.0),
        color: cs.onSurfaceVariant.withAlpha(120),
      ),
    );
  }

  Widget _buildSectionContainer(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget child,
    VoidCallback? onEdit,
    Widget? actionWidget,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: cs.outline,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: cs.primary, size: 20.0),
                  const SizedBox(width: 8.0),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              if (onEdit != null)
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: cs.primary, size: 20.0),
                  onPressed: onEdit,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                )
              else if (actionWidget != null)
                actionWidget,
            ],
          ),
          const SizedBox(height: 14.0),
          child,
        ],
      ),
    );
  }

  Widget _buildSwitchRow(BuildContext context, String label, IconData iconData, bool value, ValueChanged<bool> onChanged) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(iconData, size: 18.0, color: cs.onSurfaceVariant),
            const SizedBox(width: 10.0),
            Text(label, style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w600, color: cs.onSurface)),
          ],
        ),
        Switch(
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildLinkRow(BuildContext context, String label, {String? trailingText, bool isRed = false, IconData? iconData, VoidCallback? onTap}) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (iconData != null) ...[
                  Icon(iconData, size: 18.0, color: isRed ? AppColors.sosRed : cs.onSurfaceVariant),
                  const SizedBox(width: 8.0),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    color: isRed ? AppColors.sosRed : cs.onSurface,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                if (trailingText != null)
                  Text(
                    trailingText,
                    style: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                  ),
                const SizedBox(width: 4.0),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14.0,
                  color: isRed ? AppColors.sosRed : cs.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _ProfileInfoRow({required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.0,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16.0),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 6.0),
                trailing!,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
