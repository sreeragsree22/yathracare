import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_override.dart';

class VerificationPendingDialog extends ConsumerWidget {
  const VerificationPendingDialog({
    super.key,
    this.onDismiss,
  });

  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      elevation: 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Big Blue Circle with White Checkmark Icon
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x330045D5),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: 24),

            // Title: Verification Pending!
            Text(
              'Verification Pending!',
              style: AppTextStyles.headingMedium(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Description Body
            Text(
              'Your account has been created successfully. It will be activated once our admin team verifies and approves your details.',
              style: AppTextStyles.bodyMedium(color: const Color(0xFF4A5568))
                  .copyWith(
                fontSize: 12.5,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),

            // Light Blue Info Alert Banner (Frame 443)
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: const Color(0xFFE9F3FE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You\'ll receive notification once your account is approved.',
                      style:
                          AppTextStyles.caption(color: const Color(0xFF1E293B))
                              .copyWith(
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Quick Interactive Action: Approve First Service (Simulate Admin Approval)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Approves all / first services and clears overlay across all APK build modes
                  ref.read(simulatedAdminApprovalProvider.notifier).state = true;
                  ref
                      .read(devApprovalStateProvider.notifier)
                      .setApprovalState(DevApprovalState.approved);
                  ref
                      .read(dashboardServicesProvider.notifier)
                      .setAllApprovedStatus(true);
                  if (onDismiss != null) {
                    onDismiss!();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Simulate Admin Approval',
                  style: AppTextStyles.buttonText()
                      .copyWith(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (!kReleaseMode) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref
                        .read(devApprovalStateProvider.notifier)
                        .setApprovalState(DevApprovalState.approved);
                    if (onDismiss != null) {
                      onDismiss!();
                    }
                  },
                  icon: const Icon(Icons.preview_rounded, size: 16),
                  label: const Text('Preview Dashboard (Dev Mode)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
