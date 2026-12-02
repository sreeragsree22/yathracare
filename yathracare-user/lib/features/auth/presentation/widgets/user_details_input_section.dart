import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';

class UserDetailsInputSection extends ConsumerStatefulWidget {
  const UserDetailsInputSection({super.key});

  @override
  ConsumerState<UserDetailsInputSection> createState() =>
      _UserDetailsInputSectionState();
}

class _UserDetailsInputSectionState
    extends ConsumerState<UserDetailsInputSection> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  Future<void> _submitDetails() async {
    if (_isSubmitting) return;

    final name = _nameController.text.trim();
    final dob = _dobController.text.trim();
    final gender = _genderController.text.trim();

    setState(() => _isSubmitting = true);

    try {
      if (name.isNotEmpty) {
        await AuthSession.instance.saveName(name);
      }
      if (dob.isNotEmpty) {
        await AuthSession.instance.saveDob(dob);
      }
      if (gender.isNotEmpty) {
        await AuthSession.instance.saveGender(gender);
      }

      if (name.isNotEmpty || dob.isNotEmpty || gender.isNotEmpty) {
        ref.read(personalInfoProvider.notifier).update((state) {
          final newState = Map<String, String>.from(state);
          if (name.isNotEmpty) newState['fullName'] = name;
          if (dob.isNotEmpty) newState['dob'] = dob;
          if (gender.isNotEmpty) newState['gender'] = gender;
          return newState;
        });

        // Persist entered name (and dob/gender) to backend API POST /api/user/profile
        await ref.read(userProfileStateNotifierProvider.notifier).updateProfile(
          name: name.isNotEmpty ? name : null,
          dob: dob.isNotEmpty ? dob : null,
          gender: gender.isNotEmpty ? gender : null,
        );
      }
    } catch (e) {
      debugPrint('Error saving user profile during onboarding: $e');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
      ref.read(authNotifierProvider.notifier).completeUserDetails();
    }
  }

  void _skipDetails() {
    ref.read(authNotifierProvider.notifier).completeUserDetails();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      setState(() {
        _dobController.text = formatted;
      });
    }
  }

  void _selectGender() {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: ['Male', 'Female', 'Other'].map((g) {
                return ListTile(
                  title: Text(
                    g,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _genderController.text = g;
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12.0),
          Text(
            'Almost There!',
            style: TextStyle(
              fontSize: 22.0,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4.0),
          Text(
            'Tell us a few details about You',
            style: TextStyle(
              fontSize: 12.5,
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),

          // Illustration Image
          const Center(
            child: AppAssetImage(
              path: AppImages.userDetails,
              height: 180.0,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 24.0),

          // 1. Name Input Field
          _buildTextField(
            context,
            controller: _nameController,
            hintText: 'Enter your Name',
            svgIconPath: AppIcons.username,
          ),
          const SizedBox(height: 14.0),

          // 2. Date of Birth Input Field
          _buildTextField(
            context,
            controller: _dobController,
            hintText: 'Date Of Birth',
            svgIconPath: AppIcons.dob,
            readOnly: true,
            onTap: _selectDate,
          ),
          const SizedBox(height: 14.0),

          // 3. Gender Input Field
          _buildTextField(
            context,
            controller: _genderController,
            hintText: 'Gender',
            svgIconPath: AppIcons.gender,
            readOnly: true,
            onTap: _selectGender,
          ),
          const SizedBox(height: 28.0),

          // Buttons Row (SKIP & SUBMIT)
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44.0,
                  child: OutlinedButton(
                    onPressed: _skipDetails,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cs.primary, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: Text(
                      'SKIP',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: SizedBox(
                  height: 44.0,
                  child: ElevatedButton(
                    onPressed: _submitDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0552EB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20.0,
                            height: 20.0,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'SUBMIT',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // Information Footer Note
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.info,
                size: 14.0,
                color: Color(0xFF0552EB),
              ),
              const SizedBox(width: 6.0),
              Flexible(
                child: Text(
                  'Your Information will be safe with us and will never be shared',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
        ],
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String hintText,
    required String svgIconPath,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: cs.outline, width: 1.0),
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        style: TextStyle(fontSize: 14.0, color: cs.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12.0),
            child: AppAssetImage(
              path: svgIconPath,
              width: 20.0,
              height: 20.0,
              color: cs.onSurfaceVariant,
            ),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        ),
      ),
    );
  }
}
