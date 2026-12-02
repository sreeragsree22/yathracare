import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class RatingSummaryCard extends StatelessWidget {
  const RatingSummaryCard({
    super.key,
    this.averageRating = 4.5,
    this.totalReviews = 128,
    this.breakdown = const <int, double>{
      5: 0.78,
      4: 0.14,
      3: 0.05,
      2: 0.02,
      1: 0.01,
    },
  });

  final double averageRating;
  final int totalReviews;
  final Map<int, double> breakdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9E7F8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Overall Rating Block
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  averageRating.toStringAsFixed(1),
                  style:
                      AppTextStyles.headingLarge(color: AppColors.textDarkBlue)
                          .copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return const Icon(
                      Icons.star_rounded,
                      color: AppColors.ratingStarYellow,
                      size: 16,
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  'Based on $totalReviews reviews',
                  style: AppTextStyles.caption(color: AppColors.textSubBlue)
                      .copyWith(
                    fontSize: 9.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Right: Star breakdown bars (5 down to 1)
          Expanded(
            child: Column(
              children: [
                for (int star = 5; star >= 1; star--) ...[
                  _buildBreakdownRow(star, breakdown[star] ?? 0.0),
                  if (star > 1) const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(int star, double percent) {
    final displayPercent = (percent * 100).round();

    return Row(
      children: [
        Text(
          '$star',
          style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
        const SizedBox(width: 2),
        const Icon(Icons.star_rounded,
            size: 11, color: AppColors.ratingStarYellow),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              minHeight: 4.5,
              backgroundColor: const Color(0xFFD6E4F5),
              valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.ratingRingMintGreen),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text(
            '$displayPercent%',
            style: AppTextStyles.caption(color: AppColors.textSubBlue).copyWith(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
