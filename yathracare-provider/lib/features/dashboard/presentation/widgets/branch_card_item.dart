import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

class BranchCardItem extends StatelessWidget {
  const BranchCardItem({
    super.key,
    required this.branch,
    this.onTap,
  });

  final BranchModel branch;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: AppColors.cardBorder, width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Branch Name & Primary Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _buildBranchImage(branch.imageUrl),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          branch.name.isNotEmpty
                              ? branch.name
                              : (branch.isPrimary ? 'Main Branch' : 'Sub Branch'),
                          style: AppTextStyles.bodyMedium(
                                  color: AppColors.textDarkBlue)
                              .copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (branch.isPrimary)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.badgeBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.badgeBorder),
                    ),
                    child: Text(
                      'Primary Branch',
                      style: AppTextStyles.caption(color: AppColors.badgeText)
                          .copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 9.5,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Address Row
            if (branch.address.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSubBlue,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        branch.address,
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(fontSize: 11),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            // Contact & Hours Row
            Row(
              children: [
                if (branch.contactNumber.isNotEmpty) ...[
                  const Icon(
                    Icons.phone_outlined,
                    size: 13,
                    color: AppColors.textSubBlue,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    branch.contactNumber,
                    style: AppTextStyles.caption(color: AppColors.textSubBlue)
                        .copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(width: 12),
                ],
                if (branch.workingHours.isNotEmpty) ...[
                  const Icon(
                    Icons.access_time_rounded,
                    size: 13,
                    color: AppColors.textSubBlue,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      branch.workingHours,
                      style: AppTextStyles.caption(color: AppColors.textSubBlue)
                          .copyWith(fontSize: 10.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchImage(String? imageUrl) {
    const double size = 44.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFF1F5F9),
        child: (imageUrl != null && imageUrl.trim().isNotEmpty)
            ? Image.network(
                imageUrl.trim(),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    AppImages.defaultBranch,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: size,
                    height: size,
                    color: const Color(0xFFE2E8F0),
                    child: const Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                },
              )
            : Image.asset(
                AppImages.defaultBranch,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}

