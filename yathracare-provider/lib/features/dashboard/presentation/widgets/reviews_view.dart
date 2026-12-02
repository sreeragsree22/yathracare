import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/customer_review_card.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/rating_summary_card.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';

class ReviewsView extends ConsumerStatefulWidget {
  const ReviewsView({super.key});

  @override
  ConsumerState<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends ConsumerState<ReviewsView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(dashboardReviewsProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(dashboardSummaryProvider);
    final activeFilter = ref.watch(reviewFilterTabProvider);
    final reviews = ref.watch(filteredReviewsProvider);
    final reviewsState = ref.watch(dashboardReviewsProvider);

    // Use scoped rating and review count directly from reviewsState.
    // Do not substitute provider-wide summary when a selected branch or category has zero reviews.
    final effectiveAvg = reviewsState.averageRating;
    final effectiveTotal = reviewsState.totalReviews;
    final effectiveBreakdown = reviewsState.ratingBreakdown;

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(dashboardReviewsProvider.notifier).loadReviews(isRefresh: true),
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Title & Subtitle
            Text(
              'Customer Reviews',
              style: AppTextStyles.headingMedium(color: AppColors.textHeadingBlue)
                  .copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'See what customers say about your service.',
              style:
                  AppTextStyles.bodySmall(color: AppColors.textSubBlue).copyWith(
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 12),

            // Rating Breakdown Card
            RatingSummaryCard(
              averageRating: effectiveAvg,
              totalReviews: effectiveTotal,
              breakdown: effectiveBreakdown,
            ),
            const SizedBox(height: 14),

            // Filter Chips Row (All, 5 Star, 4 Star, Recent)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'All($effectiveTotal)',
                    isSelected: activeFilter == 'all',
                    onTap: () =>
                        ref.read(reviewFilterTabProvider.notifier).state = 'all',
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: '5 Star',
                    isSelected: activeFilter == '5_star',
                    onTap: () => ref
                        .read(reviewFilterTabProvider.notifier)
                        .state = '5_star',
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: '4 Star',
                    isSelected: activeFilter == '4_star',
                    onTap: () => ref
                        .read(reviewFilterTabProvider.notifier)
                        .state = '4_star',
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Recent',
                    isSelected: activeFilter == 'recent',
                    onTap: () => ref
                        .read(reviewFilterTabProvider.notifier)
                        .state = 'recent',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Reviews List / Loading / Error / Empty States
            if (reviewsState.isLoading && reviews.isEmpty) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                ),
              ),
            ] else if (reviewsState.errorMessage != null && reviews.isEmpty) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 36,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        reviewsState.errorMessage!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => ref
                            .read(dashboardReviewsProvider.notifier)
                            .loadReviews(isRefresh: true),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1072F7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (reviews.isEmpty) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(36.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.rate_review_outlined,
                        color: Color(0xFF94A3B8),
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No reviews found for this filter',
                        style: AppTextStyles.bodyMedium(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return CustomerReviewCard(review: reviews[index]);
                },
              ),

              // Pagination Loading Spinner
              if (reviewsState.isLoadingMore) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                ),
              ],
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1072F7)
              : AppColors.filterChipInactiveBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption(
            color: isSelected ? Colors.white : AppColors.filterChipInactiveText,
          ).copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
