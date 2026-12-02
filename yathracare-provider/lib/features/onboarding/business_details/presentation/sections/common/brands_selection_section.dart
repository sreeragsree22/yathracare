import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/vehicle_brand_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/dialogs/common/category_brands_picker_dialog.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/vehicle_brand_logo.dart';

/// Section for displaying and selecting supported/handled brands.
///
/// When [categoryGroups] are loaded from Super Admin, renders vehicles/brands
/// category-wise (up to 6 per category with a "View More" button opening a
/// searchable popup containing all brands in that category).
class BrandsSelectionSection extends StatelessWidget {
  final String title;
  final bool isRequired;
  final List<String> availableBrands;
  final List<String> selectedBrands;
  final ValueChanged<List<String>> onBrandsChanged;
  final VoidCallback onAddBrandTap;
  final bool showApplyToAllBranches;
  final bool applyToAllBranches;
  final ValueChanged<bool>? onApplyToAllBranchesChanged;

  // Dynamic category-wise catalog props
  final List<String> selectedVehicleCategories;
  final bool filterByVehicleCategories;
  final List<VehicleBrandCategoryGroup> categoryGroups;
  final bool isLoadingCatalog;

  static const int _inlineLimit = 6;

  const BrandsSelectionSection({
    super.key,
    this.title = 'Brands Supported / Handled',
    required this.isRequired,
    required this.availableBrands,
    required this.selectedBrands,
    required this.onBrandsChanged,
    required this.onAddBrandTap,
    this.showApplyToAllBranches = false,
    this.applyToAllBranches = false,
    this.onApplyToAllBranchesChanged,
    this.selectedVehicleCategories = const [],
    this.filterByVehicleCategories = false,
    this.categoryGroups = const [],
    this.isLoadingCatalog = false,
  });

  void _toggleBrand(String brandName) {
    final updated = List<String>.from(selectedBrands);
    if (updated.contains(brandName)) {
      updated.remove(brandName);
    } else {
      updated.add(brandName);
    }
    onBrandsChanged(updated);
  }

  void _openViewMoreDialog(
      BuildContext context, VehicleBrandCategoryGroup group) {
    showDialog(
      context: context,
      builder: (_) => CategoryBrandsPickerDialog(
        categoryName: group.name,
        brands: group.brands,
        initialSelectedBrands: selectedBrands,
        onApply: onBrandsChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<VehicleBrandCategoryGroup> visibleGroups;
    if (categoryGroups.isNotEmpty) {
      if (filterByVehicleCategories) {
        visibleGroups = VehicleBrandCatalogData.resolveMatchedCategories(
          categoryGroups,
          selectedVehicleCategories,
        );
      } else {
        visibleGroups =
            categoryGroups.where((g) => g.brands.isNotEmpty).toList();
      }
    } else {
      visibleGroups = const [];
    }

    final catalogBrandNames = <String>{};
    for (final g in visibleGroups) {
      for (final b in g.brands) {
        catalogBrandNames.add(b.name);
      }
    }
    final extraCustomBrands = <String>[
      ...selectedBrands.where((b) => !catalogBrandNames.contains(b)),
      if (visibleGroups.isEmpty)
        ...availableBrands.where((b) =>
            !catalogBrandNames.contains(b) && !selectedBrands.contains(b)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.verified_user_outlined,
                size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              title,
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 3),
              const Text('*',
                  style: TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
            ] else ...[
              const SizedBox(width: 4),
              Text(
                '(Optional)',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(
                  fontSize: 10.5,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        if (isLoadingCatalog && categoryGroups.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (categoryGroups.isNotEmpty &&
            filterByVehicleCategories &&
            visibleGroups.isEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: Text(
              selectedVehicleCategories.isEmpty
                  ? 'Select vehicle categories above to display vehicles/brands category-wise.'
                  : 'No catalog brands found for selected categories. You can add custom brands below.',
              style: AppTextStyles.caption(color: AppColors.textSecondary)
                  .copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(height: 8),
          _buildCustomAndAddRow(extraCustomBrands),
        ] else if (visibleGroups.isNotEmpty) ...[
          ...visibleGroups.map((group) {
            final displayed = group.brands.take(_inlineLimit).toList();
            final hasMore = group.brands.length > _inlineLimit;
            final groupNames = group.brands.map((b) => b.name).toSet();
            final selectedCountInGroup =
                selectedBrands.where((b) => groupNames.contains(b)).length;

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.name,
                          style: AppTextStyles.bodySmall(
                                  color: AppColors.textPrimary)
                              .copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: selectedCountInGroup > 0
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selectedCountInGroup > 0
                                ? AppColors.primary
                                : AppColors.inputBorder,
                          ),
                        ),
                        child: Text(
                          selectedCountInGroup > 0
                              ? '$selectedCountInGroup / ${group.brands.length} selected'
                              : '${group.brands.length} brands',
                          style: AppTextStyles.caption(
                            color: selectedCountInGroup > 0
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ).copyWith(
                              fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ...displayed.map((brand) {
                        final isSelected =
                            selectedBrands.contains(brand.name);
                        return _buildBrandChip(
                          label: brand.name,
                          logoUrl: brand.logoUrl,
                          isSelected: isSelected,
                          onTap: () => _toggleBrand(brand.name),
                        );
                      }),
                      if (hasMore)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openViewMoreDialog(context, group),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppColors.primary, width: 1.1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View More (${group.brands.length})',
                                  style: AppTextStyles.bodySmall(
                                          color: AppColors.primary)
                                      .copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(Icons.open_in_new_rounded,
                                    size: 12, color: AppColors.primary),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
          _buildCustomAndAddRow(extraCustomBrands),
        ] else ...[
          _buildCustomAndAddRow(
            availableBrands.isNotEmpty ? availableBrands : extraCustomBrands,
          ),
        ],
        if (showApplyToAllBranches) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              if (onApplyToAllBranchesChanged != null) {
                onApplyToAllBranchesChanged!(!applyToAllBranches);
              }
            },
            borderRadius: BorderRadius.circular(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 24,
                  width: 24,
                  child: Checkbox(
                    value: applyToAllBranches,
                    onChanged: (val) {
                      if (onApplyToAllBranchesChanged != null) {
                        onApplyToAllBranchesChanged!(val ?? false);
                      }
                    },
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    activeColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Apply to all branches',
                  style: AppTextStyles.caption(color: AppColors.textPrimary)
                      .copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCustomAndAddRow(List<String> brands) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        ...brands.map((brand) {
          final isSelected = selectedBrands.contains(brand);
          return _buildBrandChip(
            label: brand,
            logoUrl: '',
            isSelected: isSelected,
            onTap: () => _toggleBrand(brand),
          );
        }),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onAddBrandTap,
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
                  'Add Brand',
                  style: AppTextStyles.bodySmall(color: AppColors.primary)
                      .copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBrandChip({
    required String label,
    required String logoUrl,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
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
            if (logoUrl.isNotEmpty) ...[
              VehicleBrandLogo(
                logoUrl: logoUrl,
                brandName: label,
                size: 16,
              ),
              const SizedBox(width: 5),
            ],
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
}
