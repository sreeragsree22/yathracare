import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_dashboard_model.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';

class MechanicDashboardScreen extends ConsumerStatefulWidget {
  const MechanicDashboardScreen({super.key});

  @override
  ConsumerState<MechanicDashboardScreen> createState() =>
      _MechanicDashboardScreenState();
}

class _MechanicDashboardScreenState
    extends ConsumerState<MechanicDashboardScreen> {
  void _onAcceptRequest(ServiceRequestModel req) {
    ref.read(mechanicDashboardStateProvider.notifier).acceptRequest(req);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Accepted service request from ${req.customerName}'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _onDeclineRequest(ServiceRequestModel req) {
    ref.read(mechanicDashboardStateProvider.notifier).declineRequest(req);
  }

  void _onCompleteJob(String jobId) {
    ref.read(mechanicDashboardStateProvider.notifier).completeCurrentJob(jobId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Job marked as completed successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final personal = ref.watch(mechanicPersonalInfoProvider);
    final isOnline = ref.watch(isMechanicOnlineProvider);
    final dashboardAsync = ref.watch(mechanicDashboardStateProvider);

    return Scaffold(
      backgroundColor:
          const Color(0xFF000000), // Black status bar / top header background
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            // ── Top App Header (Solid Black, White Menu Icon with NO container) ──
            Container(
              color: const Color(0xFF000000),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Menu Icon (White, NO container)
                  GestureDetector(
                    onTap: () {},
                    child: const Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),

                  // Mechanic Name & Greeting (Centered)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hi , ${personal.fullName.split(' ').first}',
                        style: AppTextStyles.headingSmall(color: Colors.white)
                            .copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Ready for today's Job",
                        style: AppTextStyles.caption(
                                color: const Color(0xFF9EABB9))
                            .copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),

                  // Notifications & Animated Toggle Button (ON / OFF)
                  Row(
                    children: [
                      const Icon(Icons.notifications_none,
                          color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                      // Interactive ON/OFF Toggle Button
                      GestureDetector(
                        onTap: () => ref
                            .read(isMechanicOnlineProvider.notifier)
                            .state = !isOnline,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 58,
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: isOnline
                                ? const Color(0xFF0045D5)
                                : const Color(0xFF4A5568),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: isOnline
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    isOnline ? 'ON' : 'OFF',
                                    style: TextStyle(
                                      color: isOnline
                                          ? Colors.white
                                          : const Color(0xFFCBD5E1),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedAlign(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                alignment: isOnline
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0x30000000),
                                        blurRadius: 3,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Main Dashboard Body (Light Theme White Background) ──
            // ── Main Dashboard Body (Light Theme White Background) ──
            Expanded(
              child: Container(
                color: const Color(0xFFFFFFFF),
                child: dashboardAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child:
                          CircularProgressIndicator(color: Color(0xFF0045D5)),
                    ),
                  ),
                  error: (error, stack) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 48, color: AppColors.error),
                          const SizedBox(height: 12),
                          Text('Failed to load dashboard data',
                              style: AppTextStyles.bodyMedium()),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => ref
                                .read(mechanicDashboardStateProvider.notifier)
                                .loadDashboard(),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary),
                            child: const Text('Retry',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (dashboard) {
                    final newJobsCount = dashboard.newJobsCount;
                    final acceptedJobsCount = dashboard.acceptedJobsCount;
                    final completedJobsCount = dashboard.completedRequestsCount;
                    final serviceRequests = dashboard.newServiceRequests;
                    final currentJob = dashboard.currentJob;

                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // SECTION 1: Today's Overview
                          Text(
                            "Today's Overview",
                            style: AppTextStyles.headingSmall(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Overview Cards with Linear Gradient #0045D5 -> #000000 & Shadow blur 4 y 4 opacity 25%
                          Row(
                            children: [
                              Expanded(
                                child: _buildGradientOverviewCard(
                                  iconData: Icons.mail_outline,
                                  title: 'New Job',
                                  count: '$newJobsCount',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildGradientOverviewCard(
                                  iconData: Icons.check_circle_outline,
                                  title: 'Accepted Jobs',
                                  count: '$acceptedJobsCount',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: (MediaQuery.of(context).size.width - 42) / 2,
                            child: _buildGradientOverviewCard(
                              iconData: Icons.description_outlined,
                              title: 'Completed request',
                              count: '$completedJobsCount',
                            ),
                          ),

                          const SizedBox(height: 18),

                          // SECTION 2: New Service Requests
                          Text(
                            'New Service Requests',
                            style: AppTextStyles.headingSmall(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),

                          if (serviceRequests.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.inputBorder),
                              ),
                              child: Center(
                                child: Text(
                                  'No new requests at the moment',
                                  style: AppTextStyles.bodySmall(
                                      color: AppColors.textSecondary),
                                ),
                              ),
                            )
                          else
                            for (final req in serviceRequests) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF5FD),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFFD6E4FA)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          req.customerName,
                                          style: AppTextStyles.headingSmall(
                                                  color: AppColors.textPrimary)
                                              .copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          req.distance,
                                          style: AppTextStyles.bodySmall(
                                                  color: AppColors.textPrimary)
                                              .copyWith(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${req.carModel} • ${req.serviceType}',
                                      style: AppTextStyles.bodySmall(
                                              color: AppColors.textSecondary)
                                          .copyWith(
                                        fontSize: 10.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time,
                                            size: 13,
                                            color: AppColors.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          req.estimatedTime,
                                          style: AppTextStyles.caption(
                                                  color:
                                                      AppColors.textSecondary)
                                              .copyWith(
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () =>
                                                _onAcceptRequest(req),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFF0045D5),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8)),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                            ),
                                            child: const Text('Accept',
                                                style: TextStyle(
                                                    color: AppColors.textWhite,
                                                    fontSize: 11.5,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () =>
                                                _onDeclineRequest(req),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  AppColors.textPrimary,
                                              side: const BorderSide(
                                                  color: Color(0xFF90A3BF)),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8)),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                            ),
                                            child: const Text('Decline',
                                                style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                          const SizedBox(height: 18),

                          // SECTION 3: Current Job
                          Text(
                            'Current Job',
                            style: AppTextStyles.headingSmall(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),

                          if (currentJob == null)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.inputBorder),
                              ),
                              child: Center(
                                child: Text(
                                  'No active job in progress',
                                  style: AppTextStyles.bodySmall(
                                      color: AppColors.textSecondary),
                                ),
                              ),
                            )
                          else
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0C000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${currentJob.customerName}  - ${currentJob.carModel}',
                                    style: AppTextStyles.headingSmall(
                                            color: AppColors.textPrimary)
                                        .copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    currentJob.serviceType,
                                    style: AppTextStyles.bodySmall(
                                            color: AppColors.textSecondary)
                                        .copyWith(
                                      fontSize: 10.5,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {},
                                          icon: const Icon(
                                              Icons.navigation_outlined,
                                              size: 14,
                                              color: AppColors.textPrimary),
                                          label: const Text('Navigate',
                                              style: TextStyle(
                                                  fontSize: 10.5,
                                                  color:
                                                      AppColors.textPrimary)),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(
                                                color: Color(0xFF90A3BF)),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 6),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {},
                                          icon: const Icon(Icons.call_outlined,
                                              size: 14,
                                              color: AppColors.textPrimary),
                                          label: const Text('Call',
                                              style: TextStyle(
                                                  fontSize: 10.5,
                                                  color:
                                                      AppColors.textPrimary)),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(
                                                color: Color(0xFF90A3BF)),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 6),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              _onCompleteJob(currentJob.id),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF0045D5),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 6),
                                          ),
                                          child: const Text('Complete',
                                              style: TextStyle(
                                                  color: AppColors.textWhite,
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 18),

                          // SECTION 4: Service Rewards Card (Gamified Dark Bronze Box matching Screenshot 5)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E140C),
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: const Color(0xFF3B2A1C)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Star Icon & Title
                                Row(
                                  children: [
                                    const Icon(Icons.star_outline,
                                        color: AppColors.primary, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Service Rewards',
                                      style: AppTextStyles.bodyMedium(
                                              color: AppColors.primary)
                                          .copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),

                                // Rating Row
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Current rating 4.6 ★',
                                      style: AppTextStyles.bodySmall(
                                              color: AppColors.textWhite)
                                          .copyWith(fontSize: 10.5),
                                    ),
                                    Text(
                                      'Target 4.8 ★',
                                      style: AppTextStyles.bodySmall(
                                              color: AppColors.textWhite)
                                          .copyWith(fontSize: 10.5),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),

                                // Progress Bar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: const LinearProgressIndicator(
                                    value: 0.75,
                                    minHeight: 6,
                                    backgroundColor: Color(0xFF3F3B36),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Need 6 more 5-star reviews to unlock your daily reward',
                                  style: AppTextStyles.caption(
                                          color: const Color(0xFFA69D92))
                                      .copyWith(fontSize: 9),
                                ),

                                const SizedBox(height: 12),

                                // Reward Wallet Inner Box
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2B2520),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Reward Wallet',
                                            style: AppTextStyles.caption(
                                                    color:
                                                        const Color(0xFFA69D92))
                                                .copyWith(fontSize: 9.5),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '₹ 750',
                                            style: AppTextStyles.headingSmall(
                                                    color: AppColors.textWhite)
                                                .copyWith(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Reward wallet transfer initiated!'),
                                              backgroundColor:
                                                  AppColors.success,
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF0045D5),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 6),
                                        ),
                                        child: const Text('Claim',
                                            style: TextStyle(
                                                color: AppColors.textWhite,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Monthly Challenge Inner Box
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2B2520),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Monthly challenge. 25 five-star reviews',
                                            style: AppTextStyles.caption(
                                                    color: AppColors.textWhite)
                                                .copyWith(fontSize: 9.5),
                                          ),
                                          Text(
                                            '19/25',
                                            style: AppTextStyles.caption(
                                                    color: AppColors.textWhite)
                                                .copyWith(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: const LinearProgressIndicator(
                                          value: 19 / 25,
                                          minHeight: 6,
                                          backgroundColor: Color(0xFF3F3B36),
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  AppColors.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientOverviewCard({
    required IconData iconData,
    required String title,
    required String count,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0045D5),
            Color(0xFF000000),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000), // 25% opacity
            offset: Offset(0, 4),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData, color: AppColors.textWhite, size: 14),
              const SizedBox(width: 4),
              Text(
                title,
                style:
                    AppTextStyles.caption(color: AppColors.textWhite).copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            count,
            style:
                AppTextStyles.headingLarge(color: AppColors.textWhite).copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
