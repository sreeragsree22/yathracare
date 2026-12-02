import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Vehicle Scrap-specific presentation section for the Business Details screen.
///
/// Displays:
/// - Trust & Verification section header
/// - Government Registered Facility toggle
/// - License Verified toggle
/// - Expert Staff & Technicians toggle
/// - 24/7 Live Support & Availability toggle
/// - No Hidden Charges Guarantee toggle
class ScrapSection extends StatelessWidget {
  final bool isRegistered;
  final ValueChanged<bool> onRegisteredChanged;
  final bool isLicensed;
  final ValueChanged<bool> onLicensedChanged;
  final bool hasExpertStaff;
  final ValueChanged<bool> onExpertStaffChanged;
  final bool has24x7LiveSupport;
  final ValueChanged<bool> on24x7LiveSupportChanged;
  final bool noHiddenCharges;
  final ValueChanged<bool> onNoHiddenChargesChanged;
  final bool isPickupAvailable;
  final ValueChanged<bool> onPickupAvailableChanged;

  const ScrapSection({
    super.key,
    required this.isRegistered,
    required this.onRegisteredChanged,
    required this.isLicensed,
    required this.onLicensedChanged,
    required this.hasExpertStaff,
    required this.onExpertStaffChanged,
    required this.has24x7LiveSupport,
    required this.on24x7LiveSupportChanged,
    required this.noHiddenCharges,
    required this.onNoHiddenChargesChanged,
    this.isPickupAvailable = true,
    required this.onPickupAvailableChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Vehicle Scrap Pickup Option (Yes or No Toggle Button)
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isPickupAvailable
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : AppColors.inputBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isPickupAvailable
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.local_shipping_outlined,
                      size: 16,
                      color: isPickupAvailable
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Scrap Vehicle Pickup Option',
                                style: AppTextStyles.bodyMedium(
                                        color: AppColors.textPrimary)
                                    .copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const TextSpan(
                                text: ' *',
                                style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Is pickup service available for collecting scrap vehicles?',
                          style: AppTextStyles.caption(
                                  color: AppColors.textSecondary)
                              .copyWith(
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Yes or No Toggle Buttons
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(3),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onPickupAvailableChanged(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isPickupAvailable
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 14,
                                color: isPickupAvailable
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Yes (Available)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isPickupAvailable
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onPickupAvailableChanged(false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: !isPickupAvailable
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.cancel,
                                size: 14,
                                color: !isPickupAvailable
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'No (Not Available)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: !isPickupAvailable
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Icon(Icons.verified_user_outlined,
                size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              'Trust & Verification',
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildToggleOptionCard(
          title: 'Government Registered Facility',
          subtitle: 'Authorized & registered vehicle scrap processing facility',
          value: isRegistered,
          onChanged: onRegisteredChanged,
          icon: Icons.app_registration_outlined,
        ),
        _buildToggleOptionCard(
          title: 'License Verified',
          subtitle: 'Valid government authorized scrap vendor license',
          value: isLicensed,
          onChanged: onLicensedChanged,
          icon: Icons.badge_outlined,
        ),
        _buildToggleOptionCard(
          title: 'Expert Staff & Technicians',
          subtitle:
              'Trained professionals for eco-friendly vehicle dismantling',
          value: hasExpertStaff,
          onChanged: onExpertStaffChanged,
          icon: Icons.engineering_outlined,
        ),
        _buildToggleOptionCard(
          title: '24/7 Live Support & Availability',
          subtitle: 'Round-the-clock customer support and pickup assistance',
          value: has24x7LiveSupport,
          onChanged: on24x7LiveSupportChanged,
          icon: Icons.support_agent_outlined,
        ),
        _buildToggleOptionCard(
          title: 'No Hidden Charges Guarantee',
          subtitle:
              'Transparent pricing with no surprise valuation cuts or fees',
          value: noHiddenCharges,
          onChanged: onNoHiddenChargesChanged,
          icon: Icons.price_check_outlined,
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
