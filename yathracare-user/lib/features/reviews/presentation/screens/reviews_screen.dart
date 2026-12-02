import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';
import 'package:yathra_care/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:yathra_care/features/reviews/presentation/widgets/reviewed_service_card_widget.dart';
import 'package:yathra_care/features/reviews/presentation/widgets/to_review_card_widget.dart';
import 'package:yathra_care/features/reviews/presentation/widgets/write_review_card_widget.dart';

class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({super.key});

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  String _searchQuery = '';
  bool _isSearching = false;
  ToReviewItemModel? _activeWritingBooking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userReviewsProvider.notifier).loadUserReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final userReviewsState = ref.watch(userReviewsProvider);

    final toReviewItems = userReviewsState.toReview;
    final reviewedItems = userReviewsState.reviewed;

    final filteredToReview = toReviewItems.where((item) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return item.serviceName.toLowerCase().contains(q) ||
          item.branchName.toLowerCase().contains(q) ||
          item.categorySlug.toLowerCase().contains(q) ||
          item.bookingNumber.toLowerCase().contains(q) ||
          (item.vehicleDetails != null && item.vehicleDetails!.toLowerCase().contains(q));
    }).toList();

    final filteredReviewed = reviewedItems.where((item) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return item.branchName.toLowerCase().contains(q) ||
          item.categorySlug.toLowerCase().contains(q) ||
          (item.reviewText != null && item.reviewText!.toLowerCase().contains(q)) ||
          (item.bookingReference != null && item.bookingReference!.toLowerCase().contains(q));
    }).toList();

    // Average rating calculation
    final avgRating = reviewedItems.isNotEmpty
        ? (reviewedItems.map((r) => r.rating).reduce((a, b) => a + b) / reviewedItems.length)
            .toStringAsFixed(1)
        : '5.0';

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: TextStyle(color: cs.onSurface),
                decoration: InputDecoration(
                  hintText: 'Search reviews or services...',
                  hintStyle: TextStyle(color: cs.onSurfaceVariant),
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : Column(
                children: [
                  Text(
                    'Your Reviews',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    'Share your experience & help others',
                    style: TextStyle(
                      fontSize: 11.0,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: cs.onSurface),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(userReviewsProvider.notifier).loadUserReviews();
          },
          child: userReviewsState.isLoading && toReviewItems.isEmpty && reviewedItems.isEmpty
              ? Center(
                  child: CircularProgressIndicator(color: cs.primary),
                )
              : userReviewsState.error != null && toReviewItems.isEmpty && reviewedItems.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline_rounded, size: 48.0, color: AppColors.sosRed),
                            const SizedBox(height: 12.0),
                            Text(
                              userReviewsState.error!,
                              style: TextStyle(fontSize: 14.0, color: cs.onSurfaceVariant),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16.0),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  ref.read(userReviewsProvider.notifier).loadUserReviews(),
                              icon: const Icon(Icons.refresh_rounded, size: 16.0),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: cs.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Summary Stats Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF1FF),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: Row(
                              children: [
                                // Left: Reviews Given
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.reviews,
                                        width: 28.0,
                                        height: 28.0,
                                      ),
                                      const SizedBox(height: 6.0),
                                      Text(
                                        '${reviewedItems.length}',
                                        style: const TextStyle(
                                          fontSize: 16.0,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 2.0),
                                      const Text(
                                        'Reviews Given',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(height: 48.0, width: 1.0, color: Colors.black12),
                                // Right: Avg.Rating
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.starIcon,
                                        width: 28.0,
                                        height: 28.0,
                                      ),
                                      const SizedBox(height: 6.0),
                                      Text(
                                        avgRating,
                                        style: const TextStyle(
                                          fontSize: 16.0,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 2.0),
                                      const Text(
                                        'Avg.Rating',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // Active Write a Review Form Card
                          if (_activeWritingBooking != null) ...[
                            WriteReviewCardWidget(
                              booking: _activeWritingBooking!,
                              onSubmitted: () {
                                setState(() {
                                  _activeWritingBooking = null;
                                });
                              },
                              onCancel: () {
                                setState(() {
                                  _activeWritingBooking = null;
                                });
                              },
                            ),
                            const SizedBox(height: 12.0),
                          ],

                          // Section: To Review (Pending eligible completed bookings)
                          if (filteredToReview.isNotEmpty) ...[
                            Text(
                              'To Review (${filteredToReview.length})',
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              'Share your experience with your recent services',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12.0),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredToReview.length,
                              itemBuilder: (context, index) {
                                final item = filteredToReview[index];
                                return ToReviewCardWidget(
                                  item: item,
                                  onWriteReview: () {
                                    setState(() {
                                      _activeWritingBooking = item;
                                    });
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16.0),
                          ],

                          // Section: Reviewed Service
                          Text(
                            'Reviewed Services (${reviewedItems.length})',
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12.0),

                          if (filteredReviewed.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 24.0),
                                child: Text(
                                  toReviewItems.isEmpty && reviewedItems.isEmpty
                                      ? 'No reviews or completed services found.'
                                      : 'No reviewed services yet',
                                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredReviewed.length,
                              itemBuilder: (context, index) {
                                final item = filteredReviewed[index];
                                return ReviewedServiceCardWidget(item: item);
                              },
                            ),
                          const SizedBox(height: 24.0),
                        ],
                      ),
                    ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }
}
