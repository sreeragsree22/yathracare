import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Towing-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Towing Credentials & Guarantees section header
/// - Commercial Towing License toggle
/// - Insured Transit Service toggle
/// - 24/7 Live Support & Dispatch toggle
/// - No Hidden Charges Guarantee toggle
class TowingSection extends StatelessWidget {
  final bool isLicensed;
  final ValueChanged<bool> onLicensedChanged;
  final bool isInsured;
  final ValueChanged<bool> onInsuredChanged;
  final bool has24x7LiveSupport;
  final ValueChanged<bool> on24x7LiveSupportChanged;
  final bool noHiddenCharges;
  final ValueChanged<bool> onNoHiddenChargesChanged;

  const TowingSection({
    super.key,
    required this.isLicensed,
    required this.onLicensedChanged,
    required this.isInsured,
    required this.onInsuredChanged,
    required this.has24x7LiveSupport,
    required this.on24x7LiveSupportChanged,
    required this.noHiddenCharges,
    required this.onNoHiddenChargesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.verified_outlined,
                size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              'Towing Credentials & Guarantees',
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildToggleOptionCard(
          title: 'Valid Commercial Towing License',
          subtitle:
              'Verified license for roadside recovery & towing operations',
          value: isLicensed,
          onChanged: onLicensedChanged,
          icon: Icons.badge_outlined,
        ),
        _buildToggleOptionCard(
          title: 'Fully Insured Transit Service',
          subtitle:
              'Vehicles under tow are fully covered against transit damages',
          value: isInsured,
          onChanged: onInsuredChanged,
          icon: Icons.shield_outlined,
        ),
        _buildToggleOptionCard(
          title: '24/7 Live Support & Dispatch',
          subtitle: 'Round-the-clock emergency support and dispatch tracking',
          value: has24x7LiveSupport,
          onChanged: on24x7LiveSupportChanged,
          icon: Icons.support_agent_outlined,
        ),
        _buildToggleOptionCard(
          title: 'No Hidden Charges Guarantee',
          subtitle: 'Transparent upfront pricing with zero surprise extra fees',
          value: noHiddenCharges,
          onChanged: onNoHiddenChargesChanged,
          icon: Icons.receipt_long_outlined,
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
                : AppColors.inputBorder),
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
