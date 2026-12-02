import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class ServiceRewardsCard extends StatelessWidget {
  const ServiceRewardsCard({
    super.key,
    this.currentRating = 4.5,
    this.targetRating = 4.8,
    this.monthlyReward = 2000,
    this.yearlyReward = 10000,
    this.onTap,
  });

  final double currentRating;
  final double targetRating;
  final int monthlyReward;
  final int yearlyReward;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final progress = (currentRating / targetRating).clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: AppColors.rewardsCardGradient,
          boxShadow: const [
            BoxShadow(
              color: Color(0x261A50C2),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background Pattern Image if available
            Positioned.fill(
              child: Image.asset(
                AppImages.serviceRewardsBg,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),

            // Foreground Content
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Title Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(50),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Service Rewards',
                              style:
                                  AppTextStyles.bodyMedium(color: Colors.white)
                                      .copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Get rewarded for great service !',
                              style: AppTextStyles.caption(
                                      color: Colors.white.withAlpha(200))
                                  .copyWith(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Bottom Grid: Left (Current Rating), Middle (Target Progress), Right (Rewards)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Circular Rating with Green Circular Progress Bar with respect to review
                      Column(
                        children: [
                          SizedBox(
                            width: 54,
                            height: 54,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Background circular track & progress indicator
                                SizedBox(
                                  width: 54,
                                  height: 54,
                                  child: CircularProgressIndicator(
                                    value:
                                        (currentRating / 5.0).clamp(0.0, 1.0),
                                    strokeWidth: 3.2,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: AppColors.ratingTrackBlue,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            AppColors.ratingRingMintGreen),
                                  ),
                                ),
                                // Rating Text in the center
                                Text(
                                  currentRating.toStringAsFixed(1),
                                  style: AppTextStyles.headingMedium(
                                          color: Colors.white)
                                      .copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Current Rating',
                            style: AppTextStyles.caption(
                                    color: Colors.white.withAlpha(210))
                                .copyWith(
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 14),

                      // Target Rating + Progress with Figma Cyan/Mint Accent
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Target Rating',
                              style: AppTextStyles.caption(
                                      color: Colors.white.withAlpha(200))
                                  .copyWith(
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              targetRating.toStringAsFixed(1),
                              style: AppTextStyles.headingSmall(
                                      color: Colors.white)
                                  .copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 4,
                                backgroundColor: AppColors.ratingTrackBlue,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.ratingProgressCyan),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${currentRating.toStringAsFixed(1)}/${targetRating.toStringAsFixed(1)}',
                              style: AppTextStyles.caption(
                                      color: Colors.white.withAlpha(200))
                                  .copyWith(
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Rewards Box
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(40),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withAlpha(40)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined,
                                    size: 12, color: Colors.white70),
                                const SizedBox(width: 5),
                                Text(
                                  'Monthly Reward',
                                  style: AppTextStyles.caption(
                                          color: Colors.white70)
                                      .copyWith(fontSize: 9.5),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹ $monthlyReward',
                              style:
                                  AppTextStyles.bodyMedium(color: Colors.white)
                                      .copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              height: 0.5,
                              width: 90,
                              color: Colors.white.withAlpha(50),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.calendar_month_outlined,
                                    size: 12, color: Colors.white70),
                                const SizedBox(width: 5),
                                Text(
                                  'Yearly Reward',
                                  style: AppTextStyles.caption(
                                          color: Colors.white70)
                                      .copyWith(fontSize: 9.5),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹ $yearlyReward',
                              style:
                                  AppTextStyles.bodyMedium(color: Colors.white)
                                      .copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
