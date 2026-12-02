import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/driver/providers/driver_providers.dart';

class DriverDashboardScreen extends ConsumerWidget {
  const DriverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isDriverOnlineProvider);
    final driverInfo = ref.watch(driverPersonalInfoProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: AssetImage(
                  driverInfo.profileImagePath ?? 'assets/images/driver.png'),
              backgroundColor: Colors.white,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driverInfo.fullName,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const Text(
                  'Verified Driver Partner',
                  style: TextStyle(fontSize: 10, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Text(
                isOnline ? 'ONLINE' : 'OFFLINE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isOnline ? const Color(0xFF7CF4A0) : Colors.white60,
                ),
              ),
              Switch(
                value: isOnline,
                activeTrackColor: AppColors.success,
                onChanged: (val) =>
                    ref.read(isDriverOnlineProvider.notifier).state = val,
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isOnline
                    ? const Color(0xFFE8F8EE)
                    : const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isOnline
                      ? const Color(0xFFA5D6A7)
                      : const Color(0xFFFFCC80),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isOnline
                        ? Icons.check_circle_outline
                        : Icons.pause_circle_outline,
                    color: isOnline ? Colors.green : Colors.orange,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isOnline
                              ? 'You are Online & Ready for Trips'
                              : 'You are Offline',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isOnline
                                ? Colors.green.shade900
                                : Colors.orange.shade900,
                          ),
                        ),
                        Text(
                          isOnline
                              ? 'Nearby customers can now request your driving service'
                              : 'Turn on your status to receive ride requests',
                          style: TextStyle(
                            fontSize: 10,
                            color: isOnline
                                ? Colors.green.shade800
                                : Colors.orange.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Performance Overview Grid (4 Cards)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _buildStatCard('Total Trips', '142',
                    Icons.directions_car_outlined, AppColors.primary),
                _buildStatCard('Earnings Today', 'Rs 2,450',
                    Icons.account_balance_wallet_outlined, Colors.green),
                _buildStatCard('Rating', '4.9 ★', Icons.star_outline_rounded,
                    Colors.orange),
                _buildStatCard('Acceptance Rate', '98%',
                    Icons.thumb_up_alt_outlined, Colors.purple),
              ],
            ),

            const SizedBox(height: 20),

            // Active Requests Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Driver Requests',
                  style:
                      AppTextStyles.headingSmall(color: AppColors.textPrimary)
                          .copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All',
                      style: TextStyle(fontSize: 11, color: AppColors.primary)),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Mock Active Request Card 1
            _buildRequestCard(
              customerName: 'Rahul Sharma',
              pickupLocation: 'MG Road Metro Station, Kochi',
              dropLocation: 'Cochin International Airport (COK)',
              rideType: 'Outstation Trip (One-way)',
              fare: 'Rs 1,200',
              status: 'NEW REQUEST',
            ),

            const SizedBox(height: 12),

            // Mock Active Request Card 2
            _buildRequestCard(
              customerName: 'Ananya V',
              pickupLocation: 'Edappally, Kochi',
              dropLocation: 'Marine Drive, Kochi',
              rideType: 'Hourly Rental (4 Hours)',
              fare: 'Rs 850',
              status: 'PENDING ACCEPTANCE',
            ),

            const SizedBox(height: 24),

            // Navigation Button to Switch Role / Go Back to Onboarding Options
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                side: const BorderSide(color: AppColors.primary),
              ),
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRouter.businessType,
                (route) => false,
              ),
              child: const Text('CHANGE BUSINESS TYPE',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2ECFF)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard({
    required String customerName,
    required String pickupLocation,
    required String dropLocation,
    required String rideType,
    required String fare,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E9F7)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                customerName,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FD),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.primary.withAlpha(100)),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: Colors.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  pickupLocation,
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on, size: 12, color: AppColors.error),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  dropLocation,
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                rideType,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textSecondary),
              ),
              Text(
                fare,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
