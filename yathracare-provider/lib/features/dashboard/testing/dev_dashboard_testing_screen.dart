import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_override.dart';

/// Development and testing screen allowing developers to preview
/// the Provider Dashboard and Verification Pending states independently.
///
/// **Strictly disabled in release builds (`kReleaseMode`).**
class DevDashboardTestingScreen extends ConsumerWidget {
  const DevDashboardTestingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kReleaseMode) {
      return const Scaffold(
        body: Center(
          child: Text('Development tools disabled in production mode.'),
        ),
      );
    }

    final currentApproval = ref.watch(devApprovalStateProvider);
    final currentScenario = ref.watch(devDashboardScenarioProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Dashboard Dev & Test Tools'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(devApprovalStateProvider.notifier).reset();
              ref.read(devDashboardScenarioProvider.notifier).reset();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All dev overrides reset to production.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
            label: const Text(
              'Reset',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner Notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF93C5FD)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined,
                      color: AppColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Preview Provider Dashboard states safely without modifying backend provider records or auth sessions.',
                      style: AppTextStyles.caption(color: const Color(0xFF1E3A8A))
                          .copyWith(fontSize: 11.5, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // SECTION 1: Verification / Approval State
            _buildSectionCard(
              title: '1. Provider Verification Status',
              subtitle: 'Control whether the Verification Pending modal blocks access.',
              child: Column(
                children: [
                  _buildRadioOption<DevApprovalState>(
                    title: 'Production State (Default)',
                    subtitle: 'Uses real backend API status (UNDER_REVIEW / APPROVED)',
                    value: DevApprovalState.production,
                    groupValue: currentApproval,
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(devApprovalStateProvider.notifier)
                            .setApprovalState(val);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  _buildRadioOption<DevApprovalState>(
                    title: 'UNDER_REVIEW (Verification Pending)',
                    subtitle:
                        'Displays the Verification Pending dialog over the blurred dashboard.',
                    badgeText: 'PENDING MODAL',
                    badgeColor: const Color(0xFFD97706),
                    value: DevApprovalState.underReview,
                    groupValue: currentApproval,
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(devApprovalStateProvider.notifier)
                            .setApprovalState(val);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  _buildRadioOption<DevApprovalState>(
                    title: 'APPROVED (Dashboard Active)',
                    subtitle:
                        'Direct access to full functional Dashboard with metrics & service cards.',
                    badgeText: 'ACTIVE DASHBOARD',
                    badgeColor: const Color(0xFF15803D),
                    value: DevApprovalState.approved,
                    groupValue: currentApproval,
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(devApprovalStateProvider.notifier)
                            .setApprovalState(val);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // SECTION 2: Mock Dashboard Data Scenario
            _buildSectionCard(
              title: '2. Dashboard Data Scenario',
              subtitle: 'Preview rich data or empty state independently of real API.',
              child: Column(
                children: [
                  _buildRadioOption<DevDashboardDataScenario>(
                    title: 'Live Backend Data',
                    subtitle: 'Loads actual provider dashboard data via REST API.',
                    value: DevDashboardDataScenario.liveApi,
                    groupValue: currentScenario,
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(devDashboardScenarioProvider.notifier)
                            .setScenario(val);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  _buildRadioOption<DevDashboardDataScenario>(
                    title: 'Rich Mock Dataset (4 Services, Metrics, Rewards)',
                    subtitle:
                        'Includes Workshop, Towing, Spa, Doorstep, rating 4.8, active/pending counts.',
                    badgeText: 'RICH DATA',
                    badgeColor: const Color(0xFF2563EB),
                    value: DevDashboardDataScenario.mockFull,
                    groupValue: currentScenario,
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(devDashboardScenarioProvider.notifier)
                            .setScenario(val);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  _buildRadioOption<DevDashboardDataScenario>(
                    title: 'Empty State Dataset (0 Services)',
                    subtitle:
                        'Renders the empty services container with "+ Add New Service" CTA.',
                    badgeText: 'EMPTY STATE',
                    badgeColor: const Color(0xFF475569),
                    value: DevDashboardDataScenario.mockEmpty,
                    groupValue: currentScenario,
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(devDashboardScenarioProvider.notifier)
                            .setScenario(val);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // SECTION 3: Quick Action Launchers
            Text(
              'QUICK LAUNCH SHORTCUTS',
              style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),

            ElevatedButton.icon(
              onPressed: () {
                ref
                    .read(devApprovalStateProvider.notifier)
                    .setApprovalState(DevApprovalState.underReview);
                Navigator.of(context).pushNamed(AppRouter.dashboard);
              },
              icon: const Icon(Icons.lock_clock_rounded, size: 18),
              label: const Text('Open Verification Pending Screen'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: () {
                ref
                    .read(devApprovalStateProvider.notifier)
                    .setApprovalState(DevApprovalState.approved);
                ref
                    .read(devDashboardScenarioProvider.notifier)
                    .setScenario(DevDashboardDataScenario.mockFull);
                Navigator.of(context).pushNamed(AppRouter.dashboard);
              },
              icon: const Icon(Icons.dashboard_rounded, size: 18),
              label: const Text('Open Approved Dashboard (Full Mock)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: () {
                ref
                    .read(devApprovalStateProvider.notifier)
                    .setApprovalState(DevApprovalState.approved);
                ref
                    .read(devDashboardScenarioProvider.notifier)
                    .setScenario(DevDashboardDataScenario.mockEmpty);
                Navigator.of(context).pushNamed(AppRouter.dashboard);
              },
              icon: const Icon(Icons.inbox_outlined, size: 18),
              label: const Text('Open Empty State Dashboard'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          child,
        ],
      ),
    );
  }

  Widget _buildRadioOption<T>({
    required String title,
    required String subtitle,
    required T value,
    required T groupValue,
    required ValueChanged<T?> onChanged,
    String? badgeText,
    Color? badgeColor,
  }) {
    final isSelected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<T>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppTextStyles.bodyMedium(
                            color: isSelected
                                ? AppColors.textPrimary
                                : const Color(0xFF334155),
                          ).copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: (badgeColor ?? AppColors.primary).withAlpha(30),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: badgeColor ?? AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption(color: AppColors.textSecondary)
                        .copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

