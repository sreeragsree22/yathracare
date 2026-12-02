import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/mechanic/presentation/widgets/mechanic_stepper_header.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/vehicle_brand_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/brands_selection_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/providers/vehicle_brand_catalog_provider.dart';

class MechanicSpecializationScreen extends ConsumerStatefulWidget {
  const MechanicSpecializationScreen({super.key});

  @override
  ConsumerState<MechanicSpecializationScreen> createState() =>
      _MechanicSpecializationScreenState();
}

class _MechanicSpecializationScreenState
    extends ConsumerState<MechanicSpecializationScreen> {
  final TextEditingController _customItemController = TextEditingController();
  late TextEditingController _jobsCompletedController;

  @override
  void initState() {
    super.initState();
    _jobsCompletedController = TextEditingController();
    final currentPersonal = ref.read(mechanicPersonalInfoProvider);
    if (currentPersonal.id == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hydrateFromBackend();
      });
    }
  }

  Future<void> _hydrateFromBackend() async {
    final res = await ref
        .read(mechanicProfileUpdateProvider.notifier)
        .fetchProfileIfNeeded();
    if (!mounted || res == null || !res.success || res.specializationData == null) {
      return;
    }
    final spec = ref.read(mechanicSpecializationProvider);
    if (spec.jobsCompleted != null) {
      setState(() {
        _jobsCompletedController.text = spec.jobsCompleted.toString();
      });
    }
  }

  final List<String> _primarySpecializations = [
    'Car Mechanic',
    'Car AC Repair',
    'Oil Change',
    'Brake Service',
    'Tyre Repair',
  ];

  final List<String> _vehicleCategories =
      List<String>.from(VehicleBrandCatalogData.canonicalCategories);

  final List<String> _vehicleTypes = [
    'SUV',
    'Sedan',
    'Trucks',
    'Luxury Cars',
    'Vans',
    'EV / Electric',
  ];

  final List<String> _brandsList = [
    'Maruti Suzuki',
    'Hyundai',
    'Tata',
    'Mahindra',
    'Toyota',
    'Honda',
  ];

  final List<String> _serviceTypesList = [
    'Workshop Service',
    'Doorstep Service',
    'Roadside Assistance',
  ];

  final List<String> _daysList = [
    'Mon',
    'Tue',
    'Wed',
    'Thur',
    'Fri',
    'Sat',
    'Sun',
  ];

  final List<String> _certificationsList = [
    'ASE Certified',
    'EV Certified',
    'Bosch Certified',
  ];

  final List<String> _experienceOptions = [
    '1-2 Yrs',
    '3-5 Yrs',
    '5-10 Yrs',
    '10+ Yrs',
  ];

  final List<String> _availabilityOptions = [
    'Full Time',
    'Part Time',
    'On-Demand',
  ];

  final List<String> _distanceOptions = [
    '5 Km',
    '10 Km',
    '15 Km',
    '25 Km',
    '50 Km',
  ];

  final List<String> _hoursList = [
    '08:00 AM',
    '09:00 AM',
    '10:00 AM',
    '06:00 PM',
    '08:00 PM',
    '09:00 PM',
    '10:00 PM',
  ];

  @override
  void dispose() {
    _customItemController.dispose();
    _jobsCompletedController.dispose();
    super.dispose();
  }

  void _showAddCustomDialog({
    required String title,
    required ValueChanged<String> onAdd,
  }) {
    _customItemController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title,
            style: AppTextStyles.headingSmall(color: AppColors.textPrimary)),
        content: TextField(
          controller: _customItemController,
          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter name',
            hintStyle: AppTextStyles.inputHint(color: AppColors.textHint),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = _customItemController.text.trim();
              if (text.isNotEmpty) {
                onAdd(text);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _onNextPressed() async {
    final updateState = ref.read(mechanicSpecializationUpdateProvider);
    if (updateState.isLoading) {
      return;
    }

    final spec = ref.read(mechanicSpecializationProvider);

    if (spec.primarySpecializations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one primary specialization'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (spec.vehicleCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one vehicle category'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (spec.vehicleTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one vehicle type'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final jobs = int.tryParse(_jobsCompletedController.text.trim());
    if (jobs == null || jobs <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid total jobs completed'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (spec.brandsExperienced.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one brand experienced with'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (spec.serviceTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one service type'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (spec.workingDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one working day'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    ref.read(mechanicSpecializationProvider.notifier).updateJobsCompleted(jobs);
    final updatedSpec = ref.read(mechanicSpecializationProvider);

    final response = await ref
        .read(mechanicSpecializationUpdateProvider.notifier)
        .submitSpecialization(updatedSpec);

    if (!mounted) return;

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Specialization details saved successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pushNamed(AppRouter.mechanicUploadDocuments);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Failed to save specialization details. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = ref.watch(mechanicSpecializationProvider);
    final notifier = ref.read(mechanicSpecializationProvider.notifier);
    final updateState = ref.watch(mechanicSpecializationUpdateProvider);
    final isSubmitting = updateState.isLoading;
    final brandCatalogAsync = ref.watch(vehicleBrandCatalogProvider);
    final brandCatalogCategories =
        brandCatalogAsync.valueOrNull?.categories ?? const <VehicleBrandCategoryGroup>[];

    if (_jobsCompletedController.text.isEmpty && spec.jobsCompleted != null) {
      _jobsCompletedController.text = spec.jobsCompleted.toString();
    }

    return Scaffold(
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
                    'Specialization',
                    style: AppTextStyles.headingMedium(
                            color: AppColors.textPrimary)
                        .copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Tell us about your skills and services',
                    style:
                        AppTextStyles.bodySmall(color: AppColors.textSecondary)
                            .copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 4-Step Stepper Header (Step 2 active)
              const MechanicStepperHeader(currentStep: 2),

              const SizedBox(height: 14),

              // 1. Primary Specialization Card
              _buildSectionContainer(
                title: 'Specialized In / Primary Specialization',
                isRequired: true,
                iconData: Icons.build_outlined,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ..._primarySpecializations.map((item) {
                      final isSelected =
                          spec.primarySpecializations.contains(item);
                      return _buildSelectableChip(
                        label: item,
                        isSelected: isSelected,
                        onTap: () => notifier.togglePrimarySpecialization(item),
                      );
                    }),
                    _buildAddMoreChip(
                      onTap: () => _showAddCustomDialog(
                        title: 'Add Specialization',
                        onAdd: (item) {
                          setState(() => _primarySpecializations.add(item));
                          notifier.addCustomPrimarySpecialization(item);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. Vehicle Categories Card
              _buildSectionContainer(
                title: 'Vehicle Categories',
                isRequired: true,
                iconData: Icons.category_outlined,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ..._vehicleCategories.map((item) {
                      final isSelected = spec.vehicleCategories.contains(item);
                      return _buildSelectableChip(
                        label: item,
                        isSelected: isSelected,
                        onTap: () => notifier.toggleVehicleCategory(item),
                      );
                    }),
                    _buildAddMoreChip(
                      onTap: () => _showAddCustomDialog(
                        title: 'Add Vehicle Category',
                        onAdd: (item) {
                          setState(() => _vehicleCategories.add(item));
                          notifier.addCustomVehicleCategory(item);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. Vehicle Type Service Card
              _buildSectionContainer(
                title: 'Vehicle Type Service',
                isRequired: true,
                iconData: Icons.directions_car_outlined,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ..._vehicleTypes.map((item) {
                      final isSelected = spec.vehicleTypes.contains(item);
                      return _buildSelectableChip(
                        label: item,
                        isSelected: isSelected,
                        onTap: () => notifier.toggleVehicleType(item),
                      );
                    }),
                    _buildAddMoreChip(
                      onTap: () => _showAddCustomDialog(
                        title: 'Add Vehicle Type',
                        onAdd: (item) {
                          setState(() => _vehicleTypes.add(item));
                          notifier.addCustomVehicleType(item);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 3. Years of Experience & Availability Row
              Row(
                children: [
                  Expanded(
                    child: _buildSectionContainer(
                      title: 'Years of Experience',
                      isRequired: true,
                      iconData: Icons.calendar_today_outlined,
                      child: _buildDropdown(
                        value: spec.yearsOfExperience,
                        items: _experienceOptions,
                        onChanged: (val) {
                          if (val != null) {
                            notifier.updateYearsOfExperience(val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSectionContainer(
                      title: 'Availability',
                      isRequired: true,
                      iconData: Icons.access_time_outlined,
                      child: _buildDropdown(
                        value: spec.availability,
                        items: _availabilityOptions,
                        onChanged: (val) {
                          if (val != null) notifier.updateAvailability(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // 4. Jobs Completed (Required)
              _buildSectionContainer(
                title: 'Jobs Completed',
                isRequired: true,
                iconData: Icons.work_outline_rounded,
                child: TextField(
                  controller: _jobsCompletedController,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'e.g. 500, 1000, 2500',
                    hintStyle:
                        AppTextStyles.inputHint(color: AppColors.textHint)
                            .copyWith(fontSize: 11),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  ),
                  onChanged: (val) {
                    final j = int.tryParse(val.trim());
                    if (j != null) notifier.updateJobsCompleted(j);
                  },
                ),
              ),

              const SizedBox(height: 14),

              // 5. Brands Experienced With (Required)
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
                  availableBrands: _brandsList,
                  selectedBrands: spec.brandsExperienced.toList(),
                  selectedVehicleCategories: spec.vehicleCategories.toList(),
                  filterByVehicleCategories: true,
                  categoryGroups: brandCatalogCategories,
                  isLoadingCatalog: brandCatalogAsync.isLoading,
                  onBrandsChanged: notifier.setBrandsExperienced,
                  onAddBrandTap: () => _showAddCustomDialog(
                    title: 'Add Brand',
                    onAdd: (item) {
                      setState(() => _brandsList.add(item));
                      notifier.addCustomBrand(item);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 5. Service Type Card
              _buildSectionContainer(
                title: 'Service Type',
                isRequired: true,
                iconData: Icons.home_repair_service_outlined,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _serviceTypesList.map((type) {
                    final isSelected = spec.serviceTypes.contains(type);
                    return _buildSelectableChip(
                      label: type,
                      isSelected: isSelected,
                      onTap: () => notifier.toggleServiceType(type),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              // 6. Working Days Card
              _buildSectionContainer(
                title: 'Working Days',
                isRequired: true,
                iconData: Icons.calendar_month_outlined,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _daysList.map((day) {
                    final isSelected = spec.workingDays.contains(day);
                    return _buildSelectableChip(
                      label: day,
                      isSelected: isSelected,
                      onTap: () => notifier.toggleWorkingDay(day),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              // 7. Working Hours Card
              _buildSectionContainer(
                title: 'Working Hours',
                isRequired: true,
                iconData: Icons.schedule_outlined,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('starting time',
                              style: AppTextStyles.caption(
                                      color: AppColors.textSecondary)
                                  .copyWith(fontSize: 9)),
                          const SizedBox(height: 4),
                          _buildDropdown(
                            value: spec.startTime,
                            items: _hoursList,
                            onChanged: (val) {
                              if (val != null) {
                                notifier.updateWorkingHours(start: val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.0),
                      child: Icon(Icons.arrow_forward,
                          size: 16, color: AppColors.textSecondary),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ending time',
                              style: AppTextStyles.caption(
                                      color: AppColors.textSecondary)
                                  .copyWith(fontSize: 9)),
                          const SizedBox(height: 4),
                          _buildDropdown(
                            value: spec.endTime,
                            items: _hoursList,
                            onChanged: (val) {
                              if (val != null) {
                                notifier.updateWorkingHours(end: val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 8. Working Distance Card
              _buildSectionContainer(
                title: 'Working Distance',
                isRequired: true,
                iconData: Icons.near_me_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('upto',
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(fontSize: 9)),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 130,
                      child: _buildDropdown(
                        value: spec.workingDistance,
                        items: _distanceOptions,
                        onChanged: (val) {
                          if (val != null) notifier.updateWorkingDistance(val);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 9. Certifications (Optional) Card
              _buildSectionContainer(
                title: 'Certifications( Optional)',
                isRequired: false,
                iconData: Icons.workspace_premium_outlined,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ..._certificationsList.map((cert) {
                      final isSelected = spec.certifications.contains(cert);
                      return _buildSelectableChip(
                        label: cert,
                        isSelected: isSelected,
                        onTap: () => notifier.toggleCertification(cert),
                      );
                    }),
                    _buildAddMoreChip(
                      onTap: () => _showAddCustomDialog(
                        title: 'Add Certification',
                        onAdd: (item) {
                          setState(() => _certificationsList.add(item));
                          notifier.addCustomCertification(item);
                        },
                      ),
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
                      onTap: () => Navigator.of(context).pop(),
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
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required bool isRequired,
    required IconData iconData,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(iconData, size: 15, color: AppColors.primary),
              const SizedBox(width: 5),
              Expanded(
                child: RichText(
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: title,
                        style: AppTextStyles.bodySmall(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isRequired)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(
                              color: AppColors.error,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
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

  Widget _buildAddMoreChip({required VoidCallback onTap}) {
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
              'More',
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

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.inputBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 16, color: AppColors.textSecondary),
          style: AppTextStyles.bodySmall(color: AppColors.textPrimary)
              .copyWith(fontSize: 10.5),
          onChanged: onChanged,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item,
                  style: AppTextStyles.bodySmall(color: AppColors.textPrimary)
                      .copyWith(fontSize: 10.5)),
            );
          }).toList(),
        ),
      ),
    );
  }
}
