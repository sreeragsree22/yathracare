import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yathracare_provider/core/utils/service_photo_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/stepper_header.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class ServicesPhotosScreen extends ConsumerStatefulWidget {
  const ServicesPhotosScreen({super.key});

  @override
  ConsumerState<ServicesPhotosScreen> createState() =>
      _ServicesPhotosScreenState();
}

class _ServicesPhotosScreenState extends ConsumerState<ServicesPhotosScreen> {
  final TextEditingController _customServiceController =
      TextEditingController();
  static const int _maxPhotosLimit = 5;

  List<ServiceCatalogItemModel> _localServices = [];
  final Map<String, List<ServiceCatalogItemModel>> _branchServices = {};
  bool _isSubmitting = false;
  final Map<String, String> _selectedBranchForPhotos = {};
  String? _activeBranchId;
  final ScrollController _scrollController = ScrollController();

  bool _doesNotNeedServiceList(String catId) {
    final normalized = ServiceIdentifiers.normalize(catId);
    return normalized == ServiceIdentifiers.marketplace ||
        normalized == ServiceIdentifiers.evCharging ||
        normalized == ServiceIdentifiers.vehicleDetailing ||
        normalized == ServiceIdentifiers.fuel ||
        normalized == ServiceIdentifiers.taxiService ||
        normalized == ServiceIdentifiers.rental ||
        normalized == 'car_bike_rentals';
  }

  /// Filters and deduplicates branches to return only those eligible
  /// (having at least one enabled service category matching the active business types).
  List<BranchModel> _getEligibleBranches(
    List<BranchModel> allBranches,
    Set<String> selectedBusinessTypes,
  ) {
    final activeBusinessTypes = selectedBusinessTypes
        .where((b) => b != 'mechanic')
        .map((b) => ServiceIdentifiers.normalize(b))
        .where((b) => b.isNotEmpty)
        .toSet();

    final seenIds = <String>{};
    final eligible = <BranchModel>[];

    // Priority sort: primary branch first, then server branches (with status/createdAt), then others
    final sortedBranches = List<BranchModel>.from(allBranches);
    sortedBranches.sort((a, b) {
      if (a.isPrimary && !b.isPrimary) return -1;
      if (!a.isPrimary && b.isPrimary) return 1;
      final aIsServer = (a.status != null || a.createdAt != null);
      final bIsServer = (b.status != null || b.createdAt != null);
      if (aIsServer && !bIsServer) return -1;
      if (!aIsServer && bIsServer) return 1;
      return 0;
    });

    for (final branch in sortedBranches) {
      final bId = branch.id.trim();
      if (bId.isEmpty) continue;
      // Prevent duplicate branch entries strictly by ID
      if (!seenIds.add(bId)) continue;

      final normalizedBranchCategories = branch.enabledServiceCategoryIds
          .map((c) => ServiceIdentifiers.normalize(c))
          .where((c) => c.isNotEmpty && c != 'mechanic')
          .toSet();

      final hasActiveCategory = activeBusinessTypes.isNotEmpty
          ? normalizedBranchCategories
              .any((cat) => activeBusinessTypes.contains(cat))
          : normalizedBranchCategories.isNotEmpty;

      // Primary and sub-branches appear only if they have >= 1 enabled service
      if (hasActiveCategory) {
        eligible.add(branch);
      }
    }

    return eligible;
  }

  String _getCategoryTitle(String catId) {
    switch (catId) {
      case 'workshop':
        return 'Workshop';
      case 'ev_charging':
        return 'EV Charging';
      case 'fuel':
        return 'Fuel Station';
      case 'vehicle_detailing':
        return 'Vehicle Detailing';
      case 'pesticide':
        return 'Pesticide';
      default:
        return catId
            .replaceAll('_', ' ')
            .split(' ')
            .map((w) => w.isNotEmpty
                ? '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}'
                : '')
            .join(' ');
    }
  }

  bool _computeHasSelection({
    required List<BranchModel> eligibleBranches,
    required Set<String> selectedBusinessTypes,
    String? categoryId,
  }) {
    if (eligibleBranches.isEmpty) return false;

    final activeId = _activeBranchId ?? eligibleBranches.first.id;
    final activeBranch = eligibleBranches.firstWhere(
      (b) => b.id == activeId,
      orElse: () => eligibleBranches.first,
    );

    final List<String> categoriesToCheck;
    if (categoryId != null && categoryId.isNotEmpty) {
      categoriesToCheck = [ServiceIdentifiers.normalize(categoryId)];
    } else {
      final activeBusinessTypes = selectedBusinessTypes
          .where((b) => b != 'mechanic')
          .map((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toSet();

      final branchCategories = activeBranch.enabledServiceCategoryIds
          .map((c) => ServiceIdentifiers.normalize(c))
          .where((c) => c.isNotEmpty && c != 'mechanic')
          .toSet()
          .toList();

      if (activeBusinessTypes.isNotEmpty) {
        final matching = branchCategories
            .where((c) => activeBusinessTypes.contains(c))
            .toList();
        categoriesToCheck = matching.isNotEmpty ? matching : branchCategories;
      } else {
        categoriesToCheck = branchCategories.isNotEmpty
            ? branchCategories
            : [ServiceIdentifiers.workshop];
      }
    }

    if (categoriesToCheck.isEmpty) return false;

    final serviceCatalogTypes =
        categoriesToCheck.where((b) => !_doesNotNeedServiceList(b)).toList();

    // If all enabled services for this branch don't need service checklist (e.g. fuel, towing, rentals),
    // then service catalog selection is not required to advance.
    if (serviceCatalogTypes.isEmpty) return true;

    final currentServices = _branchServices[activeBranch.id] ?? _localServices;
    return currentServices.any((s) =>
        s.isSelected &&
        (serviceCatalogTypes
                .contains(ServiceIdentifiers.normalize(s.categoryId)) ||
            s.categoryId == 'custom'));
  }

  Set<String> _getEffectiveSelectedTypes() {
    final args = mounted ? ModalRoute.of(context)?.settings.arguments : null;
    final bool isAddNew = (args is Map && args['isAddNewService'] == true);
    if (isAddNew) {
      if (args is Map && args['selectedServiceCategories'] is List) {
        final list = (args['selectedServiceCategories'] as List)
            .map((e) => ServiceIdentifiers.normalize(e.toString()))
            .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
            .toSet();
        if (list.isNotEmpty) return list;
      }
      final selected = ref.read(selectedBusinessTypesProvider);
      if (selected.isNotEmpty) {
        final norm = selected
            .map((e) => ServiceIdentifiers.normalize(e))
            .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
            .toSet();
        if (norm.isNotEmpty) return norm;
      }
      final String? initialCat =
          (args is Map && args['initialServiceCategory'] is String)
              ? args['initialServiceCategory'] as String
              : null;
      if (initialCat != null && initialCat.isNotEmpty) {
        return {ServiceIdentifiers.normalize(initialCat)};
      }
    }
    return ref.read(selectedBusinessTypesProvider);
  }

  bool get _hasSelection {
    final selectedBusinessTypes = _getEffectiveSelectedTypes();
    final allBranches = ref.read(branchesProvider);
    final eligibleBranches =
        _getEligibleBranches(allBranches, selectedBusinessTypes);
    return _computeHasSelection(
      eligibleBranches: eligibleBranches,
      selectedBusinessTypes: selectedBusinessTypes,
    );
  }

  /// Checks if a photo path represents a valid, usable photo
  /// (either a remote URL, server path, or locally processed existing file).
  bool _isValidPhotoPath(String p) {
    if (p.isEmpty || p.startsWith('Photo ')) return false;
    if (p.startsWith('http://') || p.startsWith('https://')) return true;
    if (p.startsWith('provider_photos/') || p.startsWith('storage/'))
      return true;
    if (p.startsWith('/storage/') ||
        p.startsWith('/data/') ||
        p.contains('app_flutter') ||
        p.contains('cache')) {
      return true;
    }
    try {
      final cleanPath =
          p.startsWith('file://') ? p.replaceFirst('file://', '') : p;
      return File(cleanPath).existsSync();
    } catch (_) {
      return true;
    }
  }

  /// Checks whether service categories for a given branch
  /// have at least one valid work photo uploaded or selected.
  /// If [categoryId] is specified, checks only that category.
  bool _hasValidWorkPhotosForBranch(String branchId, {String? categoryId}) {
    final allBranches = ref.read(branchesProvider);
    final branchMatch = allBranches.where((b) => b.id == branchId);
    final branch = branchMatch.isNotEmpty ? branchMatch.first : null;
    final isPrimary = branch?.isPrimary ?? (branchId == 'branch_1');

    final workPhotoPathsMap = ref.read(businessWorkPhotoPathsProvider);
    final workPhotosMap = ref.read(businessWorkPhotosProvider);

    final List<String> categoriesToCheck;
    if (categoryId != null && categoryId.isNotEmpty) {
      categoriesToCheck = [ServiceIdentifiers.normalize(categoryId)];
    } else {
      final selectedBusinessTypes = _getEffectiveSelectedTypes();
      final activeTypes = selectedBusinessTypes
          .where((b) => b != 'mechanic')
          .map((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toList();
      final List<String> businessList =
          activeTypes.isEmpty ? [ServiceIdentifiers.workshop] : activeTypes;

      final enabledCategories = (branch != null)
          ? branch.enabledServiceCategoryIds
              .map((c) => ServiceIdentifiers.normalize(c))
              .where((cat) => businessList.contains(cat))
              .toList()
          : businessList;

      categoriesToCheck =
          enabledCategories.isNotEmpty ? enabledCategories : businessList;
    }

    for (final cat in categoriesToCheck) {
      final workKey = '$branchId:$cat';
      final legacyWorkKey = '$branchId:repair';
      final list = workPhotoPathsMap[workKey] ??
          (isPrimary ? workPhotoPathsMap[cat] : null) ??
          workPhotoPathsMap[legacyWorkKey] ??
          workPhotosMap[workKey] ??
          (isPrimary ? workPhotosMap[cat] : null) ??
          workPhotosMap[legacyWorkKey] ??
          const <String>[];

      final hasValid = list.any(_isValidPhotoPath);
      if (!hasValid) {
        return false;
      }
    }
    return true;
  }

  /// Checks whether service categories for a given branch
  /// have at least one valid main photo uploaded or selected.
  /// If [categoryId] is specified, checks only that category.
  bool _hasValidMainPhotoForBranch(String branchId, {String? categoryId}) {
    final allBranches = ref.read(branchesProvider);
    final branchMatch = allBranches.where((b) => b.id == branchId);
    final branch = branchMatch.isNotEmpty ? branchMatch.first : null;
    final isPrimary = branch?.isPrimary ?? (branchId == 'branch_1');

    final mainPhotoPathsMap = ref.read(businessMainPhotoPathsProvider);
    final mainPhotosBoolMap = ref.read(businessMainPhotosProvider);

    final List<String> categoriesToCheck;
    if (categoryId != null && categoryId.isNotEmpty) {
      categoriesToCheck = [ServiceIdentifiers.normalize(categoryId)];
    } else {
      final selectedBusinessTypes = _getEffectiveSelectedTypes();
      final activeTypes = selectedBusinessTypes
          .where((b) => b != 'mechanic')
          .map((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toList();
      final List<String> businessList =
          activeTypes.isEmpty ? [ServiceIdentifiers.workshop] : activeTypes;

      final enabledCategories = (branch != null)
          ? branch.enabledServiceCategoryIds
              .map((c) => ServiceIdentifiers.normalize(c))
              .where((cat) => businessList.contains(cat))
              .toList()
          : businessList;

      categoriesToCheck =
          enabledCategories.isNotEmpty ? enabledCategories : businessList;
    }

    for (final cat in categoriesToCheck) {
      final mainKey = '$branchId:$cat';
      final path = mainPhotoPathsMap[mainKey] ??
          (isPrimary ? mainPhotoPathsMap[cat] : null);
      final hasSelected = mainPhotosBoolMap[mainKey] == true ||
          (isPrimary && mainPhotosBoolMap[cat] == true);
      if (path != null && _isValidPhotoPath(path)) {
        continue;
      }
      if (hasSelected && path != null && path.trim().isNotEmpty) {
        continue;
      }
      return false;
    }
    return true;
  }

  void _switchBranch(
    String targetBranchId,
    List<ServiceCatalogItemModel> catalogItems, {
    bool allowUnvalidated = false,
    String? categoryId,
  }) {
    if (_activeBranchId == targetBranchId) return;

    // Validate main photo and work photos for the current active branch before allowing switch to another branch
    if (!allowUnvalidated && _activeBranchId != null) {
      final allBranches = ref.read(branchesProvider);
      final currentBranch = allBranches.firstWhere(
        (b) => b.id == _activeBranchId,
        orElse: () => BranchModel(id: _activeBranchId!, name: 'Current Branch'),
      );
      if (!_hasValidMainPhotoForBranch(_activeBranchId!, categoryId: categoryId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please upload a main photo for ${currentBranch.name} before switching branches.',
            ),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
      if (!_hasValidWorkPhotosForBranch(_activeBranchId!,
          categoryId: categoryId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please upload at least one work photo for ${currentBranch.name} before switching branches.',
            ),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
    }

    // 1. Save current active branch services before leaving it
    if (_activeBranchId != null) {
      _branchServices[_activeBranchId!] =
          List<ServiceCatalogItemModel>.from(_localServices);
      final updatedMap = Map<String, List<ServiceCatalogItemModel>>.from(
        ref.read(branchServicesProvider),
      );
      updatedMap[_activeBranchId!] =
          List<ServiceCatalogItemModel>.from(_localServices);
      ref.read(branchServicesProvider.notifier).state = updatedMap;
    }

    // 2. Switch to target branch and restore its services cleanly
    setState(() {
      _activeBranchId = targetBranchId;
      if (_branchServices.containsKey(targetBranchId) &&
          _branchServices[targetBranchId]!.isNotEmpty) {
        _localServices = List<ServiceCatalogItemModel>.from(
            _branchServices[targetBranchId]!);
      } else {
        final fresh = catalogItems.map((e) => e.copyWith()).toList();
        _branchServices[targetBranchId] = fresh;
        _localServices = fresh;
      }
    });

    ref.read(selectedServicesProvider.notifier).state = _localServices;
  }

  @override
  void dispose() {
    _customServiceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleService(int index) {
    final activeId = _activeBranchId ?? 'branch_1';
    final services = _branchServices[activeId] ?? _localServices;
    if (index >= 0 && index < services.length) {
      setState(() {
        services[index] = services[index].copyWith(
          isSelected: !services[index].isSelected,
        );
        _branchServices[activeId] = services;
        _localServices = services;
      });
      final updatedMap = Map<String, List<ServiceCatalogItemModel>>.from(
          ref.read(branchServicesProvider));
      updatedMap[activeId] = services;
      ref.read(branchServicesProvider.notifier).state = updatedMap;
      ref.read(selectedServicesProvider.notifier).state = services;
    }
  }

  Future<void> _showImageSourceActionSheet({
    required String title,
    required ValueChanged<ImageSource> onSourceSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      AppTextStyles.headingSmall(color: AppColors.textPrimary)
                          .copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.camera_alt_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    'Take Photo with Camera',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Capture a new photo using device camera',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onSourceSelected(ImageSource.camera);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.photo_library_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    'Choose from Gallery',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Select existing images from device storage',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onSourceSelected(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAndSetMainPhoto(String bType, [String? branchId]) async {
    final branches = ref.read(branchesProvider);
    final bId = branchId ??
        _selectedBranchForPhotos[bType] ??
        _activeBranchId ??
        (branches.isNotEmpty ? branches.first.id : 'branch_1');
    final key = '$bId:$bType';
    final isPrimary =
        branches.any((b) => b.id == bId && b.isPrimary) || bId == 'branch_1';

    await _showImageSourceActionSheet(
      title: 'Select Storefront Main Photo',
      onSourceSelected: (source) async {
        try {
          final picker = ImagePicker();
          final XFile? pickedFile = await picker.pickImage(
            source: source,
            maxWidth: 2400,
            maxHeight: 2400,
          );

          if (pickedFile == null) {
            // User cancelled - do not create fake entry
            return;
          }

          final rawFile = File(pickedFile.path);
          final processed = await ServicePhotoHelper.validateAndProcessPhoto(
            rawFile,
            originalFilename: pickedFile.name,
          );

          final currentPaths = Map<String, String>.from(
              ref.read(businessMainPhotoPathsProvider));
          currentPaths[key] = processed.file.path;
          if (isPrimary) {
            currentPaths[bType] = processed.file.path;
          }
          ref.read(businessMainPhotoPathsProvider.notifier).state =
              currentPaths;

          final currentBoolMap =
              Map<String, bool>.from(ref.read(businessMainPhotosProvider));
          currentBoolMap[key] = true;
          ref.read(businessMainPhotosProvider.notifier).state = currentBoolMap;

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Main photo selected: ${pickedFile.name} (${ServicePhotoHelper.formatBytes(processed.finalSizeBytes)})',
                ),
                backgroundColor: AppColors.success,
              ),
            );
          }
        } on PhotoValidationException catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(e.message), backgroundColor: AppColors.error),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to select photo: ${e.toString()}'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      },
    );
  }

  void _removeMainPhoto(String bType, [String? branchId]) {
    final branches = ref.read(branchesProvider);
    final bId = branchId ??
        _selectedBranchForPhotos[bType] ??
        _activeBranchId ??
        (branches.isNotEmpty ? branches.first.id : 'branch_1');
    final key = '$bId:$bType';

    final currentPaths =
        Map<String, String>.from(ref.read(businessMainPhotoPathsProvider));
    currentPaths.remove(key);
    ref.read(businessMainPhotoPathsProvider.notifier).state = currentPaths;

    final currentBoolMap =
        Map<String, bool>.from(ref.read(businessMainPhotosProvider));
    currentBoolMap[key] = false;
    ref.read(businessMainPhotosProvider.notifier).state = currentBoolMap;
  }

  Future<void> _pickAndAddWorkPhotos(String bType, [String? branchId]) async {
    final branches = ref.read(branchesProvider);
    final bId = branchId ??
        _selectedBranchForPhotos[bType] ??
        _activeBranchId ??
        (branches.isNotEmpty ? branches.first.id : 'branch_1');
    final key = '$bId:$bType';
    final isPrimary =
        branches.any((b) => b.id == bId && b.isPrimary) || bId == 'branch_1';

    final currentPathsMap = Map<String, List<String>>.from(
        ref.read(businessWorkPhotoPathsProvider));
    final currentList = List<String>.from(
      (currentPathsMap[key] ??
              (isPrimary ? currentPathsMap[bType] : null) ??
              ref.read(businessWorkPhotosProvider)[key] ??
              (isPrimary
                  ? ref.read(businessWorkPhotosProvider)[bType]
                  : null) ??
              const <String>[])
          .where((p) => !p.startsWith('Photo ') && p.isNotEmpty),
    );

    if (currentList.length >= _maxPhotosLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 5 work photos limit reached'),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    await _showImageSourceActionSheet(
      title: 'Add Work Photo(s)',
      onSourceSelected: (source) async {
        try {
          final picker = ImagePicker();
          final List<XFile> pickedList = [];

          if (source == ImageSource.gallery) {
            final picked = await picker.pickMultiImage(
              maxWidth: 2400,
              maxHeight: 2400,
            );
            if (picked.isEmpty) return;
            final remainingSlots = _maxPhotosLimit - currentList.length;
            pickedList.addAll(picked.take(remainingSlots));
          } else {
            final picked = await picker.pickImage(
              source: ImageSource.camera,
              maxWidth: 2400,
              maxHeight: 2400,
            );
            if (picked == null) return;
            pickedList.add(picked);
          }

          int addedCount = 0;
          for (final xFile in pickedList) {
            try {
              final rawFile = File(xFile.path);
              final processed =
                  await ServicePhotoHelper.validateAndProcessPhoto(
                rawFile,
                originalFilename: xFile.name,
              );
              currentList.add(processed.file.path);
              addedCount++;
            } catch (err) {
              debugPrint(
                  '[ServicePhotos] Failed to process work photo ${xFile.name}: $err');
            }
          }

          if (addedCount > 0) {
            currentPathsMap[key] = currentList;
            ref.read(businessWorkPhotoPathsProvider.notifier).state =
                currentPathsMap;

            final currentPhotosMap = Map<String, List<String>>.from(
                ref.read(businessWorkPhotosProvider));
            currentPhotosMap[key] = currentList;
            ref.read(businessWorkPhotosProvider.notifier).state =
                currentPhotosMap;

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added $addedCount work photo(s) successfully'),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          }
        } on PhotoValidationException catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(e.message), backgroundColor: AppColors.error),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Failed to add work photo: $e'),
                  backgroundColor: AppColors.error),
            );
          }
        }
      },
    );
  }

  Future<void> _replaceWorkPhoto(String bType, int index,
      [String? branchId]) async {
    final branches = ref.read(branchesProvider);
    final bId = branchId ??
        _selectedBranchForPhotos[bType] ??
        _activeBranchId ??
        (branches.isNotEmpty ? branches.first.id : 'branch_1');
    final key = '$bId:$bType';
    final isPrimary =
        branches.any((b) => b.id == bId && b.isPrimary) || bId == 'branch_1';

    final currentPathsMap = Map<String, List<String>>.from(
        ref.read(businessWorkPhotoPathsProvider));
    final currentList = List<String>.from(
      (currentPathsMap[key] ??
              (isPrimary ? currentPathsMap[bType] : null) ??
              ref.read(businessWorkPhotosProvider)[key] ??
              (isPrimary
                  ? ref.read(businessWorkPhotosProvider)[bType]
                  : null) ??
              const <String>[])
          .where((p) => !p.startsWith('Photo ') && p.isNotEmpty),
    );

    if (index < 0 || index >= currentList.length) return;

    await _showImageSourceActionSheet(
      title: 'Replace Work Photo',
      onSourceSelected: (source) async {
        try {
          final picker = ImagePicker();
          final XFile? picked = await picker.pickImage(
            source: source,
            maxWidth: 2400,
            maxHeight: 2400,
          );
          if (picked == null) return;

          final rawFile = File(picked.path);
          final processed = await ServicePhotoHelper.validateAndProcessPhoto(
            rawFile,
            originalFilename: picked.name,
          );

          currentList[index] = processed.file.path;
          currentPathsMap[key] = currentList;
          ref.read(businessWorkPhotoPathsProvider.notifier).state =
              currentPathsMap;

          final currentPhotosMap = Map<String, List<String>>.from(
              ref.read(businessWorkPhotosProvider));
          currentPhotosMap[key] = currentList;
          ref.read(businessWorkPhotosProvider.notifier).state =
              currentPhotosMap;

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Work photo replaced successfully'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Failed to replace photo: $e'),
                  backgroundColor: AppColors.error),
            );
          }
        }
      },
    );
  }

  void _removeWorkPhoto(String bType, int index, [String? branchId]) {
    final branches = ref.read(branchesProvider);
    final bId = branchId ??
        _selectedBranchForPhotos[bType] ??
        _activeBranchId ??
        (branches.isNotEmpty ? branches.first.id : 'branch_1');
    final key = '$bId:$bType';
    final isPrimary =
        branches.any((b) => b.id == bId && b.isPrimary) || bId == 'branch_1';

    final currentPathsMap = Map<String, List<String>>.from(
        ref.read(businessWorkPhotoPathsProvider));
    final currentList = List<String>.from(
      (currentPathsMap[key] ??
              (isPrimary ? currentPathsMap[bType] : null) ??
              ref.read(businessWorkPhotosProvider)[key] ??
              (isPrimary
                  ? ref.read(businessWorkPhotosProvider)[bType]
                  : null) ??
              const <String>[])
          .where((p) => !p.startsWith('Photo ') && p.isNotEmpty),
    );

    if (index >= 0 && index < currentList.length) {
      currentList.removeAt(index);
      currentPathsMap[key] = currentList;
      ref.read(businessWorkPhotoPathsProvider.notifier).state = currentPathsMap;

      final currentPhotosMap =
          Map<String, List<String>>.from(ref.read(businessWorkPhotosProvider));
      currentPhotosMap[key] = currentList;
      ref.read(businessWorkPhotosProvider.notifier).state = currentPhotosMap;
    }
  }

  void _showPhotoPreviewDialog(
    BuildContext context,
    String path, {
    VoidCallback? onReplace,
    VoidCallback? onDelete,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title:
                    const Text('Photo Preview', style: TextStyle(fontSize: 15)),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              Container(
                constraints:
                    const BoxConstraints(maxHeight: 350, maxWidth: 350),
                color: Colors.black,
                child: Center(
                  child: InteractiveViewer(
                    child: _buildPhotoThumbnail(path),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (onReplace != null)
                      TextButton.icon(
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Replace'),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onReplace();
                        },
                      ),
                    if (onDelete != null)
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: AppColors.error),
                        label: const Text('Delete',
                            style: TextStyle(color: AppColors.error)),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onDelete();
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotoThumbnail(String path, {double? width, double? height}) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholderPhoto(width, height),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      );
    }
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholderPhoto(width, height),
      );
    }
    return _buildPlaceholderPhoto(width, height);
  }

  Widget _buildPlaceholderPhoto([double? width, double? height]) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF0F4FA),
      child: const Center(
        child: Icon(Icons.broken_image_outlined,
            color: AppColors.textHint, size: 24),
      ),
    );
  }

  void _showAddCustomServiceDialog(String categoryId) {
    _customServiceController.clear();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Add Custom Service',
            style: AppTextStyles.headingSmall(color: AppColors.textPrimary),
          ),
          content: TextField(
            controller: _customServiceController,
            style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter service name (e.g. Wheel Balancing)',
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
                final String text = _customServiceController.text.trim();
                if (text.isNotEmpty) {
                  final activeId = _activeBranchId ?? 'branch_1';
                  final services = _branchServices[activeId] ?? _localServices;
                  final newItem = ServiceCatalogItemModel(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    title: text,
                    iconSvgPath: AppIcons.defaultServiceSvg,
                    categoryId: categoryId,
                    isSelected: true,
                  );
                  setState(() {
                    services.add(newItem);
                    _branchServices[activeId] = services;
                    _localServices = services;
                  });
                  final updatedMap =
                      Map<String, List<ServiceCatalogItemModel>>.from(
                          ref.read(branchServicesProvider));
                  updatedMap[activeId] = services;
                  ref.read(branchServicesProvider.notifier).state = updatedMap;
                  ref.read(selectedServicesProvider.notifier).state = services;
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _onContinuePressed([List<String>? passedCategories]) async {
    if (_isSubmitting) return;

    final selectedBusinessTypes = _getEffectiveSelectedTypes();
    final allBranches = ref.read(branchesProvider);
    final eligibleBranches =
        _getEligibleBranches(allBranches, selectedBusinessTypes);

    if (eligibleBranches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No eligible branches found with enabled services.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_hasSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one service to proceed'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Save active branch local state before submission
    final activeId = _activeBranchId ?? eligibleBranches.first.id;
    _branchServices[activeId] = List.from(_localServices);
    final updatedMap = Map<String, List<ServiceCatalogItemModel>>.from(
        ref.read(branchServicesProvider));
    updatedMap[activeId] = List.from(_localServices);
    ref.read(branchServicesProvider.notifier).state = updatedMap;
    ref.read(selectedServicesProvider.notifier).state = _localServices;

    final activeTypes = selectedBusinessTypes
        .where((b) => b != 'mechanic')
        .map((b) => ServiceIdentifiers.normalize(b))
        .toList();
    final List<String> businessList =
        activeTypes.isEmpty ? [ServiceIdentifiers.workshop] : activeTypes;

    // Validate that every eligible branch requiring catalog services has at least one selection
    for (final branch in eligibleBranches) {
      final catalogCategories = branch.enabledServiceCategoryIds
          .map((c) => ServiceIdentifiers.normalize(c))
          .where((cat) =>
              businessList.contains(cat) && !_doesNotNeedServiceList(cat))
          .toList();
      if (catalogCategories.isNotEmpty) {
        final bServices = _branchServices[branch.id] ?? const [];
        final hasBranchSelection = bServices.any((s) =>
            s.isSelected &&
            (catalogCategories
                    .contains(ServiceIdentifiers.normalize(s.categoryId)) ||
                s.categoryId == 'custom'));
        if (!hasBranchSelection) {
          setState(() {
            _activeBranchId = branch.id;
            _localServices = _branchServices[branch.id] ?? _localServices;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Please select at least one service for ${branch.name}.'),
              backgroundColor: AppColors.warning,
            ),
          );
          return;
        }
      }
    }

    // Validate that every eligible branch has at least one valid main photo
    for (final branch in eligibleBranches) {
      if (!_hasValidMainPhotoForBranch(branch.id)) {
        setState(() {
          _activeBranchId = branch.id;
          _localServices = _branchServices[branch.id] ?? _localServices;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please upload a main photo for ${branch.name} to proceed.'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
    }

    // Validate that every eligible branch has at least one valid work photo
    for (final branch in eligibleBranches) {
      if (!_hasValidWorkPhotosForBranch(branch.id)) {
        setState(() {
          _activeBranchId = branch.id;
          _localServices = _branchServices[branch.id] ?? _localServices;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Please upload at least one work photo for ${branch.name} to proceed.'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final repo = ref.read(onboardingRepositoryProvider);
      final mainPhotoPathsMap = ref.read(businessMainPhotoPathsProvider);
      final workPhotoPathsMap = ref.read(businessWorkPhotoPathsProvider);
      final workPhotosMap = ref.read(businessWorkPhotosProvider);

      for (final branch in eligibleBranches) {
        final bId = branch.id;
        final enabledCategories = branch.enabledServiceCategoryIds
            .map((c) => ServiceIdentifiers.normalize(c))
            .where((cat) => businessList.contains(cat))
            .toList();

        for (final bType in enabledCategories) {
          // Scope selected services to branch and category
          final List<ServiceCatalogItemModel> servicesForCat;
          if (_doesNotNeedServiceList(bType)) {
            servicesForCat = const [];
          } else {
            final branchServices = _branchServices[bId] ??
                (bId == _activeBranchId
                    ? _localServices
                    : const <ServiceCatalogItemModel>[]);
            servicesForCat = branchServices
                .where((s) =>
                    s.isSelected &&
                    (ServiceIdentifiers.normalize(s.categoryId) == bType ||
                        s.categoryId == 'custom'))
                .toList();
          }

          // Scope main photos for this branch and category using category-specific keys.
          // Strictly upload ONLY when user explicitly selected a local photo.
          // Never send placeholder, reuse old images, or send remote URLs.
          final Map<String, dynamic> branchMainPhotos = {};
          final mainKey = '$bId:$bType';
          final bool isExplicitlySelected =
              ref.read(businessMainPhotosProvider)[mainKey] == true;
          final candidatePath = mainPhotoPathsMap[mainKey];

          if (isExplicitlySelected &&
              candidatePath != null &&
              candidatePath.trim().isNotEmpty &&
              !candidatePath.startsWith('http') &&
              !candidatePath.startsWith('Photo ') &&
              File(candidatePath).existsSync()) {
            branchMainPhotos[mainKey] = candidatePath;
          }

          // Scope work photos for this branch and category using category-specific keys.
          // Filter to only upload newly added local files so Back + Continue never duplicates server URLs.
          final Map<String, dynamic> branchWorkPhotos = {};
          final workKey = '$bId:$bType';
          final legacyWorkKey = '$bId:repair';
          final rawWorkList = workPhotoPathsMap[workKey] ??
              workPhotoPathsMap[legacyWorkKey] ??
              workPhotosMap[workKey];
          if (rawWorkList != null) {
            final localWorkFiles = rawWorkList
                .where((p) =>
                    !p.startsWith('Photo ') &&
                    p.isNotEmpty &&
                    !p.startsWith('http://') &&
                    !p.startsWith('https://') &&
                    !p.startsWith('provider_photos/') &&
                    !p.startsWith('storage/'))
                .toList();
            if (localWorkFiles.isNotEmpty) {
              branchWorkPhotos[workKey] = localWorkFiles;
            }
          }

          final request = ServicesPhotosRequestModel(
            branchId: bId,
            categoryId: bType,
            selectedServices: servicesForCat,
            mainPhotos: branchMainPhotos,
            workPhotos: branchWorkPhotos,
          );

          final response = await repo.submitServicesAndPhotos(request);
          if (!response.success) {
            if (mounted) {
              setState(() {
                _isSubmitting = false;
              });
              final errMsg = response.message.isNotEmpty
                  ? response.message
                  : 'Failed to save services and photos for ${branch.name}.';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(errMsg),
                  backgroundColor: AppColors.error,
                ),
              );
            }
            return;
          }

          // Safe response photo handling: if server returns photo URLs, update local state
          if (response.data != null) {
            final data = response.data!;
            String extractCleanPhoto(dynamic item) {
              if (item == null) return '';
              if (item is Map) {
                final url = item['url']?.toString().trim();
                if (url != null && url.isNotEmpty) {
                  return ApiEndpoints.storageUrl(url);
                }
                final path = item['path']?.toString().trim();
                if (path != null && path.isNotEmpty) {
                  return ApiEndpoints.storageUrl(path);
                }
                return '';
              }
              final s = item.toString().trim();
              if (s.isEmpty || s.startsWith('{') || s.startsWith('Photo '))
                return '';
              return ApiEndpoints.storageUrl(s);
            }

            // Only update local main photo state if the user actually uploaded a main photo for this branch & category
            if (data.mainPhotos.isNotEmpty &&
                branchMainPhotos.containsKey(mainKey)) {
              final currentMainPaths = Map<String, String>.from(
                  ref.read(businessMainPhotoPathsProvider));
              for (final entry in data.mainPhotos.entries) {
                final clean = extractCleanPhoto(entry.value);
                if (clean.isNotEmpty) {
                  currentMainPaths[entry.key] = clean;
                  currentMainPaths['$bId:$bType'] = clean;
                }
              }
              ref.read(businessMainPhotoPathsProvider.notifier).state =
                  currentMainPaths;
            }
            if (data.workPhotos.isNotEmpty) {
              final currentWorkPaths = Map<String, List<String>>.from(
                  ref.read(businessWorkPhotoPathsProvider));
              for (final entry in data.workPhotos.entries) {
                final List<String> photos = [];
                if (entry.value is List) {
                  for (final it in entry.value as List) {
                    final clean = extractCleanPhoto(it);
                    if (clean.isNotEmpty && !photos.contains(clean)) {
                      photos.add(clean);
                    }
                  }
                } else {
                  final clean = extractCleanPhoto(entry.value);
                  if (clean.isNotEmpty && !photos.contains(clean)) {
                    photos.add(clean);
                  }
                }
                if (photos.isNotEmpty) {
                  currentWorkPaths[entry.key] = photos;
                  currentWorkPaths['$bId:$bType'] = photos;
                }
              }
              ref.read(businessWorkPhotoPathsProvider.notifier).state =
                  currentWorkPaths;
            }
          }
        }
      }

      if (mounted) {
        ref.invalidate(branchServicesPhotosProvider);
        ref.invalidate(onboardingCompleteDetailsProvider);
        ref.invalidate(dashboardResponseProvider);
        ref.invalidate(dashboardServicesProvider);
        final args = ModalRoute.of(context)?.settings.arguments;
        final bool isFromProfile = (args is Map && args['fromProfile'] == true);
        final bool isAddNew = (args is Map && args['isAddNewService'] == true);
        final String? initialCat =
            (args is Map && args['initialServiceCategory'] is String)
                ? args['initialServiceCategory'] as String
                : null;
        if (isFromProfile) {
          await ref
              .read(onboardingUpdateProvider.notifier)
              .updateOnboardingComplete(
                method: 'PATCH',
                branchId: _activeBranchId,
              );
          Navigator.of(context).pop();
        } else {
          final List<String> catsToPass = passedCategories ??
              (selectedBusinessTypes.isNotEmpty
                  ? selectedBusinessTypes.toList()
                  : (initialCat != null ? [initialCat] : ['workshop']));
          if (catsToPass.isNotEmpty) {
            ref.read(activeServiceTabProvider.notifier).state =
                catsToPass.first;
          }
          await Navigator.of(context).pushNamed(
            AppRouter.staffAvailability,
            arguments: <String, dynamic>{
              'isAddNewService': isAddNew,
              'initialServiceCategory': initialCat ??
                  (catsToPass.isNotEmpty ? catsToPass.first : null),
              'selectedServiceCategories': catsToPass,
              'initialBranchId': _activeBranchId,
            },
          );
        }
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for changes in business type selection so local services reset cleanly
    ref.listen<Set<String>>(selectedBusinessTypesProvider, (previous, next) {
      if (mounted) {
        setState(() {
          _branchServices.clear();
        });
      }
    });

    final catalogAsync = ref.watch(serviceCatalogProvider);
    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isFromProfile = (args is Map && args['fromProfile'] == true);
    final String? initialCat =
        (args is Map && args['initialServiceCategory'] is String)
            ? args['initialServiceCategory'] as String
            : null;

    final Set<String> selectedBusinessTypes = _getEffectiveSelectedTypes();
    final List<String> activeCategories = selectedBusinessTypes
        .where((b) => b != 'mechanic' && b != 'driver')
        .map((b) => ServiceIdentifiers.normalize(b))
        .where((b) => b.isNotEmpty)
        .toList();
    if (activeCategories.isEmpty &&
        initialCat != null &&
        initialCat.isNotEmpty) {
      activeCategories.add(ServiceIdentifiers.normalize(initialCat));
    } else if (activeCategories.isEmpty) {
      activeCategories.add(ServiceIdentifiers.workshop);
    }

    var activeCatId = ref.watch(activeServiceTabProvider);
    if (!activeCategories.contains(activeCatId)) {
      activeCatId =
          (initialCat != null && activeCategories.contains(initialCat))
              ? initialCat
              : activeCategories.first;
    }

    final int currentCatIndex = activeCategories.indexOf(activeCatId);
    final bool isLastCategory =
        currentCatIndex == (activeCategories.length - 1);
    final catTitle = _getCategoryTitle(activeCatId);

    final allBranches = ref.watch(branchesProvider);
    final targetBranches = allBranches
        .where((b) =>
            b.isPrimary || b.enabledServiceCategoryIds.contains(activeCatId))
        .toList();

    if (_activeBranchId == null ||
        !targetBranches.any((b) => b.id == _activeBranchId)) {
      _activeBranchId =
          targetBranches.isNotEmpty ? targetBranches.first.id : 'branch_1';
    }

    final activeBranch = targetBranches.firstWhere(
      (b) => b.id == _activeBranchId,
      orElse: () => targetBranches.isNotEmpty
          ? targetBranches.first
          : const BranchModel(id: 'branch_1', name: 'Main Branch'),
    );

    final int currentBranchIndex =
        targetBranches.indexWhere((b) => b.id == _activeBranchId);
    final bool isLastBranch = targetBranches.length <= 1 ||
        currentBranchIndex < 0 ||
        currentBranchIndex >= targetBranches.length - 1;

    final eligibleBranches =
        _getEligibleBranches(allBranches, selectedBusinessTypes);
    final mainPhotosMap = ref.watch(businessMainPhotosProvider);
    final workPhotosMap = ref.watch(businessWorkPhotosProvider);
    final mainPhotoPathsMap = ref.watch(businessMainPhotoPathsProvider);
    final workPhotoPathsMap = ref.watch(businessWorkPhotoPathsProvider);

    final completionMap = ref.watch(serviceCompletionMapProvider);
    final Map<String, bool> statusMap = {};
    for (final entry in completionMap.entries) {
      statusMap[entry.key] = entry.value.isServicesComplete;
    }

    return PopScope(
      canPop: !isFromProfile,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: true,
          bottom: false,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Top Header + 5-Step Stepper Bar
                Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.businessHeroGradient,
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppHeader(),
                      StepperHeader(currentStep: 3),
                      SizedBox(height: 6),
                    ],
                  ),
                ),

                // Service Tabs Navigation Bar
                ServiceNavigationTabsBar(
                  selectedCategoryIds: activeCategories.toSet(),
                  activeCategoryId: activeCatId,
                  completionStatusMap: statusMap,
                  onTabSelected: (newCatId) {
                    if (_activeBranchId != null) {
                      _branchServices[_activeBranchId!] =
                          List<ServiceCatalogItemModel>.from(_localServices);
                      final updatedMap =
                          Map<String, List<ServiceCatalogItemModel>>.from(
                        ref.read(branchServicesProvider),
                      );
                      updatedMap[_activeBranchId!] =
                          List<ServiceCatalogItemModel>.from(_localServices);
                      ref.read(branchServicesProvider.notifier).state =
                          updatedMap;
                    }
                    ref.read(activeServiceTabProvider.notifier).state =
                        newCatId;
                    final targetForNew = allBranches
                        .where((b) =>
                            b.isPrimary ||
                            b.enabledServiceCategoryIds.contains(newCatId))
                        .toList();
                    if (targetForNew.isNotEmpty &&
                        !targetForNew.any((b) => b.id == _activeBranchId)) {
                      setState(() {
                        _activeBranchId = targetForNew.first.id;
                      });
                    }
                    _scrollController.animateTo(0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut);
                  },
                ),

                // Main Content Body
                Container(
                  color: AppColors.background,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section Title Header
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$catTitle Services & Photos',
                            style: AppTextStyles.headingMedium(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Add the services you provide and photos for $catTitle',
                            style: AppTextStyles.bodySmall(
                                    color: AppColors.textSecondary)
                                .copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // SECTION: Services & Photos paired together per selected Business Type
                      catalogAsync.when(
                        data: (items) {
                          final savedBranchServices =
                              ref.watch(branchServicesProvider);

                          for (final b in eligibleBranches) {
                            if (savedBranchServices.containsKey(b.id) &&
                                savedBranchServices[b.id]!.isNotEmpty) {
                              // Merge existing branch services with catalog items:
                              // Preserve custom services and existing isSelected states
                              final existing = savedBranchServices[b.id]!;
                              final existingMap = {
                                for (final s in existing) s.id: s
                              };
                              final merged = <ServiceCatalogItemModel>[];

                              for (final item in items) {
                                if (existingMap.containsKey(item.id)) {
                                  merged.add(item.copyWith(
                                      isSelected:
                                          existingMap[item.id]!.isSelected));
                                } else {
                                  merged.add(item.copyWith());
                                }
                              }

                              // Keep custom services without duplicates
                              for (final s in existing) {
                                if ((s.id.startsWith('custom_') ||
                                        s.categoryId == 'custom') &&
                                    !merged.any((m) => m.id == s.id)) {
                                  merged.add(s);
                                }
                              }

                              _branchServices[b.id] = merged;
                            } else if (!_branchServices.containsKey(b.id) ||
                                _branchServices[b.id]!.isEmpty) {
                              _branchServices[b.id] =
                                  items.map((e) => e.copyWith()).toList();
                            }
                          }

                          if (eligibleBranches.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(24),
                              margin: const EdgeInsets.symmetric(vertical: 24),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.info_outline,
                                      size: 48, color: AppColors.textSecondary),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No Enabled Services',
                                    style: AppTextStyles.headingMedium(
                                            color: AppColors.textPrimary)
                                        .copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'No branches have services enabled. Please return to Business Details to enable services for your branch(es).',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    child: const Text(
                                        'Go Back to Business Details',
                                        style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            );
                          }

                          if (_activeBranchId == null ||
                              !targetBranches
                                  .any((b) => b.id == _activeBranchId)) {
                            _activeBranchId = targetBranches.first.id;
                          }
                          if (_branchServices.containsKey(_activeBranchId) &&
                              _branchServices[_activeBranchId]!.isNotEmpty) {
                            _localServices = _branchServices[_activeBranchId]!;
                          } else if (items.isNotEmpty) {
                            _branchServices[_activeBranchId!] =
                                items.map((e) => e.copyWith()).toList();
                            _localServices = _branchServices[_activeBranchId!]!;
                          }
                          final activeBranch = targetBranches.firstWhere(
                            (b) => b.id == _activeBranchId,
                            orElse: () => targetBranches.first,
                          );

                          final currentBranchId = activeBranch.id;
                          final locations = [
                            activeBranch.toLocationItemModel()
                          ];
                          final photoKey = '$currentBranchId:$activeCatId';
                          final isPrimary = activeBranch.isPrimary ||
                              currentBranchId == 'branch_1';
                          final mainPhotoPath = mainPhotoPathsMap[photoKey] ??
                              (isPrimary
                                  ? mainPhotoPathsMap[activeCatId]
                                  : null);
                          final isMainUploaded = mainPhotoPath != null &&
                              mainPhotoPath.isNotEmpty &&
                              !mainPhotoPath.startsWith('Photo ') &&
                              (mainPhotosMap[photoKey] == true ||
                                  (isPrimary &&
                                      mainPhotosMap[activeCatId] == true) ||
                                  mainPhotoPath.startsWith('http') ||
                                  _isValidPhotoPath(mainPhotoPath));
                          final rawWorkPhotos = workPhotoPathsMap[photoKey] ??
                              (isPrimary
                                  ? workPhotoPathsMap[activeCatId]
                                  : null) ??
                              workPhotosMap[photoKey] ??
                              (isPrimary ? workPhotosMap[activeCatId] : null) ??
                              const <String>[];
                          final workPhotos = rawWorkPhotos
                              .where((p) =>
                                  !p.startsWith('Photo ') && p.isNotEmpty)
                              .toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // TOP BRANCH BADGES
                              if (targetBranches.length > 1) ...[
                                Text(
                                  'Select Branch to Configure Services & Photos:',
                                  style: AppTextStyles.caption(
                                          color: AppColors.textSecondary)
                                      .copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (int i = 0;
                                          i < targetBranches.length;
                                          i++) ...[
                                        () {
                                          final b = targetBranches[i];
                                          final isSelected =
                                              _activeBranchId == b.id;
                                          return GestureDetector(
                                            onTap: () => _switchBranch(
                                                b.id, items,
                                                categoryId: activeCatId),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 7),
                                              margin: const EdgeInsets.only(
                                                  right: 8),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? AppColors.primary
                                                    : AppColors.surface,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? AppColors.primary
                                                      : AppColors.inputBorder,
                                                  width: isSelected ? 1.4 : 1,
                                                ),
                                                boxShadow: isSelected
                                                    ? [
                                                        BoxShadow(
                                                          color: AppColors
                                                              .primary
                                                              .withAlpha(40),
                                                          blurRadius: 4,
                                                          offset: const Offset(
                                                              0, 2),
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    b.isPrimary
                                                        ? Icons
                                                            .home_work_outlined
                                                        : Icons
                                                            .storefront_outlined,
                                                    size: 14,
                                                    color: isSelected
                                                        ? Colors.white
                                                        : (b.isPrimary
                                                            ? AppColors.primary
                                                            : AppColors
                                                                .textPrimary),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    b.name,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : AppColors
                                                              .textPrimary,
                                                    ),
                                                  ),
                                                  if (b.isPrimary) ...[
                                                    const SizedBox(width: 5),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 4,
                                                          vertical: 1.5),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? Colors.white
                                                                .withAlpha(50)
                                                            : AppColors.primary
                                                                .withAlpha(25),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                      ),
                                                      child: Text(
                                                        'HQ',
                                                        style: TextStyle(
                                                          fontSize: 9,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: isSelected
                                                              ? Colors.white
                                                              : AppColors
                                                                  .primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          );
                                        }(),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],

                              if (!_doesNotNeedServiceList(activeCatId)) ...[
                                _buildBusinessServiceCard(
                                  businessType: activeCatId,
                                  services: _localServices
                                      .where((s) =>
                                          ServiceIdentifiers.normalize(
                                                  s.categoryId) ==
                                              activeCatId ||
                                          s.categoryId == 'custom')
                                      .toList(),
                                  locations: locations,
                                ),
                                const SizedBox(height: 12),
                              ],
                              _buildBusinessPhotoUploadCard(
                                businessType: activeCatId,
                                selectedBranchId: currentBranchId,
                                mainPhotoPath: mainPhotoPath,
                                isMainUploaded: isMainUploaded,
                                workPhotos: workPhotos,
                                locations: locations,
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.all(30.0),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (err, stack) => Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Center(
                            child: Column(
                              children: [
                                const Text('Error loading services catalogue',
                                    style: TextStyle(color: AppColors.error)),
                                const SizedBox(height: 8),
                                TextButton.icon(
                                  onPressed: () =>
                                      ref.refresh(serviceCatalogProvider),
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Fixed Bottom Action Bar with Back & Continue buttons
        bottomNavigationBar: _buildFixedBottomBar(
          hasSelection: _computeHasSelection(
            eligibleBranches: targetBranches,
            selectedBusinessTypes: {activeCatId},
            categoryId: activeCatId,
          ),
          branches: targetBranches,
          catalogItems: catalogAsync.valueOrNull ?? const [],
          currentBranchIndex: currentBranchIndex,
          isLastBranch: isLastBranch,
          currentCatIndex: currentCatIndex,
          isLastCategory: isLastCategory,
          activeCategories: activeCategories,
          activeCatId: activeCatId,
          activeBranch: activeBranch,
        ),
      ),
    );
  }

  Widget _buildFixedBottomBar({
    required bool hasSelection,
    required List<BranchModel> branches,
    required List<ServiceCatalogItemModel> catalogItems,
    required int currentBranchIndex,
    required bool isLastBranch,
    required int currentCatIndex,
    required bool isLastCategory,
    required List<String> activeCategories,
    required String activeCatId,
    required BranchModel activeBranch,
  }) {
    if (branches.isEmpty) {
      return Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 10,
          bottom: MediaQuery.of(context).padding.bottom + 10,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary, width: 1.2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'BACK',
                    style: AppTextStyles.headingSmall(color: AppColors.primary)
                        .copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final String continueText =
        (isLastBranch && isLastCategory) ? 'CONTINUE' : 'NEXT';

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                final args = ModalRoute.of(context)?.settings.arguments;
                final bool isFromProfile =
                    (args is Map && args['fromProfile'] == true);
                if (isFromProfile) {
                  Navigator.of(context).pop();
                  return;
                }
                if (currentBranchIndex > 0) {
                  final prevBranch = branches[currentBranchIndex - 1];
                  _switchBranch(prevBranch.id, catalogItems,
                      allowUnvalidated: true);
                  _scrollController.animateTo(0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut);
                } else if (currentCatIndex > 0) {
                  final prevCat = activeCategories[currentCatIndex - 1];
                  ref.read(activeServiceTabProvider.notifier).state = prevCat;
                  final allBranches = ref.read(branchesProvider);
                  final prevBranches = allBranches
                      .where((b) =>
                          b.isPrimary ||
                          b.enabledServiceCategoryIds.contains(prevCat))
                      .toList();
                  if (prevBranches.isNotEmpty) {
                    setState(() {
                      _activeBranchId = prevBranches.last.id;
                      _localServices = _branchServices[_activeBranchId!] ??
                          catalogItems.map((e) => e.copyWith()).toList();
                    });
                  }
                  _scrollController.animateTo(0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut);
                } else {
                  Navigator.of(context).pop();
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 1.2),
                ),
                alignment: Alignment.center,
                child: Text(
                  'BACK',
                  style: AppTextStyles.headingSmall(color: AppColors.primary)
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
              text: continueText,
              height: 46,
              borderRadius: 12,
              isLoading: _isSubmitting,
              icon: const Icon(
                AppIcons.arrowForward,
                size: 18,
                color: AppColors.textWhite,
              ),
              onPressed: (!hasSelection || _isSubmitting)
                  ? null
                  : () {
                      // 1. Validate main photo and work photos for the current active branch and active category
                      if (!_hasValidMainPhotoForBranch(activeBranch.id, categoryId: activeCatId)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please upload a main photo for ${activeBranch.name} to proceed.',
                            ),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                        return;
                      }
                      if (!_hasValidWorkPhotosForBranch(activeBranch.id,
                          categoryId: activeCatId)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please upload at least one work photo for ${activeBranch.name} to proceed.',
                            ),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                        return;
                      }

                      // 2. Save current active branch services
                      if (_activeBranchId != null) {
                        _branchServices[_activeBranchId!] =
                            List<ServiceCatalogItemModel>.from(_localServices);
                        final updatedMap =
                            Map<String, List<ServiceCatalogItemModel>>.from(
                          ref.read(branchServicesProvider),
                        );
                        updatedMap[_activeBranchId!] =
                            List<ServiceCatalogItemModel>.from(_localServices);
                        ref.read(branchServicesProvider.notifier).state =
                            updatedMap;
                      }

                      // 3. Step forward: branch -> service -> submit/navigate
                      if (!isLastBranch &&
                          currentBranchIndex >= 0 &&
                          currentBranchIndex < branches.length - 1) {
                        // Advance to next branch offering this category
                        final nextBranch = branches[currentBranchIndex + 1];
                        _switchBranch(nextBranch.id, catalogItems,
                            allowUnvalidated: true);
                        _scrollController.animateTo(0,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Switched to ${nextBranch.name}'),
                            duration: const Duration(milliseconds: 900),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      } else if (!isLastCategory) {
                        // Advance to next selected service category!
                        final nextCat = activeCategories[currentCatIndex + 1];
                        ref.read(activeServiceTabProvider.notifier).state =
                            nextCat;
                        final allBranches = ref.read(branchesProvider);
                        final nextBranches = allBranches
                            .where((b) =>
                                b.isPrimary ||
                                b.enabledServiceCategoryIds.contains(nextCat))
                            .toList();
                        if (nextBranches.isNotEmpty) {
                          setState(() {
                            _activeBranchId = nextBranches.first.id;
                            _localServices =
                                _branchServices[_activeBranchId!] ??
                                    catalogItems
                                        .map((e) => e.copyWith())
                                        .toList();
                          });
                        }
                        _scrollController.animateTo(0,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Switched to ${_getCategoryTitle(nextCat)}'),
                            duration: const Duration(milliseconds: 900),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      } else {
                        // Last branch of last category: submit to backend API!
                        _onContinuePressed(activeCategories);
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessServiceCard({
    required String businessType,
    required List<ServiceCatalogItemModel> services,
    List<LocationItemModel> locations = const [],
  }) {
    final String formattedTitle =
        businessType.replaceAll('_', ' ').toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$formattedTitle Service List',
                      style: AppTextStyles.headingSmall(
                              color: AppColors.textPrimary)
                          .copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Select services provided for $formattedTitle',
                      style: AppTextStyles.bodySmall(
                              color: AppColors.textSecondary)
                          .copyWith(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (locations.length > 1) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF5FD),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBED4FA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.apartment_rounded,
                      size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Multi-Location Coverage: Selected services apply to all ${locations.length} branches (${locations.map((l) => l.name).join(', ')})',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (ServiceIdentifiers.isVehicleScrap(businessType)) ...[
            // Vehicle Scrap Services: clean list without icons or images to check
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = services[index];
                final int globalIndex =
                    _localServices.indexWhere((s) => s.id == item.id);
                final bool isSelected = item.isSelected;

                return GestureDetector(
                  onTap: () {
                    if (globalIndex != -1) {
                      _toggleService(globalIndex);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFEFF5FD)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.inputBorder,
                        width: isSelected ? 1.4 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(20),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: 1.2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: AppColors.textWhite,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.title,
                            style: AppTextStyles.bodyMedium(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ).copyWith(
                              fontSize: 12.5,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ] else ...[
            // Services Checkbox Grid (2 Columns, multi-select visual feedback)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.3,
              ),
              itemBuilder: (context, index) {
                final item = services[index];
                final int globalIndex =
                    _localServices.indexWhere((s) => s.id == item.id);
                final bool isSelected = item.isSelected;
                final bool isPuncture =
                    item.title.toLowerCase().contains('puncture');
                final bool isOilChange =
                    item.title.toLowerCase().contains('oil change');
                final String svgPath = isPuncture
                    ? AppIcons.tyreSvg
                    : (item.iconSvgPath ?? AppIcons.defaultServiceSvg);
                final double iconSize = isOilChange ? 14.0 : 18.0;

                return GestureDetector(
                  onTap: () {
                    if (globalIndex != -1) {
                      _toggleService(globalIndex);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFEFF5FD)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.inputBorder,
                        width: isSelected ? 1.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(25),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          svgPath,
                          width: iconSize,
                          height: iconSize,
                          fit: BoxFit.contain,
                          colorFilter: isSelected
                              ? const ColorFilter.mode(
                                  AppColors.primary, BlendMode.srcIn)
                              : null,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.build_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 2,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ).copyWith(
                              fontSize: 10,
                              height: 1.15,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: 1.2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: AppColors.textWhite,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _showAddCustomServiceDialog(businessType),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F7FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.badgeBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Add Another Service for $formattedTitle',
                    style: AppTextStyles.bodyMedium(color: AppColors.primary)
                        .copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getBranchName(List<LocationItemModel> locations, String branchId) {
    final match = locations.where((l) => l.id == branchId);
    return match.isNotEmpty ? match.first.name : 'Selected Location';
  }

  Widget _buildBusinessPhotoUploadCard({
    required String businessType,
    required String selectedBranchId,
    required String? mainPhotoPath,
    required bool isMainUploaded,
    required List<String> workPhotos,
    List<LocationItemModel> locations = const [],
  }) {
    final String formattedTitle =
        businessType.replaceAll('_', ' ').toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload $formattedTitle Photos',
                      style: AppTextStyles.headingSmall(
                              color: AppColors.textPrimary)
                          .copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Upload photos of your $formattedTitle business (Work photos required, Main photo optional)',
                      style: AppTextStyles.bodySmall(
                              color: AppColors.textSecondary)
                          .copyWith(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (locations.length > 1) ...[
            const SizedBox(height: 10),
            Text(
              'Select Branch to Manage Photos:',
              style: AppTextStyles.caption(color: AppColors.textSecondary)
                  .copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final loc in locations) ...[
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedBranchForPhotos[businessType] = loc.id;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: (_selectedBranchForPhotos[businessType] ??
                                      locations.first.id) ==
                                  loc.id
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: (_selectedBranchForPhotos[businessType] ??
                                        locations.first.id) ==
                                    loc.id
                                ? AppColors.primary
                                : AppColors.inputBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              loc.isPrimary
                                  ? Icons.home_work_outlined
                                  : Icons.storefront_outlined,
                              size: 13,
                              color: (_selectedBranchForPhotos[businessType] ??
                                          locations.first.id) ==
                                      loc.id
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              loc.name,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    (_selectedBranchForPhotos[businessType] ??
                                                locations.first.id) ==
                                            loc.id
                                        ? Colors.white
                                        : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFE),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 13, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Photos for ${_getBranchName(locations, _selectedBranchForPhotos[businessType] ?? locations.first.id)}: Upload facility, bay, and storefront photos.',
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (mainPhotoPath != null && mainPhotoPath.isNotEmpty) ...[
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.success, width: 1.5),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.5),
                    child: GestureDetector(
                      onTap: () => _showPhotoPreviewDialog(
                        context,
                        mainPhotoPath,
                        onReplace: () => _pickAndSetMainPhoto(
                            businessType, selectedBranchId),
                        onDelete: () =>
                            _removeMainPhoto(businessType, selectedBranchId),
                      ),
                      child: _buildPhotoThumbnail(mainPhotoPath),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: const BoxDecoration(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(8.5)),
                        gradient: LinearGradient(
                          colors: [Colors.black87, Colors.transparent],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: AppColors.success, size: 15),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'Main Storefront Photo Selected',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _pickAndSetMainPhoto(
                                businessType, selectedBranchId),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit,
                                      color: Colors.white, size: 12),
                                  SizedBox(width: 3),
                                  Text('Replace',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 10)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => _removeMainPhoto(
                                businessType, selectedBranchId),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            GestureDetector(
              onTap: () => _pickAndSetMainPhoto(businessType, selectedBranchId),
              child: Container(
                width: double.infinity,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isMainUploaded
                        ? AppColors.success
                        : AppColors.inputBorder,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        isMainUploaded
                            ? Icons.check_circle
                            : Icons.file_upload_outlined,
                        size: 18,
                        color: isMainUploaded
                            ? AppColors.success
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload $formattedTitle Main Photo * (Required)',
                      style:
                          AppTextStyles.bodySmall(color: AppColors.textPrimary)
                              .copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'JPG, PNG, WEBP (Max 5MB)',
                      style: AppTextStyles.bodySmall(color: AppColors.textHint)
                          .copyWith(
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Work Photos * (${workPhotos.length}/$_maxPhotosLimit Photos - At least 1 required)',
            style:
                AppTextStyles.bodySmall(color: AppColors.textPrimary).copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < workPhotos.length; i++) ...[
                  Stack(
                    children: [
                      Container(
                        width: 85,
                        height: 70,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFD),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: GestureDetector(
                            onTap: () => _showPhotoPreviewDialog(
                              context,
                              workPhotos[i],
                              onReplace: () => _replaceWorkPhoto(
                                  businessType, i, selectedBranchId),
                              onDelete: () => _removeWorkPhoto(
                                  businessType, i, selectedBranchId),
                            ),
                            child: _buildPhotoThumbnail(workPhotos[i]),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => _removeWorkPhoto(
                              businessType, i, selectedBranchId),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 10,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                ],
                if (workPhotos.length < _maxPhotosLimit)
                  GestureDetector(
                    onTap: () =>
                        _pickAndAddWorkPhotos(businessType, selectedBranchId),
                    child: Container(
                      width: 85,
                      height: 70,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.badgeBorder),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Add Photo',
                            style: TextStyle(
                              fontSize: 8.5,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
