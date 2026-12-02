import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/ev_charging_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/fuel_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/marketplace_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/rental_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/constants/tyre_brand_constants.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/vehicle_brand_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/providers/vehicle_brand_catalog_provider.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/about_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/brands_selection_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/core_business_fields_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/payment_methods_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/common/supported_vehicle_types_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/rental/rental_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/taxi/taxi_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/ev_charging/ev_charging_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/parking/parking_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/fuel_station/fuel_station_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/towing/towing_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/scrap/scrap_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/marketplace/marketplace_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/workshop/workshop_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/vehicle_care/vehicle_care_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/tyre_repair/tyre_repair_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/pollution_check/pollution_check_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/vehicle_detailing/vehicle_detailing_section.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_amenity_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_brand_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_custom_option_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_highlight_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_tyre_brand_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/add_why_choose_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/marketplace/add_popular_vehicle_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/rental/add_rental_vehicle_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/branch_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/taxi/add_taxi_car_dialog.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_map_picker_sheet.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/language_selector_widget.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/stepper_header.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/workshop_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/fuel_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/taxi_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/doorstep_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/towing_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/accessories_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_station_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/pollution_check_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/marketplace_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/vehicle_scrap_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/ambulance_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/rental_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/tyre_repair_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/vehicle_care_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/vehicle_detailing_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/parking_business_details_model.dart';
import 'package:yathracare_provider/features/service_details/providers/service_details_providers.dart';

class BusinessDetailsScreen extends ConsumerStatefulWidget {
  const BusinessDetailsScreen({super.key});

  @override
  ConsumerState<BusinessDetailsScreen> createState() =>
      _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends ConsumerState<BusinessDetailsScreen> {
  bool _isSubmitting = false;
  late TextEditingController _businessNameController;
  late TextEditingController _ownerNameController;
  late TextEditingController _addressController;
  late TextEditingController _landmarkController;
  late TextEditingController _emailController;
  late TextEditingController _contactNumberController;
  late TextEditingController _whatsappNumberController;
  late TextEditingController _workingDaysController;
  late TextEditingController _workingHoursController;
  late TextEditingController _customBrandController;
  late TextEditingController _aboutController;
  late TextEditingController _yearsOfExperienceController;
  late TextEditingController _customersServedController;
  late TextEditingController _jobsCompletedController;
  late TextEditingController _customTyreBrandController;
  late TextEditingController _totalEvSlotsController;
  late TextEditingController _availableEvSlotsController;
  late TextEditingController _customAmenityController;
  late TextEditingController _customHighlightController;
  late TextEditingController _customWhyChooseController;
  late TextEditingController _totalSlotsController;
  late TextEditingController _availableSlotsController;
  late TextEditingController _customTaxiInputController;
  late ScrollController _scrollController;

  bool _sameAsContactNumber = false;
  String _lastCatId = '';
  String _lastBranchId = '';
  final Map<String, List<String>> _brandsMap = {};
  final Map<String, List<String>> _tyreBrandsMap = {};
  final Map<String, List<String>> _amenitiesMap = {};
  final Map<String, List<String>> _highlightsMap = {};
  final Map<String, List<String>> _whyChooseMap = {};
  final Map<String, bool> _applyBrandsToAllBranchesMap = {};
  final Map<String, bool> _usePreviousServiceDetailsMap = {};
  final Map<String, List<String>> _carWhyChooseMap = {};
  final Map<String, List<String>> _bikeWhyChooseMap = {};
  final Map<String, List<String>> _customRentalCarCategoriesMap = {};
  final Map<String, List<String>> _customRentalBikeCategoriesMap = {};
  final Map<String, List<String>> _customRentalFuelTypesMap = {};
  final Map<String, List<String>> _customSupportedVehicleTypesMap = {};
  final Map<String, List<String>> _customRentalCarTypesMap = {};
  final Map<String, List<String>> _customRentalBikeTypesMap = {};
  static const List<String> _defaultSupportedVehicles =
      VehicleBrandCatalogData.canonicalCategories;
  static const List<String> _defaultCarWhyChoose = [
    'Clean & Sanitized Cars',
    '24x7 Roadside Assistance',
    'Zero Security Deposit',
    'Unlimited Kilometers',
    'Well Maintained Fleet',
    'Doorstep Delivery Available',
  ];
  static const List<String> _defaultBikeWhyChoose = [
    'Complimentary Helmets',
    'Well Serviced Bikes',
    'Affordable Daily / Hourly Rates',
    'Quick Paperless KYC',
    'Flexible Extension',
    'Doorstep Delivery Available',
  ];
  static const List<String> _defaultBrandsList = [
    'Maruti Suzuki',
    'Hyundai',
    'Tata',
    'Mahindra',
    'Toyota',
    'Honda',
  ];
  static const List<String> _defaultPaymentMethods = [
    'Cash',
    'UPI',
    'Card',
    'Net Banking',
  ];

  @override
  void initState() {
    super.initState();
    _businessNameController = TextEditingController();
    _ownerNameController = TextEditingController();
    _addressController = TextEditingController();
    _landmarkController = TextEditingController();
    _emailController = TextEditingController();
    _contactNumberController = TextEditingController();
    _whatsappNumberController = TextEditingController();
    _workingDaysController = TextEditingController();
    _workingHoursController = TextEditingController();
    _customBrandController = TextEditingController();
    _aboutController = TextEditingController();
    _yearsOfExperienceController = TextEditingController();
    _customersServedController = TextEditingController();
    _jobsCompletedController = TextEditingController();
    _customTyreBrandController = TextEditingController();
    _totalEvSlotsController = TextEditingController();
    _availableEvSlotsController = TextEditingController();
    _customAmenityController = TextEditingController();
    _customHighlightController = TextEditingController();
    _customWhyChooseController = TextEditingController();
    _totalSlotsController = TextEditingController();
    _availableSlotsController = TextEditingController();
    _customTaxiInputController = TextEditingController();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncServerBranches();
    });
  }

  Future<void> _syncServerBranches() async {
    try {
      final branches = await ref.read(branchRepositoryProvider).getBranches();
      if (branches.isNotEmpty && mounted) {
        ref.read(branchesProvider.notifier).syncServerBranches(branches);
      }
    } catch (_) {}
  }

  bool _initializedFromArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromArgs) {
      _initializedFromArgs = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        if (args['initialBranchId'] != null) {
          final branchId = args['initialBranchId'] as String;
          Future.microtask(() {
            ref.read(activeBranchTabProvider.notifier).state = branchId;
          });
        }
        if (args['selectedServiceCategories'] is List) {
          final cats = (args['selectedServiceCategories'] as List)
              .map((e) => ServiceIdentifiers.normalize(e.toString()))
              .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
              .toSet();
          if (cats.isNotEmpty) {
            Future.microtask(() {
              ref.read(selectedBusinessTypesProvider.notifier).state = cats;
            });
          }
        }
        if (args['initialServiceCategory'] != null) {
          final catId = args['initialServiceCategory'] as String;
          Future.microtask(() {
            ref.read(activeServiceTabProvider.notifier).state = catId;
            final currentSelected = ref.read(selectedBusinessTypesProvider);
            if (!currentSelected.contains(catId)) {
              ref.read(selectedBusinessTypesProvider.notifier).state = {
                ...currentSelected,
                catId,
              };
            }
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _emailController.dispose();
    _contactNumberController.dispose();
    _whatsappNumberController.dispose();
    _workingDaysController.dispose();
    _workingHoursController.dispose();
    _customBrandController.dispose();
    _aboutController.dispose();
    _yearsOfExperienceController.dispose();
    _customersServedController.dispose();
    _jobsCompletedController.dispose();
    _customTyreBrandController.dispose();
    _totalEvSlotsController.dispose();
    _availableEvSlotsController.dispose();
    _customAmenityController.dispose();
    _customHighlightController.dispose();
    _customWhyChooseController.dispose();
    _totalSlotsController.dispose();
    _availableSlotsController.dispose();
    _customTaxiInputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _isDeletingBranch = false;

  Future<void> _handleDeleteBranch(String branchId) async {
    if (_isDeletingBranch) return;
    final branches = ref.read(branchesProvider);
    if (branches.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete the only remaining branch.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isDeletingBranch = true;
    });

    try {
      final response =
          await ref.read(branchesProvider.notifier).deleteBranch(branchId);
      if (!mounted) return;
      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message.isNotEmpty
                ? response.message
                : 'Branch deleted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message.isNotEmpty
                ? response.message
                : 'Failed to delete branch'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingBranch = false;
        });
      }
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients &&
        _scrollController.position.hasContentDimensions) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  String _getCategoryTitle(String id) => ServiceIdentifiers.getDisplayName(id);

  Set<String> _getExistingSubmittedTypes() {
    final submittedSet = <String>{};
    final dashServices =
        ref.read(dashboardServicesProvider).value ?? const <ServiceItemModel>[];
    for (final item in dashServices) {
      final slug = item.categorySlug.isNotEmpty
          ? ServiceIdentifiers.normalize(item.categorySlug)
          : ServiceIdentifiers.normalize(item.category);
      if (slug.isEmpty || slug == 'mechanic' || slug == 'driver') continue;
      if (item.isPartiallyFilled) continue;
      final badge = (item.statusBadge ?? '').toUpperCase();
      if (badge == 'DRAFT' ||
          badge == 'PARTIAL' ||
          badge == 'PARTIALLY_FILLED' ||
          badge == 'PARTIALLY FILLED' ||
          badge == 'INCOMPLETE') {
        continue;
      }
      submittedSet.add(slug);
    }
    final completeData =
        ref.read(onboardingCompleteDetailsProvider).value?.data;
    if (completeData != null) {
      for (final item in completeData.registeredBusinessTypes) {
        if (!item.isRegistered) continue;
        final norm = ServiceIdentifiers.normalize(item.categoryId);
        if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
          submittedSet.add(norm);
        }
      }
      if (submittedSet.isEmpty && completeData.submittedBusinessTypes.isNotEmpty) {
        for (final t in completeData.submittedBusinessTypes) {
          final norm = ServiceIdentifiers.normalize(t);
          if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
            submittedSet.add(norm);
          }
        }
      }
      for (final s in completeData.services) {
        String? cat;
        bool isPartial = false;
        String? badge;
        if (s is Map<String, dynamic>) {
          cat = s['category_slug']?.toString() ??
              s['category']?.toString() ??
              s['service_type']?.toString();
          isPartial =
              s['is_partially_filled'] == true || s['is_partially_filled'] == 1;
          badge = s['status']?.toString();
        } else if (s is ServiceItemModel) {
          cat = s.categorySlug.isNotEmpty ? s.categorySlug : s.category;
          isPartial = s.isPartiallyFilled;
          badge = s.statusBadge;
        }
        if (isPartial) continue;
        final upperBadge = (badge ?? '').toUpperCase();
        if (upperBadge == 'DRAFT' ||
            upperBadge == 'PARTIAL' ||
            upperBadge == 'INCOMPLETE') {
          continue;
        }
        if (cat != null && cat.isNotEmpty) {
          final norm = ServiceIdentifiers.normalize(cat);
          if (norm.isNotEmpty && norm != 'mechanic' && norm != 'driver') {
            submittedSet.add(norm);
          }
        }
      }
    }
    final unsubmitted = ref.read(unsubmittedCategoriesProvider);
    submittedSet.removeAll(unsubmitted);
    return submittedSet;
  }

  bool _isServiceAlreadyAdded(String branchId, String catId) {
    final normCat = ServiceIdentifiers.normalize(catId);
    final unsubmitted = ref.read(unsubmittedCategoriesProvider);
    if (unsubmitted.contains(normCat)) return false;

    final existingSubmitted = _getExistingSubmittedTypes();
    if (!existingSubmitted.contains(normCat)) return false;

    final branches = ref.read(branchesProvider);
    final branch = branches.where((b) => b.id == branchId).firstOrNull;
    if (branch != null && !branch.isDraft) {
      return branch.enabledServiceCategoryIds
          .map((c) => ServiceIdentifiers.normalize(c))
          .contains(normCat);
    }
    return false;
  }

  bool _isCurrentFormValid(String catId, String bId,
      {bool showFeedback = false}) {
    if (_isServiceAlreadyAdded(bId, catId)) return true;
    final branches = ref.read(branchesProvider);
    final branch =
        branches.firstWhere((b) => b.id == bId, orElse: () => branches.first);
    final bool isCatEnabled =
        branch.isPrimary || branch.enabledServiceCategoryIds.contains(catId);
    if (!isCatEnabled) return true;
    final allDetailsMap = ref.read(perServiceBusinessDetailsProvider);
    final compositeKey = '$bId:$catId';
    final details = allDetailsMap[compositeKey] ??
        (branch.isPrimary && allDetailsMap.containsKey(catId)
            ? allDetailsMap[catId]!
            : ref
                .read(perServiceBusinessDetailsProvider.notifier)
                .getDetails(catId, _getCategoryTitle(catId), branchId: bId));
    final error = _validateServiceDetails(
        catId, details, '${branch.name} - ${_getCategoryTitle(catId)}',
        branch: branch);
    if (error != null) {
      if (showFeedback && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: AppColors.error),
        );
      }
      return false;
    }
    return true;
  }

  bool _shouldShowBrands(String catId) {
    final normalized = ServiceIdentifiers.normalize(catId);
    const brandServiceIds = {
      ServiceIdentifiers.workshop,
      ServiceIdentifiers.taxiService,
      ServiceIdentifiers.driver,
      ServiceIdentifiers.vehicleCare,
      ServiceIdentifiers.vehicleDetailing,
      ServiceIdentifiers.rental,
      ServiceIdentifiers.marketplace,
      ServiceIdentifiers.accessories,
      ServiceIdentifiers.doorstepService,
      ServiceIdentifiers.serviceStation,
      ServiceIdentifiers.parking,
    };
    return brandServiceIds.contains(normalized);
  }

  List<String> _getAvailableBrands(String catId, List<String> selectedBrands) {
    final list = _brandsMap.putIfAbsent(
        catId, () => List<String>.from(_defaultBrandsList));
    for (final b in selectedBrands) {
      if (!list.contains(b)) {
        list.add(b);
      }
    }
    return list;
  }

  void _showAddBrandDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    _customBrandController.clear();
    showDialog(
      context: context,
      builder: (_) => AddBrandDialog(
        controller: _customBrandController,
        onAdd: (text) {
          setState(() {
            final list = _brandsMap.putIfAbsent(
                catId, () => List<String>.from(_defaultBrandsList));
            if (!list.contains(text)) {
              list.add(text);
            }
          });
          final currentList = List<String>.from(currentDetails.brands);
          if (!currentList.contains(text)) {
            currentList.add(text);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(brands: currentList),
                );
          }
        },
      ),
    );
  }

  bool _isEvCharging(String catId) => ServiceIdentifiers.isEvCharging(catId);

  bool _isTowing(String catId) => ServiceIdentifiers.isTowing(catId);

  bool _isVehicleDetailing(String catId) =>
      ServiceIdentifiers.isVehicleDetailing(catId);

  bool _isMarketplace(String catId) => ServiceIdentifiers.isMarketplace(catId);

  bool _isRental(String catId) => ServiceIdentifiers.isRental(catId);

  bool _isFuel(String catId) => ServiceIdentifiers.isFuel(catId);

  bool _isTaxi(String catId) => ServiceIdentifiers.isTaxi(catId);

  bool _isParking(String catId) => ServiceIdentifiers.isParking(catId);

  bool _isVehicleScrap(String catId) =>
      ServiceIdentifiers.isVehicleScrap(catId);

  bool _hasYearsOfExperience(String catId) => {
        ServiceIdentifiers.workshop,
        ServiceIdentifiers.vehicleCare,
        ServiceIdentifiers.tyreRepair,
        ServiceIdentifiers.pollutionCheck,
        ServiceIdentifiers.vehicleDetailing,
        ServiceIdentifiers.doorstepService,
        ServiceIdentifiers.accessories,
      }.contains(ServiceIdentifiers.normalize(catId));

  bool _hasAbout(String catId) {
    final normalized = ServiceIdentifiers.normalize(catId);
    return {
      ServiceIdentifiers.workshop,
      ServiceIdentifiers.vehicleCare,
      ServiceIdentifiers.tyreRepair,
      ServiceIdentifiers.pollutionCheck,
      ServiceIdentifiers.vehicleDetailing,
      ServiceIdentifiers.doorstepService,
      ServiceIdentifiers.rental,
      ServiceIdentifiers.serviceStation,
      ServiceIdentifiers.taxiService,
      ServiceIdentifiers.accessories,
      ServiceIdentifiers.marketplace,
      ServiceIdentifiers.vehicleScrap,
    }.contains(normalized);
  }

  bool _hasCustomersServed(String catId) =>
      ServiceIdentifiers.isWorkshop(catId);

  bool _hasPaymentMethods(String catId) =>
      ServiceIdentifiers.supportsPaymentMethods(catId);

  bool _hasLanguages(String catId) {
    final normalized = ServiceIdentifiers.normalize(catId);
    return {
      ServiceIdentifiers.vehicleCare,
      ServiceIdentifiers.tyreRepair,
      ServiceIdentifiers.pollutionCheck,
      ServiceIdentifiers.vehicleDetailing,
      ServiceIdentifiers.rental,
      ServiceIdentifiers.driver,
      ServiceIdentifiers.mechanic,
      ServiceIdentifiers.marketplace,
    }.contains(normalized);
  }

  bool _hasJobsCompleted(String catId) {
    final normalized = ServiceIdentifiers.normalize(catId);
    return normalized == ServiceIdentifiers.tyreRepair ||
        normalized == ServiceIdentifiers.mechanic;
  }

  bool _hasTyreBrands(String catId) => ServiceIdentifiers.isTyreRepair(catId);

  List<String> _getAvailableTyreBrands(
      String catId, List<String> selectedBrands) {
    final list = _tyreBrandsMap.putIfAbsent(
        catId, () => List<String>.from(TyreBrandsData.defaultTyreBrands));
    for (final b in selectedBrands) {
      if (!list.contains(b)) {
        list.add(b);
      }
    }
    return list;
  }

  void _showAddTyreBrandDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    _customTyreBrandController.clear();
    showDialog(
      context: context,
      builder: (_) => AddTyreBrandDialog(
        controller: _customTyreBrandController,
        onAdd: (text) {
          setState(() {
            final list = _tyreBrandsMap.putIfAbsent(catId,
                () => List<String>.from(TyreBrandsData.defaultTyreBrands));
            if (!list.contains(text)) {
              list.add(text);
            }
          });
          final currentList =
              List<String>.from(currentDetails.supportedTyreBrands);
          if (!currentList.contains(text)) {
            currentList.add(text);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(supportedTyreBrands: currentList),
                );
          }
        },
      ),
    );
  }

  List<String> _getAvailableAmenities(
      String catId, List<String> selectedAmenities) {
    final defaultList = ServiceIdentifiers.isFuel(catId)
        ? FuelConstants.defaultAmenities
        : EvChargingConstants.defaultAmenities;
    final list =
        _amenitiesMap.putIfAbsent(catId, () => List<String>.from(defaultList));
    for (final a in selectedAmenities) {
      if (!list.contains(a)) {
        list.add(a);
      }
    }
    return list;
  }

  void _showAddAmenityDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    _customAmenityController.clear();
    showDialog(
      context: context,
      builder: (_) => AddAmenityDialog(
        controller: _customAmenityController,
        onAdd: (text) {
          setState(() {
            final defaultList = ServiceIdentifiers.isFuel(catId)
                ? FuelConstants.defaultAmenities
                : EvChargingConstants.defaultAmenities;
            final list = _amenitiesMap.putIfAbsent(
                catId, () => List<String>.from(defaultList));
            if (!list.contains(text)) {
              list.add(text);
            }
          });
          final currentList = List<String>.from(currentDetails.amenities);
          final customList = List<String>.from(currentDetails.customAmenities);
          if (!currentList.contains(text)) currentList.add(text);
          if (!customList.contains(text)) customList.add(text);
          ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                catId,
                currentDetails.copyWith(
                    amenities: currentList, customAmenities: customList),
              );
        },
      ),
    );
  }

  List<String> _getAvailableHighlights(
      String catId, List<String> selectedHighlights) {
    final defaultList = ServiceIdentifiers.isFuel(catId)
        ? FuelConstants.defaultStationHighlights
        : EvChargingConstants.defaultStationHighlights;
    final list =
        _highlightsMap.putIfAbsent(catId, () => List<String>.from(defaultList));
    for (final h in selectedHighlights) {
      if (!list.contains(h)) {
        list.add(h);
      }
    }
    return list;
  }

  void _showAddHighlightDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    _customHighlightController.clear();
    showDialog(
      context: context,
      builder: (_) => AddHighlightDialog(
        controller: _customHighlightController,
        onAdd: (text) {
          setState(() {
            final defaultList = ServiceIdentifiers.isFuel(catId)
                ? FuelConstants.defaultStationHighlights
                : EvChargingConstants.defaultStationHighlights;
            final list = _highlightsMap.putIfAbsent(
                catId, () => List<String>.from(defaultList));
            if (!list.contains(text)) {
              list.add(text);
            }
          });
          final currentList =
              List<String>.from(currentDetails.stationHighlights);
          final customList =
              List<String>.from(currentDetails.customStationHighlights);
          if (!currentList.contains(text)) currentList.add(text);
          if (!customList.contains(text)) customList.add(text);
          ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                catId,
                currentDetails.copyWith(
                    stationHighlights: currentList,
                    customStationHighlights: customList),
              );
        },
      ),
    );
  }

  bool _hasSupportedVehicleTypes(String catId) {
    final normalized = ServiceIdentifiers.normalize(catId);
    const validServices = {
      ServiceIdentifiers.workshop,
      ServiceIdentifiers.towing,
      ServiceIdentifiers.vehicleDetailing,
      ServiceIdentifiers.driver,
      ServiceIdentifiers.doorstepService,
      ServiceIdentifiers.parking,
      ServiceIdentifiers.serviceStation,
      ServiceIdentifiers.accessories,
      ServiceIdentifiers.vehicleCare,
      ServiceIdentifiers.vehicleScrap,
    };
    return validServices.contains(normalized);
  }

  List<String> _getAvailableSupportedVehicles(
      String catId, List<String> selected,
      [List<VehicleBrandCategoryGroup> catalogCategories = const []]) {
    final defaults = catalogCategories.isNotEmpty
        ? catalogCategories.map((c) => c.name).toList()
        : _defaultSupportedVehicles;
    final list = _customSupportedVehicleTypesMap.putIfAbsent(
      catId,
      () => List<String>.from(defaults),
    );
    for (final c in defaults) {
      if (!list.contains(c)) {
        list.add(c);
      }
    }
    for (final v in selected) {
      if (!list.contains(v)) {
        list.add(v);
      }
    }
    return list;
  }

  void _showAddSupportedVehicleTypeDialog(
      String catId, ServiceBusinessDetailsModel currentDetails,
      {String? branchId}) {
    final isScrap = ServiceIdentifiers.isVehicleScrap(catId);
    _showAddCustomOptionDialog(
      title: isScrap ? 'Add Vehicle Category' : 'Add Supported Vehicle Type',
      hint: isScrap
          ? 'e.g. Vintage Cars, Construction Vehicles, Heavy Machinery'
          : 'e.g. Tractor, Superbike, Van, Bus',
      onAdded: (val) {
        final list = _customSupportedVehicleTypesMap.putIfAbsent(
          catId,
          () => List<String>.from(_defaultSupportedVehicles),
        );
        if (!list.contains(val)) {
          list.add(val);
        }
        final updated = [
          ...currentDetails.supportedVehicleTypes,
          if (!currentDetails.supportedVehicleTypes.contains(val)) val
        ];
        ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
              catId,
              currentDetails.copyWith(supportedVehicleTypes: updated),
              branchId: branchId,
            );
      },
    );
  }

  List<String> _getAvailableWhyChoose(
      String catId, List<String> selectedReasons) {
    final defaultList = ServiceIdentifiers.isRental(catId)
        ? RentalConstants.defaultWhyChoose
        : MarketplaceConstants.defaultWhyChoose;
    final list =
        _whyChooseMap.putIfAbsent(catId, () => List<String>.from(defaultList));
    for (final r in selectedReasons) {
      if (!list.contains(r)) {
        list.add(r);
      }
    }
    return list;
  }

  List<String> _getAvailableCarWhyChoose(
      String catId, List<String> selectedReasons) {
    final list = _carWhyChooseMap.putIfAbsent(
        catId, () => List<String>.from(_defaultCarWhyChoose));
    for (final r in selectedReasons) {
      if (!list.contains(r)) {
        list.add(r);
      }
    }
    return list;
  }

  List<String> _getAvailableBikeWhyChoose(
      String catId, List<String> selectedReasons) {
    final list = _bikeWhyChooseMap.putIfAbsent(
        catId, () => List<String>.from(_defaultBikeWhyChoose));
    for (final r in selectedReasons) {
      if (!list.contains(r)) {
        list.add(r);
      }
    }
    return list;
  }

  List<String> _getAvailableCarTypes(String catId, List<String> selected) {
    final list = _customRentalCarTypesMap.putIfAbsent(
        catId, () => List<String>.from(RentalConstants.defaultCarTypes));
    for (final s in selected) {
      if (!list.contains(s)) list.add(s);
    }
    return list;
  }

  void _showAddCarTypeDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    _showAddCustomOptionDialog(
      title: 'Add Car Type',
      hint: 'e.g. Convertible, Luxury Sedan, Minivan',
      onAdded: (val) {
        final list = _customRentalCarTypesMap.putIfAbsent(
            catId, () => List<String>.from(RentalConstants.defaultCarTypes));
        if (!list.contains(val)) list.add(val);
        final updated = [
          ...currentDetails.availableCarTypes,
          if (!currentDetails.availableCarTypes.contains(val)) val
        ];
        ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
              catId,
              currentDetails.copyWith(availableCarTypes: updated),
            );
      },
    );
  }

  List<String> _getAvailableBikeTypes(String catId, List<String> selected) {
    final list = _customRentalBikeTypesMap.putIfAbsent(
        catId, () => List<String>.from(RentalConstants.defaultBikeTypes));
    for (final s in selected) {
      if (!list.contains(s)) list.add(s);
    }
    return list;
  }

  void _showAddBikeTypeDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    _showAddCustomOptionDialog(
      title: 'Add Bike Type',
      hint: 'e.g. Electric Bike, Chopper, Moped',
      onAdded: (val) {
        final list = _customRentalBikeTypesMap.putIfAbsent(
            catId, () => List<String>.from(RentalConstants.defaultBikeTypes));
        if (!list.contains(val)) list.add(val);
        final updated = [
          ...currentDetails.availableBikeTypes,
          if (!currentDetails.availableBikeTypes.contains(val)) val
        ];
        ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
              catId,
              currentDetails.copyWith(availableBikeTypes: updated),
            );
      },
    );
  }

  void _showAddCustomOptionDialog({
    required String title,
    required String hint,
    required ValueChanged<String> onAdded,
  }) {
    showDialog(
      context: context,
      builder: (_) => AddCustomOptionDialog(
        title: title,
        hint: hint,
        onAdded: onAdded,
      ),
    );
  }

  void _showAddWhyChooseDialog(
      String catId, ServiceBusinessDetailsModel currentDetails,
      {String? targetType}) {
    _customWhyChooseController.clear();
    final isCar = targetType == 'car';
    final isBike = targetType == 'bike';
    final title = isCar
        ? 'Add Reason for Car Rental'
        : (isBike ? 'Add Reason for Bike Rental' : 'Add Custom Reason');
    final hint = isCar
        ? 'e.g. Free Cancellation, Chauffeur Included'
        : (isBike
            ? 'e.g. Free Extra Helmet, 24x7 Breakdown'
            : 'e.g. Free 1-Year Warranty');

    showDialog(
      context: context,
      builder: (_) => AddWhyChooseDialog(
        title: title,
        hintText: hint,
        controller: _customWhyChooseController,
        onAdd: (text) {
          if (isCar) {
            final list = _carWhyChooseMap.putIfAbsent(
                catId, () => List<String>.from(_defaultCarWhyChoose));
            if (!list.contains(text)) list.add(text);
            final currentList = List<String>.from(
                currentDetails.carWhyChoose.isNotEmpty
                    ? currentDetails.carWhyChoose
                    : currentDetails.whyChoose);
            if (!currentList.contains(text)) currentList.add(text);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(
                      carWhyChoose: currentList, whyChoose: currentList),
                );
          } else if (isBike) {
            final list = _bikeWhyChooseMap.putIfAbsent(
                catId, () => List<String>.from(_defaultBikeWhyChoose));
            if (!list.contains(text)) list.add(text);
            final currentList = List<String>.from(
                currentDetails.bikeWhyChoose.isNotEmpty
                    ? currentDetails.bikeWhyChoose
                    : currentDetails.whyChoose);
            if (!currentList.contains(text)) currentList.add(text);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(bikeWhyChoose: currentList),
                );
          } else {
            final defaultList = ServiceIdentifiers.isRental(catId)
                ? RentalConstants.defaultWhyChoose
                : MarketplaceConstants.defaultWhyChoose;
            final list = _whyChooseMap.putIfAbsent(
                catId, () => List<String>.from(defaultList));
            if (!list.contains(text)) list.add(text);
            final currentList = List<String>.from(currentDetails.whyChoose);
            final customList =
                List<String>.from(currentDetails.customWhyChoose);
            if (!currentList.contains(text)) currentList.add(text);
            if (!customList.contains(text)) customList.add(text);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(
                      whyChoose: currentList, customWhyChoose: customList),
                );
          }
        },
      ),
    );
  }

  void _showAddRentalVehicleDialog(
      String catId, ServiceBusinessDetailsModel currentDetails,
      {required bool isCar}) {
    final categoryList = isCar
        ? _customRentalCarCategoriesMap.putIfAbsent(catId,
            () => List<String>.from(RentalConstants.defaultCarCategories))
        : _customRentalBikeCategoriesMap.putIfAbsent(catId,
            () => List<String>.from(RentalConstants.defaultBikeCategories));
    final fuelList = _customRentalFuelTypesMap.putIfAbsent(
      catId,
      () => List<String>.from(isCar
          ? RentalConstants.defaultFuelTypes
          : const ['Petrol', 'Electric']),
    );

    showDialog(
      context: context,
      builder: (_) => AddRentalVehicleDialog(
        isCar: isCar,
        initialCategories: categoryList,
        initialFuelTypes: fuelList,
        onCategoryAdded: (newCat) {
          if (!categoryList.contains(newCat)) categoryList.add(newCat);
        },
        onFuelTypeAdded: (newFuel) {
          if (!fuelList.contains(newFuel)) fuelList.add(newFuel);
        },
        onAdd: (newVehicle) {
          if (isCar) {
            final updatedList =
                List<RentalVehicleItem>.from(currentDetails.popularCars)
                  ..add(newVehicle);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(popularCars: updatedList),
                );
          } else {
            final updatedList =
                List<RentalVehicleItem>.from(currentDetails.popularBikes)
                  ..add(newVehicle);
            ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  catId,
                  currentDetails.copyWith(popularBikes: updatedList),
                );
          }
        },
      ),
    );
  }

  void _showAddTaxiCarDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    showDialog(
      context: context,
      builder: (_) => AddTaxiCarDialog(
        onAdd: (newTaxi) {
          final updatedList =
              List<TaxiVehicleItem>.from(currentDetails.taxiVehicles)
                ..add(newTaxi);
          ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                catId,
                currentDetails.copyWith(taxiVehicles: updatedList),
              );
        },
      ),
    );
  }

  void _showAddPopularVehicleDialog(
      String catId, ServiceBusinessDetailsModel currentDetails) {
    showDialog(
      context: context,
      builder: (_) => AddPopularVehicleDialog(
        onAdd: (newVehicle) {
          final updatedList = List<MarketplacePopularVehicleItem>.from(
              currentDetails.popularVehicles)
            ..add(newVehicle);
          ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                catId,
                currentDetails.copyWith(popularVehicles: updatedList),
              );
        },
      ),
    );
  }

  Future<void> _showEnableServicePromptDialog(
      BranchModel branch, String categoryId) async {
    final catTitle = _getCategoryTitle(categoryId);
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.toggle_on_outlined,
                    color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Activate $catTitle?',
                  style:
                      AppTextStyles.headingSmall(color: AppColors.textPrimary)
                          .copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
          content: Text(
            '$catTitle is currently disabled for ${branch.displayName}.\n\nWould you like to enable it to provide $catTitle services at this location?',
            style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                .copyWith(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Keep Disabled'),
            ),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(branchesProvider.notifier)
                    .toggleCategory(branch.id, categoryId, true);
                Navigator.of(dialogCtx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Enable Service'),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> _showAddBranchPromptDialog(String categoryId) async {
    final catTitle = _getCategoryTitle(categoryId);
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add_business_outlined,
                    color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Add Another Branch?',
                  style:
                      AppTextStyles.headingSmall(color: AppColors.textPrimary)
                          .copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
          content: Text(
            'Primary branch details for $catTitle have been saved.\n\nIf you have additional branches or locations, you can add them using the "+ Add Branch" button, or continue with your single branch.',
            style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                .copyWith(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Continue'),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Another Branch'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onToggleUsePreviousDetails(
    bool val,
    String activeCatId,
    ServiceBusinessDetailsModel currentDetails,
    ServiceBusinessDetailsModel sourceDetails,
    BusinessDetailsModel sharedDetails,
  ) {
    setState(() {
      _usePreviousServiceDetailsMap[activeCatId] = val;
      final notifier = ref.read(perServiceBusinessDetailsProvider.notifier);

      if (val) {
        final sourceBusinessName = sourceDetails.businessName.isNotEmpty
            ? sourceDetails.businessName
            : sharedDetails.businessName;
        final sourceOwnerName = sourceDetails.ownerName.isNotEmpty
            ? sourceDetails.ownerName
            : sharedDetails.ownerName;
        final sourceWorkingDays = sourceDetails.workingDays.isNotEmpty
            ? sourceDetails.workingDays
            : sharedDetails.workingDays;
        final sourceWorkingHours = sourceDetails.workingHours.isNotEmpty
            ? sourceDetails.workingHours
            : sharedDetails.workingHours;
        final sourceContact = sourceDetails.contactNumber.isNotEmpty
            ? sourceDetails.contactNumber
            : (sharedDetails.contactNumbers.isNotEmpty
                ? sharedDetails.contactNumbers.first
                : '');
        final sourceWhatsapp = sourceDetails.whatsappNumber.isNotEmpty
            ? sourceDetails.whatsappNumber
            : (sharedDetails.whatsappNumbers.isNotEmpty
                ? sharedDetails.whatsappNumbers.first
                : '');
        final sourceEmail = sourceDetails.email.isNotEmpty
            ? sourceDetails.email
            : sharedDetails.email;

        _businessNameController.value = TextEditingValue(
          text: sourceBusinessName,
          selection: TextSelection.collapsed(offset: sourceBusinessName.length),
        );
        _ownerNameController.value = TextEditingValue(
          text: sourceOwnerName,
          selection: TextSelection.collapsed(offset: sourceOwnerName.length),
        );
        _workingDaysController.value = TextEditingValue(
          text: sourceWorkingDays,
          selection: TextSelection.collapsed(offset: sourceWorkingDays.length),
        );
        _workingHoursController.value = TextEditingValue(
          text: sourceWorkingHours,
          selection: TextSelection.collapsed(offset: sourceWorkingHours.length),
        );
        _contactNumberController.value = TextEditingValue(
          text: sourceContact,
          selection: TextSelection.collapsed(offset: sourceContact.length),
        );
        _whatsappNumberController.value = TextEditingValue(
          text: sourceWhatsapp,
          selection: TextSelection.collapsed(offset: sourceWhatsapp.length),
        );
        _emailController.value = TextEditingValue(
          text: sourceEmail,
          selection: TextSelection.collapsed(offset: sourceEmail.length),
        );

        _sameAsContactNumber =
            sourceWhatsapp.isNotEmpty && sourceWhatsapp == sourceContact;

        notifier.updateDetails(
          activeCatId,
          currentDetails.copyWith(
            businessName: sourceBusinessName,
            ownerName: sourceOwnerName,
            workingDays: sourceWorkingDays,
            workingHours: sourceWorkingHours,
            contactNumbers:
                sourceContact.isNotEmpty ? [sourceContact] : const [],
            whatsappNumbers:
                sourceWhatsapp.isNotEmpty ? [sourceWhatsapp] : const [],
            email: sourceEmail,
          ),
          isManuallyEdited: false,
        );
      } else {
        _businessNameController.clear();
        _ownerNameController.clear();
        _workingDaysController.clear();
        _workingHoursController.clear();
        _contactNumberController.clear();
        _whatsappNumberController.clear();
        _emailController.clear();
        _sameAsContactNumber = false;

        notifier.updateDetails(
          activeCatId,
          currentDetails.copyWith(
            businessName: '',
            ownerName: '',
            workingDays: '',
            workingHours: '',
            contactNumbers: const [],
            whatsappNumbers: const [],
            email: '',
          ),
          isManuallyEdited: true,
        );
      }
    });
  }

  void _saveCurrentTabState(String catId, [String? branchId]) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final branches = ref.read(branchesProvider);
    final branchIndex = branches.indexWhere((b) => b.id == bId);
    if (branchIndex == -1) return;
    var currentBranch = branches[branchIndex];
    final bool isCatEnabled = currentBranch.isPrimary ||
        currentBranch.enabledServiceCategoryIds.contains(catId);
    if (!isCatEnabled) {
      ref.read(branchesProvider.notifier).updateBranch(
            currentBranch.copyWith(
              address: _addressController.text.trim().isNotEmpty
                  ? _addressController.text.trim()
                  : currentBranch.address,
              landmark: _landmarkController.text.trim().isNotEmpty
                  ? _landmarkController.text.trim()
                  : currentBranch.landmark,
              contactNumber: _contactNumberController.text.trim().isNotEmpty
                  ? _contactNumberController.text.trim()
                  : currentBranch.contactNumber,
              whatsappNumber: _whatsappNumberController.text.trim().isNotEmpty
                  ? _whatsappNumberController.text.trim()
                  : currentBranch.whatsappNumber,
            ),
          );
      return;
    }

    final notifier = ref.read(perServiceBusinessDetailsProvider.notifier);
    final currentMap = ref.read(perServiceBusinessDetailsProvider);
    final compositeKey = '$bId:$catId';
    final existing = currentMap[compositeKey] ??
        (bId == 'branch_1' && currentMap.containsKey(catId)
            ? currentMap[catId]!
            : notifier.getDetails(catId, _getCategoryTitle(catId),
                branchId: bId));

    final selectedTypes = ref.read(selectedBusinessTypesProvider);
    final activeCategories =
        selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toList();
    final bool isFirstCat =
        activeCategories.isNotEmpty && catId == activeCategories.first;

    if (isFirstCat && currentBranch.isPrimary) {
      ref.read(sharedBusinessDetailsProvider.notifier).updateFromCommonFields(
            businessName: _businessNameController.text.trim(),
            ownerName: _ownerNameController.text.trim(),
            workingDays: _workingDaysController.text.trim().isNotEmpty
                ? _workingDaysController.text.trim()
                : null,
            workingHours: _workingHoursController.text.trim().isNotEmpty
                ? _workingHoursController.text.trim()
                : null,
            contactNumber: _contactNumberController.text.trim(),
            whatsappNumber: _whatsappNumberController.text.trim(),
            email: _emailController.text.trim(),
          );
    }

    final years = int.tryParse(_yearsOfExperienceController.text.trim());
    final customers = int.tryParse(_customersServedController.text.trim());
    final jobs = int.tryParse(_jobsCompletedController.text.trim());
    final totalEvSlots = int.tryParse(_totalEvSlotsController.text.trim());
    final availableEvSlots =
        int.tryParse(_availableEvSlotsController.text.trim());
    final totalSlots = int.tryParse(_totalSlotsController.text.trim());
    final availableParkingSlots =
        int.tryParse(_availableSlotsController.text.trim());

    final primaryAddr = _addressController.text.trim();
    final primaryLandmark = _landmarkController.text.trim();
    final effectiveLat = existing.latitude ?? currentBranch.latitude;
    final effectiveLng = existing.longitude ?? currentBranch.longitude;

    List<LocationItemModel> updatedLocations;
    if (existing.locations.isEmpty) {
      if (primaryAddr.isNotEmpty || primaryLandmark.isNotEmpty) {
        updatedLocations = [
          LocationItemModel(
            id: currentBranch.id.isNotEmpty ? currentBranch.id : 'loc_1',
            name: currentBranch.name.isNotEmpty
                ? currentBranch.name
                : 'Primary Location',
            address: primaryAddr,
            landmark: primaryLandmark,
            serviceArea: ServiceIdentifiers.requiresServiceArea(catId)
                ? existing.serviceArea
                : '',
            contactNumber: _contactNumberController.text.trim(),
            whatsappNumber: _whatsappNumberController.text.trim(),
            isPrimary: true,
            latitude: effectiveLat,
            longitude: effectiveLng,
          ),
        ];
      } else {
        updatedLocations = const [];
      }
    } else {
      updatedLocations = existing.locations.map((loc) {
        if (loc.isPrimary ||
            loc == existing.locations.first ||
            loc.id == currentBranch.id ||
            loc.name == currentBranch.name) {
          return loc.copyWith(
            address: primaryAddr.isNotEmpty ? primaryAddr : loc.address,
            landmark:
                primaryLandmark.isNotEmpty ? primaryLandmark : loc.landmark,
            serviceArea: ServiceIdentifiers.requiresServiceArea(catId)
                ? existing.serviceArea
                : '',
            contactNumber: _contactNumberController.text.trim().isNotEmpty
                ? _contactNumberController.text.trim()
                : loc.contactNumber,
            whatsappNumber: _whatsappNumberController.text.trim().isNotEmpty
                ? _whatsappNumberController.text.trim()
                : loc.whatsappNumber,
            isPrimary: true,
            latitude: effectiveLat ?? loc.latitude,
            longitude: effectiveLng ?? loc.longitude,
          );
        }
        return loc;
      }).toList();
      if (primaryAddr.isNotEmpty) {
        updatedLocations = updatedLocations
            .where((loc) =>
                loc.address.trim().isNotEmpty ||
                loc.isPrimary ||
                loc == updatedLocations.first)
            .toList();
      }
    }

    notifier.updateDetails(
      catId,
      existing.copyWith(
        businessName: _businessNameController.text.trim(),
        ownerName: _ownerNameController.text.trim(),
        address: primaryAddr,
        landmark: primaryLandmark,
        latitude: effectiveLat,
        longitude: effectiveLng,
        locations: updatedLocations,
        email: _emailController.text.trim(),
        contactNumber: _contactNumberController.text.trim(),
        whatsappNumber: _whatsappNumberController.text.trim(),
        workingDays: _workingDaysController.text.trim().isNotEmpty
            ? _workingDaysController.text.trim()
            : existing.workingDays,
        workingHours: _workingHoursController.text.trim().isNotEmpty
            ? _workingHoursController.text.trim()
            : existing.workingHours,
        about: _aboutController.text.trim(),
        yearsOfExperience: years,
        customersServed: customers,
        jobsCompleted: jobs,
        totalEvSlots: totalEvSlots,
        availableEvSlots: availableEvSlots,
        totalSlots: totalSlots,
        availableSlots: availableParkingSlots,
      ),
      branchId: bId,
    );

    // Keep branch in branchesProvider synchronized with entered values
    ref.read(branchesProvider.notifier).updateBranch(
          currentBranch.copyWith(
            address:
                primaryAddr.isNotEmpty ? primaryAddr : currentBranch.address,
            landmark: primaryLandmark.isNotEmpty
                ? primaryLandmark
                : currentBranch.landmark,
            latitude: effectiveLat ?? currentBranch.latitude,
            longitude: effectiveLng ?? currentBranch.longitude,
            contactNumber: _contactNumberController.text.trim().isNotEmpty
                ? _contactNumberController.text.trim()
                : currentBranch.contactNumber,
            whatsappNumber: _whatsappNumberController.text.trim().isNotEmpty
                ? _whatsappNumberController.text.trim()
                : currentBranch.whatsappNumber,
            workingDays: _workingDaysController.text.trim().isNotEmpty
                ? _workingDaysController.text.trim()
                : currentBranch.workingDays,
            workingHours: _workingHoursController.text.trim().isNotEmpty
                ? _workingHoursController.text.trim()
                : currentBranch.workingHours,
          ),
        );
  }

  String? _validateServiceDetails(
    String catId,
    ServiceBusinessDetailsModel details,
    String title, {
    BranchModel? branch,
  }) {
    if (details.businessName.trim().isEmpty) {
      return 'Please enter business name for $title';
    }
    if (details.address.trim().isEmpty) {
      return 'Please enter primary address & location for $title';
    }
    // Map coordinates are optional for business location
    // (Address text is the required field)
    for (final loc in details.locations) {
      if ((loc.isPrimary ||
              loc == details.locations.first ||
              loc.id == branch?.id ||
              loc.name == branch?.name) &&
          details.address.trim().isNotEmpty) {
        continue;
      }
      if (loc.address.trim().isEmpty) {
        return 'Please enter address for ${loc.name} in $title';
      }
    }
    if (details.contactNumber.trim().isEmpty) {
      return 'Please enter contact number for $title';
    }
    if (details.contactNumber.trim().length < 10) {
      return 'Please enter a valid 10-digit contact number for $title';
    }
    if (details.whatsappNumber.trim().isEmpty) {
      return 'Please enter WhatsApp number for $title';
    }
    if (details.whatsappNumber.trim().length < 10) {
      return 'Please enter a valid 10-digit WhatsApp number for $title';
    }

    // Service Area Radius (Required only for services that support service area)
    if (ServiceIdentifiers.requiresServiceArea(catId)) {
      if (details.serviceArea.trim().isEmpty) {
        return 'Please select a service radius for $title';
      }
    }

    // Supported Vehicle Types (workshop, towing, vehicle_detailing, driver, doorstep, parking, service_station, accessories, vehicle_care, vehicle_scrap)
    if (_hasSupportedVehicleTypes(catId)) {
      if (details.supportedVehicleTypes.isEmpty) {
        return ServiceIdentifiers.isVehicleScrap(catId)
            ? 'Please select at least one vehicle category for $title'
            : 'Please select at least one vehicle type serviced for $title';
      }
    }

    // Brands Supported (required in all services where brands are asked, optional for parking)
    if (_shouldShowBrands(catId) && !ServiceIdentifiers.isParking(catId)) {
      if (details.brands.isEmpty) {
        return 'Please select or add at least one supported brand for $title';
      }
    }

    // Supported Tyre Brands (if tyre repair)
    if (_hasTyreBrands(catId)) {
      if (details.supportedTyreBrands.isEmpty) {
        return 'Please select or add at least one tyre brand for $title';
      }
    }

    // Years of Experience (required wherever it is asked)
    if (_hasYearsOfExperience(catId)) {
      if (details.yearsOfExperience == null ||
          details.yearsOfExperience! <= 0) {
        return 'Please enter years of experience for $title';
      }
    }

    // EV Charging
    if (_isEvCharging(catId)) {
      if (details.totalEvSlots == null || details.totalEvSlots! <= 0) {
        return 'Please enter total EV slots for $title';
      }
      if (details.amenities.isEmpty) {
        return 'Please select at least one amenity for $title';
      }
      if (details.stationHighlights.isEmpty) {
        return 'Please select at least one station highlight for $title';
      }
    }

    // Towing
    if (_isTowing(catId)) {
      if (details.paymentMethods.isEmpty) {
        return 'Please select at least one payment method for $title';
      }
    }

    // Vehicle Detailing
    if (_isVehicleDetailing(catId)) {
      if (details.languages.isEmpty) {
        return 'Please select at least one language for $title';
      }
    }

    // Marketplace
    if (_isMarketplace(catId)) {
      if (details.languages.isEmpty) {
        return 'Please select at least one language for $title';
      }
      if (details.popularVehicles.isEmpty) {
        return 'Please add at least one popular vehicle for $title';
      }
      if (details.availableVehicleTypes.isEmpty) {
        return 'Please select at least one available vehicle type for $title';
      }
      if (details.whyChoose.isEmpty) {
        return 'Please select at least one \'Why Choose\' option for $title';
      }
    }

    // Rental
    if (_isRental(catId)) {
      if (details.languages.isEmpty) {
        return 'Please select at least one language for $title';
      }
      // Car Rental Requirements
      if (details.availableCarTypes.isEmpty) {
        return 'Please select at least one car type for $title';
      }
      if (details.popularCars.isEmpty) {
        return 'Please add at least one rental car for $title';
      }
      if (details.carWhyChoose.isEmpty && details.whyChoose.isEmpty) {
        return 'Please select at least one \'Why Choose Us\' option for Car Rental in $title';
      }
      // Bike Rental Requirements
      if (details.availableBikeTypes.isEmpty) {
        return 'Please select at least one bike type for $title';
      }
      if (details.popularBikes.isEmpty) {
        return 'Please add at least one rental bike for $title';
      }
      if (details.bikeWhyChoose.isEmpty) {
        return 'Please select at least one \'Why Choose Us\' option for Bike Rental in $title';
      }
    }

    // Fuel Station
    if (_isFuel(catId)) {
      if (details.availableFuelTypes.isEmpty) {
        return 'Please select at least one available fuel type for $title';
      }
      if (details.amenities.isEmpty) {
        return 'Please select at least one amenity for $title';
      }
      if (details.stationHighlights.isEmpty) {
        return 'Please select at least one station highlight for $title';
      }
    }

    // Parking Area
    if (_isParking(catId)) {
      if (details.totalSlots == null || details.totalSlots! <= 0) {
        return 'Please enter total parking slots for $title';
      }
    }

    // Vehicle Scrap
    if (_isVehicleScrap(catId)) {
      if (details.paymentMethods.isEmpty) {
        return 'Please select at least one payment method for $title';
      }
    }

    // Taxi Service
    if (_isTaxi(catId)) {
      if (details.availableVehicleTypes.isEmpty) {
        return 'Please select at least one vehicle type for $title';
      }
      if (details.taxiVehicles.isEmpty) {
        return 'Please add at least one car to your fleet for $title';
      }
    }

    return null;
  }

  List<BranchModel> _getBranchesForService(
      List<BranchModel> allBranches, String serviceId) {
    final norm = ServiceIdentifiers.normalize(serviceId);
    final offering = allBranches.where((b) {
      if (b.enabledServiceCategoryIds.contains(serviceId)) return true;
      if (b.enabledServiceCategoryIds
          .map((c) => ServiceIdentifiers.normalize(c))
          .contains(norm)) return true;
      return false;
    }).toList();
    if (offering.isEmpty && allBranches.isNotEmpty) {
      return [
        allBranches.firstWhere((b) => b.isPrimary,
            orElse: () => allBranches.first)
      ];
    }
    final primaryIndex = offering.indexWhere((b) => b.isPrimary);
    if (primaryIndex > 0) {
      final primary = offering.removeAt(primaryIndex);
      offering.insert(0, primary);
    }
    return offering;
  }

  void _onBackPressed(List<String> activeCategories) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isFromProfile = (args is Map && args['fromProfile'] == true);
    if (isFromProfile) {
      Navigator.of(context).pop();
      return;
    }

    final activeCatId = ref.read(activeServiceTabProvider);
    final activeBranchId = ref.read(activeBranchTabProvider);
    _saveCurrentTabState(activeCatId, activeBranchId);

    final allBranches = ref.read(branchesProvider);
    final currentBranchIndexInAll =
        allBranches.indexWhere((b) => b.id == activeBranchId);

    // 1. If previous branch exists in all branches:
    if (currentBranchIndexInAll > 0) {
      final prevBranch = allBranches[currentBranchIndexInAll - 1];
      ref.read(activeBranchTabProvider.notifier).state = prevBranch.id;
      _scrollToTop();
      return;
    }

    // 2. Otherwise, find previous selected service
    final currentCatIndex = activeCategories.indexOf(activeCatId);
    if (currentCatIndex > 0) {
      final prevCatId = activeCategories[currentCatIndex - 1];
      final targetBranchId =
          allBranches.isNotEmpty ? allBranches.last.id : 'branch_1';
      ref.read(activeServiceTabProvider.notifier).state = prevCatId;
      ref.read(activeBranchTabProvider.notifier).state = targetBranchId;
      _scrollToTop();
      return;
    }

    // 3. At start of flow, pop back
    Navigator.of(context).pop();
  }

  Future<bool> _submitCategoryBusinessDetails(
    BuildContext context,
    String catId,
    BranchModel currentBranch,
    ServiceBusinessDetailsModel details,
  ) async {
    bool success = false;
    String message = '';
    String? responseBranchId;

    try {
      switch (catId) {
        case ServiceIdentifiers.workshop:
          final payload =
              WorkshopBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(workshopRepositoryProvider)
              .saveWorkshopDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.fuel:
          final payload = FuelBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res =
              await ref.read(fuelRepositoryProvider).saveFuelDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.taxiService:
        case ServiceIdentifiers.aliasCallTaxi:
        case ServiceIdentifiers.aliasTaxi:
          final payload = TaxiBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res =
              await ref.read(taxiRepositoryProvider).saveTaxiDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.doorstepService:
          final payload =
              DoorstepBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(doorstepRepositoryProvider)
              .saveDoorstepDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.towing:
          final payload = TowingBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(towingRepositoryProvider)
              .saveTowingDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.accessories:
          final payload =
              AccessoriesBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(accessoriesRepositoryProvider)
              .saveAccessoriesDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.serviceStation:
          final payload =
              ServiceStationBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(serviceStationRepositoryProvider)
              .saveServiceStationDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.pollutionCheck:
          final payload =
              PollutionCheckBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(pollutionCheckRepositoryProvider)
              .savePollutionCheckDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.marketplace:
        case ServiceIdentifiers.aliasMarketingPlace:
        case ServiceIdentifiers.aliasMarketplace:
          final payload =
              MarketplaceBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(marketplaceRepositoryProvider)
              .saveMarketplaceDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.vehicleScrap:
        case ServiceIdentifiers.aliasScrap:
          final payload =
              VehicleScrapBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(vehicleScrapRepositoryProvider)
              .saveVehicleScrapDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.ambulance:
          final payload =
              AmbulanceBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(ambulanceRepositoryProvider)
              .saveAmbulanceDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.rental:
        case ServiceIdentifiers.aliasRentals:
          final payload = RentalBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(rentalRepositoryProvider)
              .saveRentalDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.tyreRepair:
        case ServiceIdentifiers.aliasTyre:
          final payload =
              TyreRepairBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(tyreRepairRepositoryProvider)
              .saveTyreRepairDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.vehicleCare:
          final payload =
              VehicleCareBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(vehicleCareRepositoryProvider)
              .saveVehicleCareDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.vehicleDetailing:
        case ServiceIdentifiers.aliasDetailing:
          final payload =
              VehicleDetailingBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(vehicleDetailingRepositoryProvider)
              .saveVehicleDetailingDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        case ServiceIdentifiers.parking:
          final payload =
              ParkingBusinessDetailsModel.fromServiceBusinessDetails(
            branchId: currentBranch.id,
            details: details,
            branch: currentBranch,
          );
          final res = await ref
              .read(parkingRepositoryProvider)
              .saveParkingDetails(payload);
          success = res.success;
          message = res.message;
          responseBranchId = res.data?.branchId;
          break;
        default:
          success = true;
          break;
      }
    } catch (e) {
      success = false;
      message = 'Failed to save $catId details: $e';
    }

    if (!success) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                message.isNotEmpty ? message : 'Failed to save $catId details'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return false;
    }

    // Branch ID migration if backend generated or confirmed a branch id
    if (responseBranchId != null &&
        responseBranchId.isNotEmpty &&
        responseBranchId != currentBranch.id) {
      // Guard against backend echoing primary branch_1 for secondary branch
      if (currentBranch.isPrimary ||
          (responseBranchId != 'branch_1' &&
              !responseBranchId.endsWith('_1'))) {
        ref.read(branchesProvider.notifier).updateBranch(
              currentBranch.copyWith(id: responseBranchId),
            );
        ref.read(perServiceBusinessDetailsProvider.notifier).migrateBranchId(
              currentBranch.id,
              responseBranchId,
            );
        ref.read(completedBranchServicesProvider.notifier).migrateBranchId(
              currentBranch.id,
              responseBranchId,
            );
        if (ref.read(activeBranchTabProvider) == currentBranch.id) {
          ref.read(activeBranchTabProvider.notifier).state = responseBranchId;
        }
      }
    }

    final confirmedBranchId = (responseBranchId != null &&
            responseBranchId.isNotEmpty &&
            (currentBranch.isPrimary ||
                (responseBranchId != 'branch_1' &&
                    !responseBranchId.endsWith('_1'))))
        ? responseBranchId
        : currentBranch.id;
    ref.read(completedBranchServicesProvider.notifier).markCompleted(
          confirmedBranchId,
          catId,
        );
    ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
          catId,
          details,
          branchId: confirmedBranchId,
        );
    ref.read(branchesProvider.notifier).toggleCategory(
          confirmedBranchId,
          catId,
          true,
        );

    return true;
  }

  Future<void> _onContinuePressed(List<String> activeCategories) async {
    if (_isSubmitting) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final activeCat = ref.read(activeServiceTabProvider);
    final activeBranchId = ref.read(activeBranchTabProvider);
    _saveCurrentTabState(activeCat, activeBranchId);

    final branches = ref.read(branchesProvider);
    final map = ref.read(perServiceBusinessDetailsProvider);
    final notifier = ref.read(perServiceBusinessDetailsProvider.notifier);

    // 1. Never silently fall back to branches.first
    final branchIndex = branches.indexWhere((b) => b.id == activeBranchId);
    if (branchIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Selected branch not found. Please select a valid branch.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    var currentBranch = branches[branchIndex];
    final bool isCategoryEnabled =
        currentBranch.enabledServiceCategoryIds.contains(activeCat);

    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isFromProfile = (args is Map && args['fromProfile'] == true);

    // Sequential Check: Verify that all preceding branches offering this category were submitted
    if (!isFromProfile) {
      final completedSet = ref.read(completedBranchServicesProvider);
      final currentIdxInAll =
          branches.indexWhere((b) => b.id == currentBranch.id);

      if (currentIdxInAll > 0) {
        for (int i = 0; i < currentIdxInAll; i++) {
          final prevBranch = branches[i];
          final bool prevOffersCat = prevBranch.isPrimary ||
              prevBranch.enabledServiceCategoryIds.contains(activeCat);
          if (prevOffersCat) {
            final prevKey = '${prevBranch.id}:$activeCat';
            final prevKeyNorm =
                '${prevBranch.id}:${ServiceIdentifiers.normalize(activeCat)}';
            if (!completedSet.contains(prevKey) &&
                !completedSet.contains(prevKeyNorm)) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Please submit details for ${prevBranch.displayName} in ${_getCategoryTitle(activeCat)} by clicking Continue first.',
                  ),
                  backgroundColor: AppColors.warning,
                ),
              );
              ref.read(activeBranchTabProvider.notifier).state = prevBranch.id;
              _scrollToTop();
              return;
            }
          }
        }
      }
    }

    final bool isAlreadyAddedOnBranch =
        _isServiceAlreadyAdded(currentBranch.id, activeCat);

    // 2. Validate and submit current branch category ONLY IF enabled and not already registered
    if (!isAlreadyAddedOnBranch && isCategoryEnabled) {
      if (currentBranch.name.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Branch requires a valid name'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final enteredAddr = _addressController.text.trim();
      final effectiveBranchAddr = currentBranch.address.trim().isNotEmpty
          ? currentBranch.address.trim()
          : (enteredAddr.isNotEmpty
              ? enteredAddr
              : (map['${currentBranch.id}:$activeCat']?.address.trim() ?? ''));
      if (effectiveBranchAddr.isNotEmpty &&
          currentBranch.address.trim().isEmpty) {
        currentBranch = currentBranch.copyWith(address: effectiveBranchAddr);
        ref.read(branchesProvider.notifier).updateBranch(currentBranch);
      }

      if (effectiveBranchAddr.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter an address for ${currentBranch.name}'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // If branch is an unconfirmed draft, create it on backend before proceeding
      if (currentBranch.isDraft) {
        setState(() => _isSubmitting = true);
        try {
          final createRes = await ref
              .read(branchesProvider.notifier)
              .createBranchOnServer(currentBranch);
          if (!createRes.success || createRes.branch == null) {
            final err = createRes.message.isNotEmpty
                ? createRes.message
                : 'Failed to create branch on server. Please try again.';
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err),
                  backgroundColor: AppColors.error,
                ),
              );
            }
            return;
          }
          currentBranch = createRes.branch!;
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error creating branch on server: $e'),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        } finally {
          if (mounted) setState(() => _isSubmitting = false);
        }
      }

      // If primary branch still has fallback 'branch_1', attempt to sync server branch ID
      if (currentBranch.isPrimary && currentBranch.id == 'branch_1') {
        try {
          final serverBranches =
              await ref.read(branchRepositoryProvider).getBranches();
          if (serverBranches.isNotEmpty) {
            ref
                .read(branchesProvider.notifier)
                .syncServerBranches(serverBranches);
            final updatedBranches = ref.read(branchesProvider);
            final primary = updatedBranches.firstWhere((b) => b.isPrimary,
                orElse: () => serverBranches.first);
            currentBranch = primary;
          }
        } catch (e) {
          debugPrint(
              '⚠️ [BusinessDetails] Syncing primary branch before submit: $e');
        }
      }

      if (!mounted) return;

      // Pre-submission verification: Ensure branch is server-confirmed
      if (!currentBranch.isServerConfirmed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Branch "${currentBranch.name}" is not confirmed on the server. Please check your connection and retry.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      double? branchLat = currentBranch.latitude;
      double? branchLng = currentBranch.longitude;
      if (branchLat == null || branchLng == null) {
        for (final catId in currentBranch.enabledServiceCategoryIds) {
          final sDetails = map['${currentBranch.id}:$catId'] ??
              (currentBranch.isPrimary ? map[catId] : null);
          if (sDetails?.latitude != null && sDetails?.longitude != null) {
            branchLat = sDetails!.latitude;
            branchLng = sDetails.longitude;
            ref.read(branchesProvider.notifier).updateBranch(
                  currentBranch.copyWith(
                      latitude: branchLat, longitude: branchLng),
                );
            break;
          }
        }
      }

      final activeBranchCategories = currentBranch.enabledServiceCategoryIds
          .where((cat) => activeCategories.contains(cat))
          .toList();
      if (activeBranchCategories.isEmpty && currentBranch.isPrimary) {
        ref
            .read(branchesProvider.notifier)
            .reconcileWithCategories(activeCategories.toSet());
        currentBranch = ref.read(branchesProvider).firstWhere(
            (b) => b.id == currentBranch.id,
            orElse: () => currentBranch);
      }

      final bKey = '${currentBranch.id}:$activeCat';
      final details = map[bKey] ??
          (currentBranch.isPrimary && map.containsKey(activeCat)
              ? map[activeCat]!
              : notifier.getDetails(activeCat, _getCategoryTitle(activeCat),
                  branchId: currentBranch.id));
      final title = _getCategoryTitle(activeCat);
      final effectiveDetails = details.latitude == null
          ? details.copyWith(latitude: branchLat, longitude: branchLng)
          : details;
      final error = _validateServiceDetails(
          activeCat, effectiveDetails, '${currentBranch.name} - $title',
          branch: currentBranch);
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      debugPrint(
          '📋 [ServiceEditDiagnostic] Stage 1 - Form values for category=$activeCat, branch=${currentBranch.id}: totalSlots=${effectiveDetails.totalSlots}, availableSlots=${effectiveDetails.availableSlots}, vehicles=${effectiveDetails.supportedVehicleTypes}, brands=${effectiveDetails.brands}, amenities=${effectiveDetails.amenities}, highlights=${effectiveDetails.stationHighlights}');

      final args = ModalRoute.of(context)?.settings.arguments;
      final bool isFromProfile = (args is Map && args['fromProfile'] == true);
      if (isFromProfile) {
        setState(() => _isSubmitting = true);
        try {
          await _saveFromProfile(
            catId: activeCat,
            currentBranch: currentBranch,
            effectiveDetails: effectiveDetails,
          );
        } finally {
          if (mounted) setState(() => _isSubmitting = false);
        }
        return;
      }

      setState(() => _isSubmitting = true);
      try {
        final ok = await _submitCategoryBusinessDetails(
          context,
          activeCat,
          currentBranch,
          effectiveDetails,
        );
        if (!ok || !mounted) return;
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
    }

    if (!mounted) return;

    if (isFromProfile) {
      return;
    }

    // 3. Move to the next branch
    final latestBranches = ref.read(branchesProvider);
    final currentBranchIdxInAll =
        latestBranches.indexWhere((b) => b.id == currentBranch.id);

    if (currentBranchIdxInAll != -1 &&
        currentBranchIdxInAll + 1 < latestBranches.length) {
      final nextBranch = latestBranches[currentBranchIdxInAll + 1];
      ref.read(activeBranchTabProvider.notifier).state = nextBranch.id;
      _scrollToTop();

      final bool isAutomatedTest = WidgetsBinding.instance.runtimeType
          .toString()
          .contains('AutomatedTestWidgetsFlutterBinding');
      if (!isAutomatedTest || ref.read(showBranchDialogsInTestProvider)) {
        if (!nextBranch.enabledServiceCategoryIds.contains(activeCat)) {
          _showEnableServicePromptDialog(nextBranch, activeCat);
        }
      }
      return;
    }

    // Dialogue box informing the user they can add another branch using the Add Branch button
    if (currentBranch.isPrimary &&
        latestBranches.length == 1 &&
        !isFromProfile) {
      final bool isAutomatedTest = WidgetsBinding.instance.runtimeType
          .toString()
          .contains('AutomatedTestWidgetsFlutterBinding');
      if (!isAutomatedTest || ref.read(showBranchDialogsInTestProvider)) {
        final shouldAdd = await _showAddBranchPromptDialog(activeCat);
        if (shouldAdd == true) {
          final newBranch = ref.read(branchesProvider.notifier).addBranch();
          ref
              .read(branchesProvider.notifier)
              .toggleCategory(newBranch.id, activeCat, true);
          ref.read(activeBranchTabProvider.notifier).state = newBranch.id;
          _scrollToTop();
          if (mounted) {
            _showEnableServicePromptDialog(newBranch, activeCat);
          }
          return;
        }
      }
    }

    // When advancing past the last branch of this category, ensure all applicable branches were submitted
    if (!isFromProfile) {
      final completedSet = ref.read(completedBranchServicesProvider);
      final applicableBranchesForCat =
          _getBranchesForService(latestBranches, activeCat);
      for (final b in applicableBranchesForCat) {
        final key = '${b.id}:$activeCat';
        final keyNorm = '${b.id}:${ServiceIdentifiers.normalize(activeCat)}';
        if (!completedSet.contains(key) && !completedSet.contains(keyNorm)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please submit details for ${b.displayName} in ${_getCategoryTitle(activeCat)} by clicking Continue first.',
              ),
              backgroundColor: AppColors.warning,
            ),
          );
          ref.read(activeBranchTabProvider.notifier).state = b.id;
          _scrollToTop();
          return;
        }
      }
    }

    // 4. Move to the next selected service
    final currentCatIndex = activeCategories.indexOf(activeCat);
    if (currentCatIndex != -1 &&
        currentCatIndex + 1 < activeCategories.length) {
      final nextCatId = activeCategories[currentCatIndex + 1];
      final nextCatBranches = _getBranchesForService(latestBranches, nextCatId);
      final targetBranchId = nextCatBranches.isNotEmpty
          ? nextCatBranches.first.id
          : latestBranches
              .firstWhere((b) => b.isPrimary,
                  orElse: () => latestBranches.first)
              .id;
      ref.read(activeServiceTabProvider.notifier).state = nextCatId;
      ref.read(activeBranchTabProvider.notifier).state = targetBranchId;
      _scrollToTop();
      return;
    }

    // 5. Finish the flow: If all branches across all selected services have been traversed,
    // validate all branches and services to ensure nothing was skipped or left incomplete.
    final canonicalPrimary = latestBranches.firstWhere((b) => b.isPrimary,
        orElse: () => latestBranches.first);
    for (final branch in latestBranches) {
      final bool isPrimaryBranch = (branch.id == canonicalPrimary.id);
      final activeBranchCategories = branch.enabledServiceCategoryIds
          .where((cat) => activeCategories.contains(cat))
          .toList();

      String branchAddr = branch.address.trim();
      if (branchAddr.isEmpty) {
        if (branch.id == activeBranchId &&
            _addressController.text.trim().isNotEmpty) {
          branchAddr = _addressController.text.trim();
        } else {
          for (final catId in branch.enabledServiceCategoryIds) {
            final sDetails = map['${branch.id}:$catId'] ??
                (branch.isPrimary ? map[catId] : null);
            if (sDetails != null && sDetails.address.trim().isNotEmpty) {
              branchAddr = sDetails.address.trim();
              break;
            }
          }
        }
        if (branchAddr.isNotEmpty) {
          ref.read(branchesProvider.notifier).updateBranch(
                branch.copyWith(address: branchAddr),
              );
        }
      }

      if (isPrimaryBranch) {
        if (branch.name.trim().isEmpty) {
          ref.read(activeBranchTabProvider.notifier).state = branch.id;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Branch requires a valid name'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        if (branchAddr.isEmpty) {
          ref.read(activeBranchTabProvider.notifier).state = branch.id;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter an address for ${branch.name}'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        if (activeBranchCategories.isEmpty) {
          ref
              .read(branchesProvider.notifier)
              .reconcileWithCategories(activeCategories.toSet());
          activeBranchCategories.addAll(activeCategories);
        }
      } else {
        // Secondary branch with services turned off: skip all service validations for this branch
        if (activeBranchCategories.isEmpty) {
          continue;
        }
        if (branch.name.trim().isEmpty) {
          ref.read(activeBranchTabProvider.notifier).state = branch.id;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Branch requires a valid name'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        if (branchAddr.isEmpty) {
          ref.read(activeBranchTabProvider.notifier).state = branch.id;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter an address for ${branch.name}'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }

      double? branchLat = branch.latitude;
      double? branchLng = branch.longitude;
      if (branchLat == null || branchLng == null) {
        for (final catId in branch.enabledServiceCategoryIds) {
          final sDetails = map['${branch.id}:$catId'] ??
              (branch.isPrimary ? map[catId] : null);
          if (sDetails?.latitude != null && sDetails?.longitude != null) {
            branchLat = sDetails!.latitude;
            branchLng = sDetails.longitude;
            ref.read(branchesProvider.notifier).updateBranch(
                  branch.copyWith(latitude: branchLat, longitude: branchLng),
                );
            break;
          }
        }
      }

      for (final catId in activeBranchCategories) {
        final bKey = '${branch.id}:$catId';
        final details = map[bKey] ??
            (branch.isPrimary && map.containsKey(catId)
                ? map[catId]!
                : notifier.getDetails(catId, _getCategoryTitle(catId),
                    branchId: branch.id));
        final title = _getCategoryTitle(catId);
        final effectiveDetails = details.latitude == null
            ? details.copyWith(latitude: branchLat, longitude: branchLng)
            : details;
        final error = _validateServiceDetails(
            catId, effectiveDetails, '${branch.name} - $title',
            branch: branch);
        if (error != null) {
          ref.read(activeBranchTabProvider.notifier).state = branch.id;
          ref.read(activeServiceTabProvider.notifier).state = catId;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }
    }

    if (isFromProfile) {
      await _saveFromProfile();
      return;
    }

    // Final verification across ALL active categories and their applicable branches
    if (!isFromProfile) {
      final completedSet = ref.read(completedBranchServicesProvider);
      for (final catId in activeCategories) {
        final catBranches = _getBranchesForService(latestBranches, catId);
        for (final b in catBranches) {
          final key = '${b.id}:$catId';
          final keyNorm = '${b.id}:${ServiceIdentifiers.normalize(catId)}';
          if (!completedSet.contains(key) && !completedSet.contains(keyNorm)) {
            ref.read(activeServiceTabProvider.notifier).state = catId;
            ref.read(activeBranchTabProvider.notifier).state = b.id;
            _scrollToTop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Please submit details for ${b.displayName} in ${_getCategoryTitle(catId)} by clicking Continue first.',
                ),
                backgroundColor: AppColors.warning,
              ),
            );
            return;
          }
        }
      }
    }

    if (activeCategories.isNotEmpty) {
      ref.read(activeServiceTabProvider.notifier).state =
          activeCategories.first;
    }
    final currentArgs = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew =
        (currentArgs is Map && currentArgs['isAddNewService'] == true);
    final String? initialCat =
        (currentArgs is Map && currentArgs['initialServiceCategory'] is String)
            ? currentArgs['initialServiceCategory'] as String
            : null;

    Navigator.of(context).pushNamed(
      AppRouter.servicesPhotos,
      arguments: <String, dynamic>{
        'isAddNewService': isAddNew,
        'initialServiceCategory': initialCat ??
            (activeCategories.isNotEmpty ? activeCategories.first : null),
        'selectedServiceCategories': activeCategories,
        'initialBranchId': ref.read(activeBranchTabProvider),
      },
    );
  }

  Future<void> _saveFromProfile({
    String? catId,
    BranchModel? currentBranch,
    ServiceBusinessDetailsModel? effectiveDetails,
  }) async {
    try {
      final activeBranch = currentBranch ??
          ref.read(branchesProvider).firstWhere(
                (b) => b.id == ref.read(activeBranchTabProvider),
                orElse: () => ref.read(branchesProvider).first,
              );
      final activeCat = catId ?? ref.read(activeServiceTabProvider) ?? '';

      if (effectiveDetails != null && activeCat.isNotEmpty) {
        // 1. Submit category-specific business details to its dedicated API
        final ok = await _submitCategoryBusinessDetails(
          context,
          activeCat,
          activeBranch,
          effectiveDetails,
        );
        if (!ok) return;

        // 2. Synchronize local Riverpod state immediately
        ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
              activeCat,
              effectiveDetails,
              branchId: activeBranch.id,
            );
      }

      // 3. Update top-level onboarding complete via PATCH
      final updateResponse = await ref
          .read(onboardingUpdateProvider.notifier)
          .updateOnboardingComplete(
            method: 'PATCH',
            branchId: activeBranch.id,
          );

      if (mounted) {
        // 4. Invalidate providers so screens refresh fresh data
        ref.invalidate(onboardingCompleteDetailsProvider);
        ref.invalidate(dashboardResponseProvider);
        ref.invalidate(branchDetailsProvider(activeBranch.id));
        ref.invalidate(branchServicesPhotosProvider(activeBranch.id));
        final args = ServiceDetailsArgs(
          serviceId: activeCat,
          categoryId: activeCat,
          branchId: activeBranch.id,
        );
        ref.invalidate(serviceDetailsProvider(args));
        ref.invalidate(
            categoryBusinessDetailsProvider(CategoryBusinessDetailsArgs(
          categoryId: activeCat,
          branchId: activeBranch.id,
        )));

        if (updateResponse.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Business details updated successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(updateResponse.message.isNotEmpty
                  ? updateResponse.message
                  : 'Failed to update business details.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update business details: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Set<String>>(selectedBusinessTypesProvider, (prev, next) {
      _lastCatId = '';
      _lastBranchId = '';
    });

    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew = (args is Map && args['isAddNewService'] == true);
    final String? initialCat =
        (args is Map && args['initialServiceCategory'] is String)
            ? args['initialServiceCategory'] as String
            : null;

    final Set<String> selectedTypes;
    if (args is Map && args['selectedServiceCategories'] is List) {
      final list = (args['selectedServiceCategories'] as List)
          .map((e) => ServiceIdentifiers.normalize(e.toString()))
          .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
          .toSet();
      if (list.isNotEmpty) {
        selectedTypes = list;
      } else {
        selectedTypes =
            Set<String>.from(ref.watch(selectedBusinessTypesProvider));
      }
    } else {
      selectedTypes =
          Set<String>.from(ref.watch(selectedBusinessTypesProvider));
    }
    if (selectedTypes.isEmpty && initialCat != null && initialCat.isNotEmpty) {
      selectedTypes.add(ServiceIdentifiers.normalize(initialCat));
    }

    // Exclude services that are pre-filled and awaiting admin approval or already active
    final existingSubmitted = _getExistingSubmittedTypes();
    final activeCategories = selectedTypes
        .where((b) => !ServiceIdentifiers.isMechanic(b) && b != 'driver')
        .map((b) => ServiceIdentifiers.normalize(b))
        .where((b) => b.isNotEmpty)
        .where((b) {
      if (isAddNew || existingSubmitted.isNotEmpty) {
        final unsubmitted = ref.watch(unsubmittedCategoriesProvider);
        if (unsubmitted.contains(b)) return true;
        if (args is Map && args['selectedServiceCategories'] is List) {
          final passed = (args['selectedServiceCategories'] as List)
              .map((e) => ServiceIdentifiers.normalize(e.toString()))
              .toSet();
          if (passed.contains(b)) return true;
        }
        return !existingSubmitted.contains(b);
      }
      return true;
    }).toList();
    if (activeCategories.isEmpty) {
      if (initialCat != null && initialCat.isNotEmpty) {
        activeCategories.add(ServiceIdentifiers.normalize(initialCat));
      } else {
        activeCategories.add(ServiceIdentifiers.workshop);
      }
    }

    var activeCatId = ref.watch(activeServiceTabProvider);
    if (!activeCategories.contains(activeCatId)) {
      activeCatId =
          (initialCat != null && activeCategories.contains(initialCat))
              ? initialCat
              : activeCategories.first;
    }

    final branches = ref.watch(branchesProvider);
    var activeBranchId = ref.watch(activeBranchTabProvider);
    if (!branches.any((b) => b.id == activeBranchId)) {
      activeBranchId = branches.isNotEmpty ? branches.first.id : 'branch_1';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(activeBranchTabProvider) != activeBranchId) {
          ref.read(activeBranchTabProvider.notifier).state = activeBranchId;
        }
      });
    }
    final currentBranch = branches.firstWhere((b) => b.id == activeBranchId,
        orElse: () => branches.first);

    final int currentIndex = activeCategories.indexOf(activeCatId);
    final catTitle = _getCategoryTitle(activeCatId);
    final allDetailsMap = ref.watch(perServiceBusinessDetailsProvider);
    final detailsNotifier =
        ref.read(perServiceBusinessDetailsProvider.notifier);
    final brandCatalogAsync = ref.watch(vehicleBrandCatalogProvider);
    final brandCatalogCategories =
        brandCatalogAsync.valueOrNull?.categories ?? const <VehicleBrandCategoryGroup>[];
    final compositeKey = '$activeBranchId:$activeCatId';
    final currentDetails = allDetailsMap[compositeKey] ??
        (currentBranch.isPrimary && allDetailsMap.containsKey(activeCatId)
            ? allDetailsMap[activeCatId]!
            : detailsNotifier.getDetails(activeCatId, catTitle,
                branchId: activeBranchId));

    final bool isCategoryEnabled = currentBranch.isPrimary ||
        currentBranch.enabledServiceCategoryIds.contains(activeCatId);

    if (currentBranch.isPrimary &&
        !currentBranch.enabledServiceCategoryIds.contains(activeCatId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(branchesProvider.notifier)
              .toggleCategory(currentBranch.id, activeCatId, true);
        }
      });
    }

    final completedSet = ref.watch(completedBranchServicesProvider);
    final currentIdxInAll = branches.indexWhere((b) => b.id == activeBranchId);

    BranchModel? unsubmittedPrecedingBranch;
    if (currentIdxInAll > 0) {
      for (int i = 0; i < currentIdxInAll; i++) {
        final b = branches[i];
        final bool bOffersCat =
            b.isPrimary || b.enabledServiceCategoryIds.contains(activeCatId);
        if (bOffersCat) {
          final key = '${b.id}:$activeCatId';
          final keyNorm =
              '${b.id}:${ServiceIdentifiers.normalize(activeCatId)}';
          if (!completedSet.contains(key) && !completedSet.contains(keyNorm)) {
            unsubmittedPrecedingBranch = b;
            break;
          }
        }
      }
    }
    final bool isPreviousBranchSubmitted = unsubmittedPrecedingBranch == null;

    final bool isFirstCategory =
        activeCategories.isNotEmpty && activeCatId == activeCategories.first;
    final String firstCatId =
        activeCategories.isNotEmpty ? activeCategories.first : '';
    final String firstCatTitle =
        activeCategories.isNotEmpty ? _getCategoryTitle(firstCatId) : '';
    final firstCategoryDetails = isFirstCategory
        ? currentDetails
        : (allDetailsMap['$activeBranchId:$firstCatId'] ??
            (currentBranch.isPrimary && allDetailsMap.containsKey(firstCatId)
                ? allDetailsMap[firstCatId]!
                : detailsNotifier.getDetails(firstCatId, firstCatTitle,
                    branchId: activeBranchId)));

    final sharedDetails = ref.watch(sharedBusinessDetailsProvider);

    final bool isUsingPreviousDetails = isFirstCategory
        ? false
        : (_usePreviousServiceDetailsMap[activeCatId] ?? false);

    final String prevCatId =
        currentIndex > 0 ? activeCategories[currentIndex - 1] : firstCatId;
    final String prevCatTitle =
        currentIndex > 0 ? _getCategoryTitle(prevCatId) : firstCatTitle;
    final prevCategoryDetails = currentIndex > 0
        ? (allDetailsMap['$activeBranchId:$prevCatId'] ??
            detailsNotifier.getDetails(prevCatId, prevCatTitle,
                branchId: activeBranchId))
        : firstCategoryDetails;
    final sourceDetails = (prevCategoryDetails.businessName.isNotEmpty)
        ? prevCategoryDetails
        : firstCategoryDetails;
    final sourceCatTitle = (prevCategoryDetails.businessName.isNotEmpty)
        ? prevCatTitle
        : firstCatTitle;

    if (_lastCatId != activeCatId || _lastBranchId != activeBranchId) {
      _lastCatId = activeCatId;
      _lastBranchId = activeBranchId;

      final effectiveBusinessName = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.businessName.isNotEmpty
              ? sourceDetails.businessName
              : sharedDetails.businessName)
          : (currentDetails.businessName.isNotEmpty
              ? currentDetails.businessName
              : (currentBranch.isPrimary
                  ? sharedDetails.businessName
                  : '${currentBranch.name} - $catTitle'));

      final effectiveOwnerName = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.ownerName.isNotEmpty
              ? sourceDetails.ownerName
              : sharedDetails.ownerName)
          : (currentDetails.ownerName.isNotEmpty
              ? currentDetails.ownerName
              : sharedDetails.ownerName);

      final effectiveAddress = currentDetails.address.isNotEmpty
          ? currentDetails.address
          : currentBranch.address;

      final effectiveLandmark = currentDetails.landmark.isNotEmpty
          ? currentDetails.landmark
          : currentBranch.landmark;

      final effectiveWorkingDays = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.workingDays.isNotEmpty
              ? sourceDetails.workingDays
              : sharedDetails.workingDays)
          : (currentDetails.workingDays.isNotEmpty
              ? currentDetails.workingDays
              : (currentBranch.workingDays.isNotEmpty
                  ? currentBranch.workingDays
                  : sharedDetails.workingDays));

      final effectiveWorkingHours = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.workingHours.isNotEmpty
              ? sourceDetails.workingHours
              : sharedDetails.workingHours)
          : (currentDetails.workingHours.isNotEmpty
              ? currentDetails.workingHours
              : (currentBranch.workingHours.isNotEmpty
                  ? currentBranch.workingHours
                  : sharedDetails.workingHours));

      final effectiveContactNumber = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.contactNumber.isNotEmpty
              ? sourceDetails.contactNumber
              : (sharedDetails.contactNumbers.isNotEmpty
                  ? sharedDetails.contactNumbers.first
                  : ''))
          : (currentDetails.contactNumber.isNotEmpty
              ? currentDetails.contactNumber
              : (currentBranch.contactNumber.isNotEmpty
                  ? currentBranch.contactNumber
                  : (sharedDetails.contactNumbers.isNotEmpty
                      ? sharedDetails.contactNumbers.first
                      : '')));

      final effectiveWhatsappNumber = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.whatsappNumber.isNotEmpty
              ? sourceDetails.whatsappNumber
              : (sharedDetails.whatsappNumbers.isNotEmpty
                  ? sharedDetails.whatsappNumbers.first
                  : ''))
          : (currentDetails.whatsappNumber.isNotEmpty
              ? currentDetails.whatsappNumber
              : (currentBranch.whatsappNumber.isNotEmpty
                  ? currentBranch.whatsappNumber
                  : (sharedDetails.whatsappNumbers.isNotEmpty
                      ? sharedDetails.whatsappNumbers.first
                      : '')));

      final effectiveEmail = (!isFirstCategory &&
              isUsingPreviousDetails &&
              !currentDetails.isManuallyEdited &&
              currentBranch.isPrimary)
          ? (sourceDetails.email.isNotEmpty
              ? sourceDetails.email
              : sharedDetails.email)
          : (currentDetails.email.isNotEmpty
              ? currentDetails.email
              : sharedDetails.email);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToTop();
        if (!isFirstCategory &&
            isUsingPreviousDetails &&
            !currentDetails.isManuallyEdited &&
            currentBranch.isPrimary) {
          ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                activeCatId,
                currentDetails.copyWith(
                  businessName: effectiveBusinessName,
                  ownerName: effectiveOwnerName,
                  workingDays: effectiveWorkingDays,
                  workingHours: effectiveWorkingHours,
                  contactNumbers: effectiveContactNumber.isNotEmpty
                      ? [effectiveContactNumber]
                      : const [],
                  whatsappNumbers: effectiveWhatsappNumber.isNotEmpty
                      ? [effectiveWhatsappNumber]
                      : const [],
                  email: effectiveEmail,
                ),
                branchId: activeBranchId,
                isManuallyEdited: false,
              );
        }
      });

      _businessNameController.value = TextEditingValue(
        text: effectiveBusinessName,
        selection:
            TextSelection.collapsed(offset: effectiveBusinessName.length),
      );
      _ownerNameController.value = TextEditingValue(
        text: effectiveOwnerName,
        selection: TextSelection.collapsed(offset: effectiveOwnerName.length),
      );
      _addressController.value = TextEditingValue(
        text: effectiveAddress,
        selection: TextSelection.collapsed(offset: effectiveAddress.length),
      );
      _landmarkController.value = TextEditingValue(
        text: effectiveLandmark,
        selection: TextSelection.collapsed(offset: effectiveLandmark.length),
      );
      _emailController.value = TextEditingValue(
        text: effectiveEmail,
        selection: TextSelection.collapsed(offset: effectiveEmail.length),
      );
      _contactNumberController.value = TextEditingValue(
        text: effectiveContactNumber,
        selection:
            TextSelection.collapsed(offset: effectiveContactNumber.length),
      );
      _whatsappNumberController.value = TextEditingValue(
        text: effectiveWhatsappNumber,
        selection:
            TextSelection.collapsed(offset: effectiveWhatsappNumber.length),
      );
      _workingDaysController.value = TextEditingValue(
        text: effectiveWorkingDays,
        selection: TextSelection.collapsed(offset: effectiveWorkingDays.length),
      );
      _workingHoursController.value = TextEditingValue(
        text: effectiveWorkingHours,
        selection:
            TextSelection.collapsed(offset: effectiveWorkingHours.length),
      );
      _aboutController.value = TextEditingValue(
        text: currentDetails.about,
        selection: TextSelection.collapsed(offset: currentDetails.about.length),
      );
      final yearsText = currentDetails.yearsOfExperience?.toString() ?? '';
      _yearsOfExperienceController.value = TextEditingValue(
        text: yearsText,
        selection: TextSelection.collapsed(offset: yearsText.length),
      );
      final customersText = currentDetails.customersServed?.toString() ?? '';
      _customersServedController.value = TextEditingValue(
        text: customersText,
        selection: TextSelection.collapsed(offset: customersText.length),
      );
      final jobsText = currentDetails.jobsCompleted?.toString() ?? '';
      _jobsCompletedController.value = TextEditingValue(
        text: jobsText,
        selection: TextSelection.collapsed(offset: jobsText.length),
      );
      final totalSlotsText = currentDetails.totalEvSlots?.toString() ?? '';
      _totalEvSlotsController.value = TextEditingValue(
        text: totalSlotsText,
        selection: TextSelection.collapsed(offset: totalSlotsText.length),
      );
      final availableSlotsText =
          currentDetails.availableEvSlots?.toString() ?? '';
      _availableEvSlotsController.value = TextEditingValue(
        text: availableSlotsText,
        selection: TextSelection.collapsed(offset: availableSlotsText.length),
      );
      final totalParkingSlotsText = currentDetails.totalSlots?.toString() ?? '';
      _totalSlotsController.value = TextEditingValue(
        text: totalParkingSlotsText,
        selection:
            TextSelection.collapsed(offset: totalParkingSlotsText.length),
      );
      final availableParkingSlotsText =
          currentDetails.availableSlots?.toString() ?? '';
      _availableSlotsController.value = TextEditingValue(
        text: availableParkingSlotsText,
        selection:
            TextSelection.collapsed(offset: availableParkingSlotsText.length),
      );
      _sameAsContactNumber = currentDetails.whatsappNumber.isNotEmpty &&
          currentDetails.whatsappNumber == currentDetails.contactNumber;
    }

    final bool isFromProfile = (args is Map && args['fromProfile'] == true);

    return PopScope(
      canPop: !isFromProfile,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBackPressed(activeCategories);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: true,
          bottom: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Top Header + Stepper
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFFD6E0FC),
                        Color(0xFFF9F8FD),
                      ],
                    ),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppHeader(),
                      StepperHeader(currentStep: 2),
                      SizedBox(height: 4),
                    ],
                  ),
                ),

                // Service Tabs Bar (Row 1)
                ServiceNavigationTabsBar(
                  selectedCategoryIds: selectedTypes,
                  activeCategoryId: activeCatId,
                  showCompletionIcons: true,
                  completionStatusMap: {
                    for (final cat in activeCategories)
                      cat: _getBranchesForService(branches, cat).every((b) =>
                          ref
                              .watch(completedBranchServicesProvider)
                              .contains('${b.id}:$cat') ||
                          ref.watch(completedBranchServicesProvider).contains(
                              '${b.id}:${ServiceIdentifiers.normalize(cat)}') ||
                          _isServiceAlreadyAdded(b.id, cat))
                  },
                  onTabSelected: (newCatId) {
                    final oldIndex = activeCategories.indexOf(activeCatId);
                    final newIndex = activeCategories.indexOf(newCatId);
                    if (newIndex > oldIndex && !isFromProfile) {
                      final isValid = _isCurrentFormValid(
                          activeCatId, activeBranchId,
                          showFeedback: true);
                      if (!isValid) return;
                    }
                    _saveCurrentTabState(activeCatId, activeBranchId);
                    ref.read(activeServiceTabProvider.notifier).state =
                        newCatId;
                    final offering = _getBranchesForService(branches, newCatId);
                    if (offering.isNotEmpty &&
                        !offering.any((b) => b.id == activeBranchId)) {
                      ref.read(activeBranchTabProvider.notifier).state =
                          offering.first.id;
                    }
                    _scrollToTop();
                  },
                ),

                // Branch Navigation Tabs Bar (Row 2) - only show when multiple branches exist
                if (branches.length > 1)
                  BranchNavigationTabsBar(
                    branches: branches,
                    activeBranchId: activeBranchId,
                    activeCategoryId: activeCatId,
                    allowDirectTabSwitching: isFromProfile,
                    onBlockedBranchTap: (branch) {
                      final bIndex =
                          branches.indexWhere((b) => b.id == branch.id);
                      final curIndex =
                          branches.indexWhere((b) => b.id == activeBranchId);
                      if (bIndex < curIndex) {
                        _saveCurrentTabState(activeCatId, activeBranchId);
                        ref.read(activeBranchTabProvider.notifier).state =
                            branch.id;
                        _scrollToTop();
                        return;
                      }
                      bool canSelect = true;
                      BranchModel? firstUnsubmitted;
                      for (int i = 0; i < bIndex; i++) {
                        final prevB = branches[i];
                        final bool prevOffers = prevB.isPrimary ||
                            prevB.enabledServiceCategoryIds
                                .contains(activeCatId);
                        if (prevOffers) {
                          final key = '${prevB.id}:$activeCatId';
                          final keyNorm =
                              '${prevB.id}:${ServiceIdentifiers.normalize(activeCatId)}';
                          if (!completedSet.contains(key) &&
                              !completedSet.contains(keyNorm)) {
                            canSelect = false;
                            firstUnsubmitted = prevB;
                            break;
                          }
                        }
                      }
                      if (canSelect) {
                        _saveCurrentTabState(activeCatId, activeBranchId);
                        ref.read(activeBranchTabProvider.notifier).state =
                            branch.id;
                        _scrollToTop();
                        return;
                      }
                      final incomplete = firstUnsubmitted ??
                          unsubmittedPrecedingBranch ??
                          currentBranch;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please submit details for ${incomplete.displayName} in ${_getCategoryTitle(activeCatId)} by clicking Continue first.',
                          ),
                          backgroundColor: AppColors.warning,
                        ),
                      );
                    },
                    branchDisplayName: (b) {
                      final sDetails = allDetailsMap['${b.id}:$activeCatId'] ??
                          (b.isPrimary ? allDetailsMap[activeCatId] : null);
                      if (sDetails != null &&
                          sDetails.businessName.trim().isNotEmpty) {
                        return sDetails.businessName.trim();
                      }
                      return b.name;
                    },
                    onBranchSelected: (newBranchId) {
                      _saveCurrentTabState(activeCatId, activeBranchId);
                      ref.read(activeBranchTabProvider.notifier).state =
                          newBranchId;
                      _scrollToTop();
                    },
                    isAddBranchEnabled: !_isSubmitting &&
                        !ref.watch(isBranchCreatingProvider) &&
                        !branches.any((b) => b.isDraft),
                    onAddBranchDisabled: () {
                      if (_isSubmitting || ref.read(isBranchCreatingProvider)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Branch operation in progress. Please wait.'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                        return;
                      }
                      final existingDraft = branches.firstWhere(
                          (b) => b.isDraft,
                          orElse: () => branches.first);
                      if (existingDraft.isDraft) {
                        ref.read(activeBranchTabProvider.notifier).state =
                            existingDraft.id;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Please complete details for ${existingDraft.name} before adding another branch.'),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                      }
                    },
                    onAddBranch: () {
                      if (_isSubmitting || ref.read(isBranchCreatingProvider))
                        return;
                      final hasDraft = branches.any((b) => b.isDraft);
                      if (hasDraft) {
                        final existingDraft =
                            branches.firstWhere((b) => b.isDraft);
                        _saveCurrentTabState(activeCatId, activeBranchId);
                        ref.read(activeBranchTabProvider.notifier).state =
                            existingDraft.id;
                        _scrollToTop();
                        final bool isAutomatedTest = WidgetsBinding
                            .instance.runtimeType
                            .toString()
                            .contains('AutomatedTestWidgetsFlutterBinding');
                        if (!isAutomatedTest ||
                            ref.read(showBranchDialogsInTestProvider)) {
                          if (!existingDraft.enabledServiceCategoryIds
                              .contains(activeCatId)) {
                            _showEnableServicePromptDialog(
                                existingDraft, activeCatId);
                          }
                        }
                        return;
                      }
                      _saveCurrentTabState(activeCatId, activeBranchId);
                      final newBranch =
                          ref.read(branchesProvider.notifier).addBranch();
                      ref
                          .read(branchesProvider.notifier)
                          .toggleCategory(newBranch.id, activeCatId, true);
                      ref.read(activeBranchTabProvider.notifier).state =
                          newBranch.id;
                      _scrollToTop();
                      final bool isAutomatedTest = WidgetsBinding
                          .instance.runtimeType
                          .toString()
                          .contains('AutomatedTestWidgetsFlutterBinding');
                      if (!isAutomatedTest ||
                          ref.read(showBranchDialogsInTestProvider)) {
                        _showEnableServicePromptDialog(newBranch, activeCatId);
                      }
                    },
                    onRenameBranch: (branchId, newName) {
                      ref
                          .read(branchesProvider.notifier)
                          .renameBranch(branchId, newName);
                    },
                    onDeleteBranch: (branchId) => _handleDeleteBranch(branchId),
                    onSetPrimaryBranch: (branchId) {
                      ref
                          .read(branchesProvider.notifier)
                          .setPrimaryBranch(branchId);
                    },
                  ),

                // Form Container
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: SvgPicture.asset(
                                AppIcons.businessDetailsSvg,
                                width: 22,
                                height: 22,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                  Icons.storefront_outlined,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    branches.length > 1
                                        ? '$catTitle Details • ${currentBranch.name}'
                                        : '$catTitle Details',
                                    style: AppTextStyles.headingMedium(
                                            color: AppColors.textPrimary)
                                        .copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    branches.length > 1
                                        ? 'Enter details for $catTitle at ${currentBranch.name}'
                                        : 'Enter details for $catTitle',
                                    style: AppTextStyles.bodySmall(
                                            color: AppColors.textSecondary)
                                        .copyWith(
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        if (_isServiceAlreadyAdded(
                            currentBranch.id, activeCatId)) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFF86EFAC)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle,
                                    color: AppColors.success, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$catTitle is already registered for ${currentBranch.name}',
                                        style: const TextStyle(
                                          color: Color(0xFF166534),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'This service is approved and operational. Previously saved details are preserved.',
                                        style: TextStyle(
                                          color: Color(0xFF15803D),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Added',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // Branch Service Enablement Toggle Card
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isCategoryEnabled
                                ? AppColors.primary.withAlpha(10)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCategoryEnabled
                                  ? AppColors.primary.withAlpha(80)
                                  : AppColors.border,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isCategoryEnabled
                                    ? Icons.check_circle_rounded
                                    : Icons.pause_circle_outline_rounded,
                                color: isCategoryEnabled
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Provide $catTitle at this branch',
                                      style: AppTextStyles.bodyMedium(
                                        color: AppColors.textPrimary,
                                      ).copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      currentBranch.isPrimary
                                          ? 'Primary branch must actively provide $catTitle services.'
                                          : (isCategoryEnabled
                                              ? 'This branch actively provides $catTitle services.'
                                              : 'Disabled for this branch. This location does not offer $catTitle.'),
                                      style: AppTextStyles.caption(
                                              color: AppColors.textSecondary)
                                          .copyWith(
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: currentBranch.isPrimary
                                    ? true
                                    : isCategoryEnabled,
                                activeThumbColor: AppColors.primary,
                                onChanged: currentBranch.isPrimary
                                    ? null
                                    : (enabled) {
                                        ref
                                            .read(branchesProvider.notifier)
                                            .toggleCategory(
                                              currentBranch.id,
                                              activeCatId,
                                              enabled,
                                            );
                                        if (!enabled) {
                                          ref
                                              .read(
                                                  completedBranchServicesProvider
                                                      .notifier)
                                              .markUncompleted(
                                                currentBranch.id,
                                                activeCatId,
                                              );
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (!isCategoryEnabled) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 32, horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.do_not_disturb_on_outlined,
                                  size: 44,
                                  color: AppColors.textSecondary.withAlpha(150),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '$catTitle is not offered at ${currentBranch.name}',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium(
                                          color: AppColors.textPrimary)
                                      .copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'This branch does not provide $catTitle services. You can enable it above at any time without losing any previously entered details.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.caption(
                                      color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    ref
                                        .read(branchesProvider.notifier)
                                        .toggleCategory(
                                          currentBranch.id,
                                          activeCatId,
                                          true,
                                        );
                                  },
                                  icon: const Icon(Icons.add, size: 16),
                                  label:
                                      Text('Enable $catTitle at this branch'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.textWhite,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // "Use details from previous service" Checkbox Card (For subsequent services)
                          if (!isFirstCategory) ...[
                            InkWell(
                              onTap: () {
                                _onToggleUsePreviousDetails(
                                  !isUsingPreviousDetails,
                                  activeCatId,
                                  currentDetails,
                                  sourceDetails,
                                  sharedDetails,
                                );
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isUsingPreviousDetails
                                      ? AppColors.primary.withAlpha(12)
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isUsingPreviousDetails
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: Checkbox(
                                        value: isUsingPreviousDetails,
                                        activeColor: AppColors.primary,
                                        checkColor: AppColors.textWhite,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        side: BorderSide(
                                          color: isUsingPreviousDetails
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                          width: 1.5,
                                        ),
                                        onChanged: (val) {
                                          _onToggleUsePreviousDetails(
                                            val ?? false,
                                            activeCatId,
                                            currentDetails,
                                            sourceDetails,
                                            sharedDetails,
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Use details from previous service',
                                            style: AppTextStyles.bodyMedium(
                                              color: isUsingPreviousDetails
                                                  ? AppColors.primary
                                                  : AppColors.textPrimary,
                                            ).copyWith(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Prefill common business, owner, and contact details from $sourceCatTitle.',
                                            style: AppTextStyles.caption(
                                                    color:
                                                        AppColors.textSecondary)
                                                .copyWith(
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Business Name & Owner Name Fields
                          CoreBusinessFieldsSection(
                            categoryTitle: catTitle,
                            businessNameController: _businessNameController,
                            ownerNameController: _ownerNameController,
                            onBusinessNameChanged: (val) {
                              if (isFirstCategory && currentBranch.isPrimary) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(businessName: val);
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(businessName: val),
                                branchId: currentBranch.id,
                              );
                            },
                            onOwnerNameChanged: (val) {
                              if (isFirstCategory) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(ownerName: val);
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(ownerName: val),
                                branchId: currentBranch.id,
                              );
                            },
                          ),

                          const SizedBox(height: 16),

                          // Locations and Addresses Section Header
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Icon(Icons.location_city_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Locations and Addresses',
                                        style: AppTextStyles.inputLabel(
                                                color: AppColors.textPrimary)
                                            .copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text('*',
                                        style: TextStyle(
                                            color: AppColors.error,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Branch Location',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Physical address and map location for this branch. Use the Branch navigation tabs above to switch or add branches.',
                            style: AppTextStyles.caption(
                                    color: AppColors.textSecondary)
                                .copyWith(fontSize: 10.5),
                          ),
                          const SizedBox(height: 10),

                          // 1. Branch Location / Address Card
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFE),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: AppColors.primary.withAlpha(80),
                                  width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: currentBranch.isPrimary
                                            ? AppColors.primary
                                            : const Color(0xFF2A52BE),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        currentBranch.isPrimary
                                            ? 'PRIMARY LOCATION (HQ)'
                                            : currentBranch.name.toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (_addressController.text.isNotEmpty ||
                                        _landmarkController.text.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.clear,
                                            size: 18,
                                            color: AppColors.textSecondary),
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                            minWidth: 28, minHeight: 28),
                                        tooltip: 'Clear Address',
                                        onPressed: () {
                                          setState(() {
                                            _addressController.text = '';
                                            _landmarkController.text = '';
                                          });
                                          final updated =
                                              currentDetails.locations.map((l) {
                                            if (l.isPrimary) {
                                              return l.copyWith(
                                                address: '',
                                                landmark: '',
                                                latitude: null,
                                                longitude: null,
                                                clearCoordinates: true,
                                              );
                                            }
                                            return l;
                                          }).toList();
                                          detailsNotifier.updateDetails(
                                            activeCatId,
                                            currentDetails.copyWith(
                                              address: '',
                                              landmark: '',
                                              latitude: null,
                                              longitude: null,
                                              clearCoordinates: true,
                                              locations: updated,
                                            ),
                                            branchId: currentBranch.id,
                                            clearCoordinates: true,
                                          );
                                          ref
                                              .read(branchesProvider.notifier)
                                              .updateBranch(
                                                currentBranch.copyWith(
                                                  address: '',
                                                  landmark: '',
                                                  latitude: null,
                                                  longitude: null,
                                                  clearCoordinates: true,
                                                ),
                                              );
                                        },
                                      )
                                    else
                                      const Icon(Icons.star,
                                          size: 14, color: AppColors.primary),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _buildRequiredLabel('Address'),
                                const SizedBox(height: 5),
                                _buildTextField(
                                  controller: _addressController,
                                  hintText: isFirstCategory
                                      ? '123, MG Road, Kochi, Kerala- 682016'
                                      : 'Enter address & location for $catTitle...',
                                  maxLines: 2,
                                  onChanged: (val) {
                                    final updated =
                                        List<LocationItemModel>.from(
                                            currentDetails.locations);
                                    final idx = updated.indexWhere((l) =>
                                        l.isPrimary ||
                                        l.id == currentBranch.id ||
                                        l.name == currentBranch.name ||
                                        (updated.isNotEmpty &&
                                            l == updated.first));
                                    if (idx != -1) {
                                      updated[idx] = updated[idx].copyWith(
                                          address: val, isPrimary: true);
                                    } else if (val.trim().isNotEmpty ||
                                        _landmarkController.text
                                            .trim()
                                            .isNotEmpty) {
                                      updated.insert(
                                        0,
                                        LocationItemModel(
                                          id: currentBranch.id.isNotEmpty
                                              ? currentBranch.id
                                              : 'loc_1',
                                          name: currentBranch.name.isNotEmpty
                                              ? currentBranch.name
                                              : 'Primary Location',
                                          address: val,
                                          landmark:
                                              _landmarkController.text.trim(),
                                          isPrimary: true,
                                        ),
                                      );
                                    }
                                    detailsNotifier.updateDetails(
                                      activeCatId,
                                      currentDetails.copyWith(
                                          address: val, locations: updated),
                                      branchId: currentBranch.id,
                                    );
                                    ref
                                        .read(branchesProvider.notifier)
                                        .updateBranch(
                                          currentBranch.copyWith(address: val),
                                        );
                                  },
                                ),
                                const SizedBox(height: 10),
                                _buildOptionalLabel('Landmark'),
                                const SizedBox(height: 5),
                                _buildTextField(
                                  controller: _landmarkController,
                                  hintText:
                                      'e.g. Near Metro Pillar 320, Opposite City Mall',
                                  maxLines: 1,
                                  onChanged: (val) {
                                    final updated =
                                        List<LocationItemModel>.from(
                                            currentDetails.locations);
                                    final idx = updated.indexWhere((l) =>
                                        l.isPrimary ||
                                        l.id == currentBranch.id ||
                                        l.name == currentBranch.name ||
                                        (updated.isNotEmpty &&
                                            l == updated.first));
                                    if (idx != -1) {
                                      updated[idx] =
                                          updated[idx].copyWith(landmark: val);
                                    } else if (val.trim().isNotEmpty ||
                                        _addressController.text
                                            .trim()
                                            .isNotEmpty) {
                                      updated.insert(
                                        0,
                                        LocationItemModel(
                                          id: currentBranch.id.isNotEmpty
                                              ? currentBranch.id
                                              : 'loc_1',
                                          name: currentBranch.name.isNotEmpty
                                              ? currentBranch.name
                                              : 'Primary Location',
                                          address:
                                              _addressController.text.trim(),
                                          landmark: val,
                                          isPrimary: true,
                                        ),
                                      );
                                    }
                                    detailsNotifier.updateDetails(
                                      activeCatId,
                                      currentDetails.copyWith(
                                          landmark: val, locations: updated),
                                      branchId: currentBranch.id,
                                    );
                                    ref
                                        .read(branchesProvider.notifier)
                                        .updateBranch(
                                          currentBranch.copyWith(landmark: val),
                                        );
                                  },
                                ),
                                const SizedBox(height: 8),
                                BusinessLocationMapCard(
                                  latitude: currentDetails.latitude ??
                                      currentBranch.latitude,
                                  longitude: currentDetails.longitude ??
                                      currentBranch.longitude,
                                  address: _addressController.text.isNotEmpty
                                      ? _addressController.text
                                      : null,
                                  isRequired: false,
                                  onPickLocation: () async {
                                    final result = await showBusinessMapPicker(
                                      context: context,
                                      initialLatitude:
                                          currentDetails.latitude ??
                                              currentBranch.latitude,
                                      initialLongitude:
                                          currentDetails.longitude ??
                                              currentBranch.longitude,
                                      initialAddress:
                                          _addressController.text.trim(),
                                    );
                                    if (result != null) {
                                      if (_addressController.text
                                              .trim()
                                              .isEmpty &&
                                          result.formattedAddress != null) {
                                        _addressController.text =
                                            result.formattedAddress!;
                                      }
                                      final updated =
                                          List<LocationItemModel>.from(
                                              currentDetails.locations);
                                      final idx = updated
                                          .indexWhere((l) => l.isPrimary);
                                      if (idx != -1) {
                                        updated[idx] = updated[idx].copyWith(
                                          address:
                                              _addressController.text.trim(),
                                          latitude: result.latitude,
                                          longitude: result.longitude,
                                        );
                                      } else {
                                        updated.insert(
                                          0,
                                          LocationItemModel(
                                            id: 'loc_1',
                                            name: 'Primary Location',
                                            address:
                                                _addressController.text.trim(),
                                            landmark:
                                                _landmarkController.text.trim(),
                                            isPrimary: true,
                                            latitude: result.latitude,
                                            longitude: result.longitude,
                                          ),
                                        );
                                      }
                                      detailsNotifier.updateDetails(
                                        activeCatId,
                                        currentDetails.copyWith(
                                          address:
                                              _addressController.text.trim(),
                                          latitude: result.latitude,
                                          longitude: result.longitude,
                                          locations: updated,
                                        ),
                                        branchId: currentBranch.id,
                                      );
                                      ref
                                          .read(branchesProvider.notifier)
                                          .updateBranch(
                                            currentBranch.copyWith(
                                              latitude: result.latitude,
                                              longitude: result.longitude,
                                              address: _addressController.text
                                                      .trim()
                                                      .isNotEmpty
                                                  ? _addressController.text
                                                      .trim()
                                                  : currentBranch.address,
                                            ),
                                          );
                                    }
                                  },
                                  onClearLocation: () {
                                    final updated =
                                        List<LocationItemModel>.from(
                                            currentDetails.locations);
                                    final idx =
                                        updated.indexWhere((l) => l.isPrimary);
                                    if (idx != -1) {
                                      updated[idx] = updated[idx].copyWith(
                                          latitude: null,
                                          longitude: null,
                                          clearCoordinates: true);
                                    }
                                    detailsNotifier.updateDetails(
                                      activeCatId,
                                      currentDetails.copyWith(
                                        latitude: null,
                                        longitude: null,
                                        clearCoordinates: true,
                                        locations: updated,
                                      ),
                                      branchId: currentBranch.id,
                                      clearCoordinates: true,
                                    );
                                    ref
                                        .read(branchesProvider.notifier)
                                        .updateBranch(
                                          currentBranch.copyWith(
                                            latitude: null,
                                            longitude: null,
                                            clearCoordinates: true,
                                          ),
                                        );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Service Area Radius (Hidden for 10 specific services + parking)
                          if (ServiceIdentifiers.requiresServiceArea(
                              activeCatId)) ...[
                            _buildRequiredLabel('Service Radius / Area'),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                for (final area in [
                                  '5km',
                                  '10km',
                                  '20km',
                                  '50km'
                                ]) ...[
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        detailsNotifier.updateDetails(
                                          activeCatId,
                                          currentDetails.copyWith(
                                              serviceArea: area),
                                        );
                                      },
                                      child: Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color:
                                              currentDetails.serviceArea == area
                                                  ? AppColors.primary
                                                  : AppColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: currentDetails.serviceArea ==
                                                    area
                                                ? AppColors.primary
                                                : AppColors.inputBorder,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          area,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: currentDetails.serviceArea ==
                                                    area
                                                ? AppColors.textWhite
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Vehicles Serviced / Supported Section
                          // (For workshop, towing, vehicle_detailing, driver/drivers, doorstep_service/doorstep, parking, service_station/services, accessories, vehicle_care, vehicle_scrap)
                          if (_hasSupportedVehicleTypes(activeCatId)) ...[
                            SupportedVehicleTypesSection(
                              title:
                                  ServiceIdentifiers.isVehicleScrap(activeCatId)
                                      ? 'Vehicle Categories Accepted for Scrap'
                                      : 'Vehicles Serviced / Supported',
                              addLabel:
                                  ServiceIdentifiers.isVehicleScrap(activeCatId)
                                      ? 'Add Vehicle Category'
                                      : 'Add Vehicle Type',
                              availableVehicleTypes:
                                  _getAvailableSupportedVehicles(
                                      activeCatId,
                                      currentDetails.supportedVehicleTypes,
                                      brandCatalogCategories),
                              selectedVehicleTypes:
                                  currentDetails.supportedVehicleTypes,
                              onVehicleTypesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      supportedVehicleTypes: updated),
                                  branchId: activeBranchId,
                                );
                              },
                              onAddVehicleTypeTap: () =>
                                  _showAddSupportedVehicleTypeDialog(
                                      activeCatId, currentDetails,
                                      branchId: activeBranchId),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Brands Supported / Handled Section (Only for workshop, call taxi, drivers, vehicle detailing, driver, rental, marketing place, accessories, vehicle care)
                          if (_shouldShowBrands(activeCatId)) ...[
                            BrandsSelectionSection(
                              isRequired:
                                  !ServiceIdentifiers.isParking(activeCatId),
                              availableBrands: _getAvailableBrands(
                                  activeCatId, currentDetails.brands),
                              selectedBrands: currentDetails.brands,
                              selectedVehicleCategories:
                                  currentDetails.supportedVehicleTypes,
                              filterByVehicleCategories:
                                  _hasSupportedVehicleTypes(activeCatId),
                              categoryGroups: brandCatalogCategories,
                              isLoadingCatalog: brandCatalogAsync.isLoading,
                              showApplyToAllBranches: branches.length > 1,
                              applyToAllBranches:
                                  _applyBrandsToAllBranchesMap[activeCatId] ??
                                      false,
                              onApplyToAllBranchesChanged: (applyAll) {
                                setState(() {
                                  _applyBrandsToAllBranchesMap[activeCatId] =
                                      applyAll;
                                });
                                if (applyAll) {
                                  detailsNotifier.applyBrandsToAllBranches(
                                      activeCatId, currentDetails.brands);
                                }
                              },
                              onBrandsChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(brands: updated),
                                  branchId: activeBranchId,
                                );
                                if (_applyBrandsToAllBranchesMap[activeCatId] ==
                                    true) {
                                  detailsNotifier.applyBrandsToAllBranches(
                                      activeCatId, updated);
                                }
                              },
                              onAddBrandTap: () => _showAddBrandDialog(
                                  activeCatId, currentDetails),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Popular Vehicles Section (Only for Marketplace)
                          if (_isMarketplace(activeCatId)) ...[
                            MarketplaceSection(
                              popularVehicles: currentDetails.popularVehicles,
                              onAddPopularVehicleTap: () =>
                                  _showAddPopularVehicleDialog(
                                      activeCatId, currentDetails),
                              onDeletePopularVehicle: (index) {
                                final updatedVehicles =
                                    List<MarketplacePopularVehicleItem>.from(
                                        currentDetails.popularVehicles)
                                      ..removeAt(index);
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      popularVehicles: updatedVehicles),
                                );
                              },
                              availableVehicleTypes:
                                  currentDetails.availableVehicleTypes,
                              onAvailableVehicleTypesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      availableVehicleTypes: updated),
                                );
                              },
                              availableWhyChoose: _getAvailableWhyChoose(
                                  activeCatId, currentDetails.whyChoose),
                              selectedWhyChoose: currentDetails.whyChoose,
                              onWhyChooseChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(whyChoose: updated),
                                );
                              },
                              onAddWhyChooseTap: () => _showAddWhyChooseDialog(
                                  activeCatId, currentDetails),
                              deliveryAvailable:
                                  currentDetails.deliveryAvailable,
                              onDeliveryAvailableChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      deliveryAvailable: val),
                                );
                              },
                            ),
                          ], // Rental Section (Separate Car Rental and Bike Rental Options)
                          if (_isRental(activeCatId)) ...[
                            RentalSection(
                              availableCarTypes: _getAvailableCarTypes(
                                  activeCatId,
                                  currentDetails.availableCarTypes),
                              selectedCarTypes:
                                  currentDetails.availableCarTypes,
                              onCarTypesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      availableCarTypes: updated),
                                );
                              },
                              onAddCarTypeTap: () => _showAddCarTypeDialog(
                                  activeCatId, currentDetails),
                              popularCars: currentDetails.popularCars,
                              onAddRentalCarTap: () =>
                                  _showAddRentalVehicleDialog(
                                      activeCatId, currentDetails,
                                      isCar: true),
                              onDeletePopularCar: (index) {
                                final updated = List<RentalVehicleItem>.from(
                                    currentDetails.popularCars)
                                  ..removeAt(index);
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(popularCars: updated),
                                );
                              },
                              availableCarWhyChoose: _getAvailableCarWhyChoose(
                                activeCatId,
                                currentDetails.carWhyChoose.isNotEmpty
                                    ? currentDetails.carWhyChoose
                                    : currentDetails.whyChoose,
                              ),
                              selectedCarWhyChoose:
                                  currentDetails.carWhyChoose.isNotEmpty
                                      ? currentDetails.carWhyChoose
                                      : currentDetails.whyChoose,
                              onCarWhyChooseChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      carWhyChoose: updated,
                                      whyChoose: updated),
                                );
                              },
                              onAddCarWhyChooseTap: () =>
                                  _showAddWhyChooseDialog(
                                      activeCatId, currentDetails,
                                      targetType: 'car'),
                              carDeliveryAvailable:
                                  currentDetails.carDeliveryAvailable,
                              onCarDeliveryChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                    carDeliveryAvailable: val,
                                    deliveryAvailable: val ||
                                        currentDetails.bikeDeliveryAvailable,
                                  ),
                                );
                              },
                              availableBikeTypes: _getAvailableBikeTypes(
                                  activeCatId,
                                  currentDetails.availableBikeTypes),
                              selectedBikeTypes:
                                  currentDetails.availableBikeTypes,
                              onBikeTypesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      availableBikeTypes: updated),
                                );
                              },
                              onAddBikeTypeTap: () => _showAddBikeTypeDialog(
                                  activeCatId, currentDetails),
                              popularBikes: currentDetails.popularBikes,
                              onAddRentalBikeTap: () =>
                                  _showAddRentalVehicleDialog(
                                      activeCatId, currentDetails,
                                      isCar: false),
                              onDeletePopularBike: (index) {
                                final updated = List<RentalVehicleItem>.from(
                                    currentDetails.popularBikes)
                                  ..removeAt(index);
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      popularBikes: updated),
                                );
                              },
                              availableBikeWhyChoose:
                                  _getAvailableBikeWhyChoose(
                                activeCatId,
                                currentDetails.bikeWhyChoose.isNotEmpty
                                    ? currentDetails.bikeWhyChoose
                                    : currentDetails.whyChoose,
                              ),
                              selectedBikeWhyChoose:
                                  currentDetails.bikeWhyChoose.isNotEmpty
                                      ? currentDetails.bikeWhyChoose
                                      : currentDetails.whyChoose,
                              onBikeWhyChooseChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      bikeWhyChoose: updated),
                                );
                              },
                              onAddBikeWhyChooseTap: () =>
                                  _showAddWhyChooseDialog(
                                      activeCatId, currentDetails,
                                      targetType: 'bike'),
                              bikeDeliveryAvailable:
                                  currentDetails.bikeDeliveryAvailable,
                              onBikeDeliveryChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                    bikeDeliveryAvailable: val,
                                    deliveryAvailable: val ||
                                        currentDetails.carDeliveryAvailable,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Fuel Station Section (Available Fuel Types, Amenities, Station Highlights, Re-order Fuel Toggle)
                          if (_isFuel(activeCatId)) ...[
                            FuelStationSection(
                              availableFuelTypes:
                                  currentDetails.availableFuelTypes,
                              onAvailableFuelTypesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      availableFuelTypes: updated),
                                );
                              },
                              availableAmenities: _getAvailableAmenities(
                                  activeCatId, currentDetails.amenities),
                              selectedAmenities: currentDetails.amenities,
                              onAmenitiesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(amenities: updated),
                                );
                              },
                              onAddAmenityTap: () => _showAddAmenityDialog(
                                  activeCatId, currentDetails),
                              availableHighlights: _getAvailableHighlights(
                                  activeCatId,
                                  currentDetails.stationHighlights),
                              selectedHighlights:
                                  currentDetails.stationHighlights,
                              onHighlightsChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      stationHighlights: updated),
                                );
                              },
                              onAddHighlightTap: () => _showAddHighlightDialog(
                                  activeCatId, currentDetails),
                              reorderFuelAvailable:
                                  currentDetails.reorderFuelAvailable,
                              onReorderFuelAvailableChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      reorderFuelAvailable: val),
                                );
                              },
                            ),
                          ],

                          // Taxi Service Section (Vehicle Types, Seats Available, Fleet Car List)
                          if (_isTaxi(activeCatId)) ...[
                            TaxiSection(
                              availableVehicleTypes:
                                  currentDetails.availableVehicleTypes,
                              onVehicleTypesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      availableVehicleTypes: updated),
                                );
                              },
                              taxiVehicles: currentDetails.taxiVehicles,
                              onAddTaxiCar: () => _showAddTaxiCarDialog(
                                  activeCatId, currentDetails),
                              onDeleteTaxiCar: (index) {
                                final updated = List<TaxiVehicleItem>.from(
                                    currentDetails.taxiVehicles)
                                  ..removeAt(index);
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      taxiVehicles: updated),
                                );
                              },
                              onToggleVehicleAvailable: (index, newAvailable) {
                                final updated = List<TaxiVehicleItem>.from(
                                    currentDetails.taxiVehicles);
                                final car = updated[index];
                                updated[index] =
                                    car.copyWith(isAvailable: newAvailable);
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      taxiVehicles: updated),
                                );
                              },
                            ),
                          ],

                          // Tyre Repair Section (Supported Tyre Brands)
                          if (_hasTyreBrands(activeCatId)) ...[
                            TyreRepairSection(
                              availableTyreBrands: _getAvailableTyreBrands(
                                  activeCatId,
                                  currentDetails.supportedTyreBrands),
                              selectedTyreBrands:
                                  currentDetails.supportedTyreBrands,
                              onTyreBrandsChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      supportedTyreBrands: updated),
                                );
                              },
                              onAddTyreBrandTap: () => _showAddTyreBrandDialog(
                                  activeCatId, currentDetails),
                            ),
                          ],

                          // EV Charging Section (Slots, Amenities, Station Highlights)
                          if (_isEvCharging(activeCatId)) ...[
                            EVChargingSection(
                              totalEvSlotsController: _totalEvSlotsController,
                              onTotalEvSlotsChanged: (val) {
                                final s = int.tryParse(val.trim());
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(totalEvSlots: s),
                                );
                              },
                              availableEvSlotsController:
                                  _availableEvSlotsController,
                              onAvailableEvSlotsChanged: (val) {
                                final s = int.tryParse(val.trim());
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(availableEvSlots: s),
                                );
                              },
                              availableAmenities: _getAvailableAmenities(
                                  activeCatId, currentDetails.amenities),
                              selectedAmenities: currentDetails.amenities,
                              onAmenitiesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(amenities: updated),
                                );
                              },
                              onAddAmenityTap: () => _showAddAmenityDialog(
                                  activeCatId, currentDetails),
                              availableHighlights: _getAvailableHighlights(
                                  activeCatId,
                                  currentDetails.stationHighlights),
                              selectedHighlights:
                                  currentDetails.stationHighlights,
                              onHighlightsChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      stationHighlights: updated),
                                );
                              },
                              onAddHighlightTap: () => _showAddHighlightDialog(
                                  activeCatId, currentDetails),
                            ),
                          ],

                          // Towing Section (Credentials & Guarantees)
                          if (_isTowing(activeCatId)) ...[
                            TowingSection(
                              isLicensed: currentDetails.isLicensed,
                              onLicensedChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(isLicensed: val),
                                );
                              },
                              isInsured: currentDetails.isInsured,
                              onInsuredChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(isInsured: val),
                                );
                              },
                              has24x7LiveSupport:
                                  currentDetails.has24x7LiveSupport,
                              on24x7LiveSupportChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      has24x7LiveSupport: val),
                                );
                              },
                              noHiddenCharges: currentDetails.noHiddenCharges,
                              onNoHiddenChargesChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(noHiddenCharges: val),
                                );
                              },
                            ),
                          ],

                          // Parking Area Section (Total Slots, Available Slots, Amenities, Highlights)
                          if (_isParking(activeCatId)) ...[
                            ParkingSection(
                              totalSlotsController: _totalSlotsController,
                              availableSlotsController:
                                  _availableSlotsController,
                              onTotalSlotsChanged: (val) {
                                final s = int.tryParse(val.trim());
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(totalSlots: s),
                                );
                              },
                              onAvailableSlotsChanged: (val) {
                                final s = int.tryParse(val.trim());
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(availableSlots: s),
                                );
                              },
                              availableAmenities: _getAvailableAmenities(
                                  activeCatId, currentDetails.amenities),
                              selectedAmenities: currentDetails.amenities,
                              onAmenitiesChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(amenities: updated),
                                );
                              },
                              onAddAmenityTap: () => _showAddAmenityDialog(
                                  activeCatId, currentDetails),
                              availableHighlights: _getAvailableHighlights(
                                  activeCatId,
                                  currentDetails.stationHighlights),
                              selectedHighlights:
                                  currentDetails.stationHighlights,
                              onHighlightsChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      stationHighlights: updated),
                                );
                              },
                              onAddHighlightTap: () => _showAddHighlightDialog(
                                  activeCatId, currentDetails),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Vehicle Scrap Section (Trust, Compliance & Services)
                          if (_isVehicleScrap(activeCatId)) ...[
                            ScrapSection(
                              isRegistered: currentDetails.isRegistered,
                              onRegisteredChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(isRegistered: val),
                                );
                              },
                              isLicensed: currentDetails.isLicensed,
                              onLicensedChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(isLicensed: val),
                                );
                              },
                              hasExpertStaff: currentDetails.hasExpertStaff,
                              onExpertStaffChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(hasExpertStaff: val),
                                );
                              },
                              has24x7LiveSupport:
                                  currentDetails.has24x7LiveSupport,
                              on24x7LiveSupportChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      has24x7LiveSupport: val),
                                );
                              },
                              noHiddenCharges: currentDetails.noHiddenCharges,
                              onNoHiddenChargesChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(noHiddenCharges: val),
                                );
                              },
                              isPickupAvailable:
                                  currentDetails.isPickupAvailable,
                              onPickupAvailableChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      isPickupAvailable: val),
                                );
                              },
                            ),
                          ],

                          // Workshop Section
                          if (ServiceIdentifiers.isWorkshop(activeCatId)) ...[
                            const WorkshopSection(),
                          ],

                          // Vehicle Care Section
                          if (ServiceIdentifiers.isVehicleCare(
                              activeCatId)) ...[
                            VehicleCareSection(
                              cctvLiveSupportAvailable:
                                  currentDetails.cctvLiveSupportAvailable,
                              onCctvLiveSupportChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                    cctvLiveSupportAvailable: val,
                                  ),
                                );
                              },
                            ),
                          ],

                          // Pollution Check Section
                          if (ServiceIdentifiers.isPollutionCheck(
                              activeCatId)) ...[
                            const PollutionCheckSection(),
                          ],

                          // Vehicle Detailing Section
                          if (_isVehicleDetailing(activeCatId)) ...[
                            const VehicleDetailingSection(),
                          ],

                          // About Section (Optional for all services)
                          if (_hasAbout(activeCatId)) ...[
                            AboutSection(
                              isRequired: false,
                              categoryTitle: catTitle,
                              controller: _aboutController,
                              onChanged: (val) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(about: val),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Years of Experience & Metrics (Customers Served for Workshop, Jobs Completed for Tyre Repair)
                          if (_hasYearsOfExperience(activeCatId)) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildRequiredLabel(
                                          'Years of Experience'),
                                      const SizedBox(height: 6),
                                      _buildTextField(
                                        controller:
                                            _yearsOfExperienceController,
                                        hintText: 'e.g. 5',
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly
                                        ],
                                        onChanged: (val) {
                                          final y = int.tryParse(val.trim());
                                          detailsNotifier.updateDetails(
                                            activeCatId,
                                            currentDetails.copyWith(
                                                yearsOfExperience: y),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                if (_hasCustomersServed(activeCatId)) ...[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildOptionalLabel('Customers Served'),
                                        const SizedBox(height: 6),
                                        _buildTextField(
                                          controller:
                                              _customersServedController,
                                          hintText: 'e.g. 250',
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly
                                          ],
                                          onChanged: (val) {
                                            final c = int.tryParse(val.trim());
                                            detailsNotifier.updateDetails(
                                              activeCatId,
                                              currentDetails.copyWith(
                                                  customersServed: c),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else if (_hasJobsCompleted(activeCatId)) ...[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildOptionalLabel('Jobs Completed'),
                                        const SizedBox(height: 6),
                                        _buildTextField(
                                          controller: _jobsCompletedController,
                                          hintText: 'e.g. 1000',
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly
                                          ],
                                          onChanged: (val) {
                                            final j = int.tryParse(val.trim());
                                            detailsNotifier.updateDetails(
                                              activeCatId,
                                              currentDetails.copyWith(
                                                  jobsCompleted: j),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Payment Methods Section (Workshop, Towing, Vehicle Scrap)
                          if (_hasPaymentMethods(activeCatId)) ...[
                            PaymentMethodsSection(
                              isRequired: _isTowing(activeCatId) ||
                                  _isVehicleScrap(activeCatId),
                              availablePaymentMethods: _defaultPaymentMethods,
                              selectedPaymentMethods:
                                  currentDetails.paymentMethods,
                              onPaymentMethodsChanged: (updated) {
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(
                                      paymentMethods: updated),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Languages Known Section
                          if (_hasLanguages(activeCatId)) ...[
                            LanguageSelectorWidget(
                              languages: currentDetails.languages,
                              isRequired: _isVehicleDetailing(activeCatId) ||
                                  _isMarketplace(activeCatId) ||
                                  _isRental(activeCatId),
                              onAddLanguage: (lang) {
                                if (!currentDetails.languages.contains(lang)) {
                                  final updated = [
                                    ...currentDetails.languages,
                                    lang
                                  ];
                                  detailsNotifier.updateDetails(
                                    activeCatId,
                                    currentDetails.copyWith(languages: updated),
                                  );
                                }
                              },
                              onRemoveLanguage: (lang) {
                                final updated = currentDetails.languages
                                    .where((l) => l != lang)
                                    .toList();
                                detailsNotifier.updateDetails(
                                  activeCatId,
                                  currentDetails.copyWith(languages: updated),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Core Business Contact & Operating Hours Section
                          CoreBusinessContactSection(
                            workingDaysController: _workingDaysController,
                            workingHoursController: _workingHoursController,
                            contactNumberController: _contactNumberController,
                            whatsappNumberController: _whatsappNumberController,
                            emailController: _emailController,
                            sameAsContactNumber: _sameAsContactNumber,
                            onWorkingDaysChanged: (val) {
                              if (isFirstCategory) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(workingDays: val);
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(workingDays: val),
                              );
                            },
                            onWorkingHoursChanged: (val) {
                              if (isFirstCategory) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(workingHours: val);
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(workingHours: val),
                              );
                            },
                            onContactNumberChanged: (val) {
                              if (_sameAsContactNumber) {
                                _whatsappNumberController.value =
                                    TextEditingValue(
                                  text: val,
                                  selection: TextSelection.collapsed(
                                      offset: val.length),
                                );
                              }
                              if (isFirstCategory) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(
                                      contactNumber: val,
                                      whatsappNumber:
                                          _sameAsContactNumber ? val : null,
                                    );
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(
                                  contactNumber: val,
                                  whatsappNumber: _sameAsContactNumber
                                      ? val
                                      : _whatsappNumberController.text,
                                ),
                              );
                            },
                            onSameAsContactChanged: (val) {
                              setState(() {
                                _sameAsContactNumber = val;
                                if (_sameAsContactNumber) {
                                  _whatsappNumberController.value =
                                      TextEditingValue(
                                    text: _contactNumberController.text,
                                    selection: TextSelection.collapsed(
                                        offset: _contactNumberController
                                            .text.length),
                                  );
                                  if (isFirstCategory) {
                                    ref
                                        .read(sharedBusinessDetailsProvider
                                            .notifier)
                                        .updateFromCommonFields(
                                          whatsappNumber:
                                              _contactNumberController.text,
                                        );
                                  }
                                  detailsNotifier.updateDetails(
                                    activeCatId,
                                    currentDetails.copyWith(
                                        whatsappNumber:
                                            _contactNumberController.text),
                                  );
                                }
                              });
                            },
                            onWhatsappNumberChanged: (val) {
                              if (_sameAsContactNumber &&
                                  val != _contactNumberController.text) {
                                setState(() {
                                  _sameAsContactNumber = false;
                                });
                              }
                              if (isFirstCategory) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(
                                        whatsappNumber: val);
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(whatsappNumber: val),
                              );
                            },
                            onEmailChanged: (val) {
                              if (isFirstCategory) {
                                ref
                                    .read(
                                        sharedBusinessDetailsProvider.notifier)
                                    .updateFromCommonFields(email: val);
                              }
                              detailsNotifier.updateDetails(
                                activeCatId,
                                currentDetails.copyWith(email: val),
                              );
                            },
                          ),
                        ],

                        const SizedBox(height: 24),

                        if (!isPreviousBranchSubmitted && !isFromProfile) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppColors.warning.withAlpha(80)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline,
                                    size: 16, color: AppColors.warning),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Please submit details for ${unsubmittedPrecedingBranch.displayName} in ${_getCategoryTitle(activeCatId)} by clicking Continue first.',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Bottom Action Buttons (BACK & CONTINUE)
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _onBackPressed(activeCategories),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: AppColors.primary, width: 1.2),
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
                                text:
                                    isFromProfile ? 'SAVE CHANGES' : 'CONTINUE',
                                height: 46,
                                borderRadius: 12,
                                isLoading: _isSubmitting,
                                icon: const Icon(
                                  AppIcons.arrowForward,
                                  size: 18,
                                  color: AppColors.textWhite,
                                ),
                                onPressed: (_isSubmitting ||
                                        (!isFromProfile &&
                                            !isPreviousBranchSubmitted))
                                    ? null
                                    : () =>
                                        _onContinuePressed(activeCategories),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequiredLabel(String label) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 3,
      runSpacing: 1,
      children: [
        Text(
          label,
          style:
              AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Text(
          '*',
          style: TextStyle(
              color: AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildOptionalLabel(String text) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 1,
      children: [
        Text(
          text,
          style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
              .copyWith(fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
        Text(
          '(Optional)',
          style: AppTextStyles.caption(color: AppColors.textSecondary)
              .copyWith(fontSize: 10.5),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
          .copyWith(fontSize: 12),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
            .copyWith(fontSize: 11.5),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
