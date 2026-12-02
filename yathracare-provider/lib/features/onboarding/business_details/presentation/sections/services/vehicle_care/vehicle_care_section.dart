import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Vehicle Care-specific presentation section for the Business Details screen.
/// Includes toggle for Live CCTV Support.
class VehicleCareSection extends StatelessWidget {
  final bool cctvLiveSupportAvailable;
  final ValueChanged<bool> onCctvLiveSupportChanged;

  const VehicleCareSection({
    super.key,
    required this.cctvLiveSupportAvailable,
    required this.onCctvLiveSupportChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildToggleOptionCard(
          title: 'Live CCTV Support Available',
          subtitle:
              'Allow vehicle owners to view live CCTV stream while servicing',
          value: cctvLiveSupportAvailable,
          onChanged: onCctvLiveSupportChanged,
          icon: Icons.videocam_outlined,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildToggleOptionCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    IconData? icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: value
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.inputBorder,
        ),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: value
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon,
                  size: 16,
                  color: value ? AppColors.primary : AppColors.textSecondary),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(color: AppColors.textSecondary)
                      .copyWith(
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
