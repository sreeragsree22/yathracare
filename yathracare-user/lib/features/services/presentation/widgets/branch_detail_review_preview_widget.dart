import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/workshops/presentation/screens/customer_reviews_screen.dart';

class BranchDetailReviewPreviewWidget extends StatelessWidget {
  final String branchId;
  final String branchName;
  final String categorySlug;
  final double averageRating;
  final int totalReviews;
  final RatingDistributionModel distribution;
  final BranchReviewsPreviewModel reviewsPreview;
  final WorkshopModel? workshop;

  const BranchDetailReviewPreviewWidget({
    super.key,
    required this.branchId,
    required this.branchName,
    required this.categorySlug,
    required this.averageRating,
    required this.totalReviews,
    required this.distribution,
    required this.reviewsPreview,
    this.workshop,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ratingDisplay = averageRating > 0 ? averageRating.toStringAsFixed(1) : '0.0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Customer Reviews',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(width: 8.0),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$ratingDisplay ',
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      TextSpan(
                        text: '($totalReviews Reviews)',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerReviewsScreen(
                      branchId: branchId,
                      branchName: branchName,
                      categorySlug: categorySlug,
                      workshop: workshop,
                    ),
                  ),
                );
              },
              child: Text(
                'View More',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: cs.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12.0),

        // Distribution Breakdown & Preview Card Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left 5-to-1 Star Distribution
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: cs.outline, width: 0.8),
                ),
                child: Column(
                  children: [
                    _buildRatingRow(context, '5', distribution.percentageForStar(5), distribution.percentTextForStar(5)),
                    _buildRatingRow(context, '4', distribution.percentageForStar(4), distribution.percentTextForStar(4)),
                    _buildRatingRow(context, '3', distribution.percentageForStar(3), distribution.percentTextForStar(3)),
                    _buildRatingRow(context, '2', distribution.percentageForStar(2), distribution.percentTextForStar(2)),
                    _buildRatingRow(context, '1', distribution.percentageForStar(1), distribution.percentTextForStar(1)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12.0),

            // Right Review Preview Card (genuine actual reviews only)
            Expanded(
              flex: 6,
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: cs.outline, width: 0.8),
                ),
                child: reviewsPreview.hasActualReviews
                    ? Builder(
                        builder: (context) {
                          final rev = reviewsPreview.actualReviews.first;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 16.0,
                                    backgroundImage: AssetImage('assets/images/mechanic_avatar.png'),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rev.userName,
                                          style: TextStyle(
                                            fontSize: 13.0,
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          rev.dateText,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6.0),
                              Row(
                                children: List.generate(
                                  5,
                                  (index) => Icon(
                                    Icons.star_rounded,
                                    color: index < rev.rating ? AppColors.starGold : cs.outline,
                                    size: 14.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6.0),
                              Text(
                                rev.comment,
                                style: TextStyle(
                                  fontSize: 11.0,
                                  height: 1.3,
                                  color: cs.onSurface,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          );
                        },
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          child: Text(
                            'No customer reviews yet.',
                            style: TextStyle(
                              fontSize: 12.0,
                              color: cs.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingRow(BuildContext context, String star, double percent, String label) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(star, style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(width: 2.0),
          const Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
          const SizedBox(width: 6.0),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: cs.outline,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                minHeight: 6.0,
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          Text(label, style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

