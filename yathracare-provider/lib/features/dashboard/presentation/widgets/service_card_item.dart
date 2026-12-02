import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';

class ServiceCardItem extends StatelessWidget {
  const ServiceCardItem({
    super.key,
    required this.service,
    this.onTap,
    this.showActions = false,
    this.onEdit,
    this.onDelete,
    this.onToggleAvailability,
  });

  final ServiceItemModel service;
  final VoidCallback? onTap;
  final bool showActions;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.cardBorder, width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Service Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 68,
              height: 68,
              child: _buildThumbnail(),
            ),
          ),

          const SizedBox(width: 12),

          // Center: Service Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: AppTextStyles.bodyMedium(color: AppColors.textDarkBlue)
                      .copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _getSubtitle(),
                  style: AppTextStyles.caption(color: AppColors.textSubBlue)
                      .copyWith(
                    fontSize: 10.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12, color: AppColors.textSubBlue),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        service.location,
                        style:
                            AppTextStyles.caption(color: AppColors.textSubBlue)
                                .copyWith(
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Right: Status Badge on Top, Action Buttons on Bottom
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Status Badge
              _buildStatusBadge(),

              const SizedBox(height: 12),

              if (showActions && (onEdit != null || onDelete != null))
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onEdit != null)
                      InkWell(
                        key: const Key('serviceEditButton'),
                        onTap: onEdit,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: AppColors.actionIconBlue,
                          ),
                        ),
                      ),
                    if (onEdit != null && onDelete != null)
                      const SizedBox(width: 6),
                    if (onDelete != null)
                      InkWell(
                        key: const Key('serviceDeleteButton'),
                        onTap: onDelete,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: AppColors.actionIconBlue,
                          ),
                        ),
                      ),
                  ],
                )
              else if (service.isPartiallyFilled)
                InkWell(
                  onTap: onEdit ?? onTap,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFF97316)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_note_rounded,
                            size: 14, color: Color(0xFFEA580C)),
                        SizedBox(width: 3),
                        Text(
                          'Continue Filling',
                          style: TextStyle(
                            color: Color(0xFFEA580C),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // Chevron to indicate clickable card
                const Padding(
                  padding: EdgeInsets.only(right: 2.0),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textSubBlue,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

  String _getSubtitle() {
    if (service.servicesOffered.isNotEmpty) {
      return service.servicesOffered.join(', ');
    }
    return service.category;
  }

  Widget _buildThumbnail() {
    final url = service.imageUrl;
    if (url != null && url.trim().isNotEmpty) {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackThumbnail(),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return _buildFallbackThumbnail();
          },
        );
      }
    }

    final path = service.imagePath;
    if (path != null && path.trim().isNotEmpty) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallbackThumbnail(),
      );
    }

    return _buildFallbackThumbnail();
  }

  Widget _buildFallbackThumbnail() {
    final slug = service.categorySlug.isNotEmpty
        ? service.categorySlug
        : service.category.toLowerCase().replaceAll(' ', '_');
    final iconPath = AppImages.getIconForBusinessType(slug);
    return Container(
      color: const Color(0xFFF0F4FA),
      padding: const EdgeInsets.all(10),
      child: Image.asset(
        iconPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          final bannerPath = AppImages.getHeroBannerForService(slug);
          return Image.asset(
            bannerPath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFE2E8F0),
      child: const Icon(
        Icons.build_circle_outlined,
        color: AppColors.primary,
        size: 30,
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isPartiallyFilled = service.isPartiallyFilled ||
        (service.statusBadge != null &&
            service.statusBadge!.trim().toLowerCase() == 'partially filled');

    if (isPartiallyFilled) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFDBA74)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Color(0xFFEA580C),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'Partially Filled',
              style: AppTextStyles.caption(color: const Color(0xFFEA580C))
                  .copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final isPending = !service.isApproved &&
        (service.statusBadge != null &&
            (service.statusBadge!.trim().toLowerCase() == 'pending' ||
                service.statusBadge!.trim().toLowerCase() == 'under review'));

    if (isPending) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.pendingAmberBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.pendingAmberBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.pendingAmberIcon,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              service.statusBadge ?? 'Pending',
              style: AppTextStyles.caption(color: AppColors.pendingAmberTitle)
                  .copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final isAvailable = service.isAvailable ||
        (service.statusBadge != null &&
            service.statusBadge!.trim().toLowerCase() == 'available');

    if (isAvailable) {
      return GestureDetector(
        onTap: onToggleAvailability,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.availableGreenBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.availableGreenText,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                service.statusBadge ?? 'Available',
                style:
                    AppTextStyles.caption(color: AppColors.availableGreenText)
                        .copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onToggleAvailability,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.notAvailableRedBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.notAvailableRedText,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              service.statusBadge ?? 'Not Available',
              style: AppTextStyles.caption(color: AppColors.notAvailableRedText)
                  .copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
