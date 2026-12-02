import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

class BranchChipSelector extends StatelessWidget {
  const BranchChipSelector({
    super.key,
    required this.branches,
    required this.selectedBranchId,
    required this.onBranchSelected,
  });

  final List<BranchModel> branches;
  final String selectedBranchId;
  final ValueChanged<String> onBranchSelected;

  @override
  Widget build(BuildContext context) {
    if (branches.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Branch',
            style: AppTextStyles.caption(color: AppColors.textSecondary)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: branches.map((branch) {
                final isSelected = branch.id == selectedBranchId;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () => onBranchSelected(branch.id),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.filterChipInactiveBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.cardBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.store_rounded,
                            size: 14,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textHeadingBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            branch.name.isNotEmpty
                                ? branch.name
                                : (branch.isPrimary
                                    ? 'Main Branch'
                                    : 'Branch ${branch.id}'),
                            style: AppTextStyles.caption(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textDarkBlue,
                            ).copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

