import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';

class BusinessTypeCard extends StatelessWidget {
  const BusinessTypeCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
    this.isAlreadyAdded = false,
    this.onDisabledTap,
  });

  final BusinessTypeModel item;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isAlreadyAdded;
  final VoidCallback? onDisabledTap;

  Widget _buildCardImage(String id) {
    final assetPath = AppImages.getBannerImageForBusinessType(id);
    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.primary.withAlpha(20),
        child: const Icon(Icons.business_center_outlined,
            size: 28, color: AppColors.primary),
      ),
    );
  }

  Widget _buildIconBadge(String id, bool isSelected) {
    final iconAssetPath = AppImages.getIconForBusinessType(id);
    return Image.asset(
      iconAssetPath,
      fit: BoxFit.contain,
      color: isSelected ? AppColors.textWhite : null,
      errorBuilder: (context, error, stackTrace) => Icon(
        Icons.build_circle_outlined,
        size: 16,
        color: isSelected ? AppColors.textWhite : AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String displayTitle = (item.id.toLowerCase() == 'fuel' ||
            item.title.toLowerCase().contains('fuel delivery'))
        ? 'Fuel Service'
        : item.title;
    final String rawDescription =
        item.description.isNotEmpty ? item.description : item.subtitle;
    final String displayDescription = (item.id.toLowerCase() == 'fuel' &&
            rawDescription.toLowerCase().contains('fuel delivery'))
        ? rawDescription.replaceAll(
            RegExp('fuel delivery', caseSensitive: false), 'Fuel Service')
        : rawDescription;

    return GestureDetector(
      onTap: isAlreadyAdded ? onDisabledTap : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isAlreadyAdded
              ? const Color(0xFFF1F4F9)
              : (isSelected ? const Color(0xFFF0F5FE) : AppColors.cardBackground),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isAlreadyAdded
                ? const Color(0xFFCBD5E1)
                : (isSelected ? AppColors.primary : AppColors.border),
            width: isSelected ? 2.2 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.primary.withAlpha(45)
                  : AppColors.shadow.withAlpha(15),
              blurRadius: isSelected ? 10 : 3,
              offset: isSelected ? const Offset(0, 4) : const Offset(0, 2),
            ),
          ],
        ),
        child: Opacity(
          opacity: isAlreadyAdded ? 0.65 : 1.0,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Top Portion
            Expanded(
              flex: 6,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Container(
                        color: isSelected
                            ? const Color(0xFFE8EFFF)
                            : const Color(0xFFF6F8FC),
                        child: _buildCardImage(item.id),
                      ),
                    ),
                  ),

                  // Top Right: Already Added pill or animated checkmark
                  if (isAlreadyAdded)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF475569),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(40),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 10, color: Colors.white),
                            SizedBox(width: 3),
                            Text(
                              'Added',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedScale(
                        scale: isSelected ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(80),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: AppColors.textWhite,
                          ),
                        ),
                      ),
                    ),

                  // Floating Icon Circle Badge
                  Positioned(
                    bottom: -14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 30,
                        height: 30,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surface,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.surface
                                : AppColors.border,
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x25000000),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: _buildIconBadge(item.id, isSelected),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Text Info Bottom Portion
            Expanded(
              flex: 4,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      displayTitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headingSmall(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ).copyWith(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayDescription,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(
                        color: isSelected
                            ? AppColors.primary.withAlpha(200)
                            : AppColors.textSecondary,
                      ).copyWith(
                        fontSize: 8.8,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
