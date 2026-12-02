import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/reviews/data/models/branch_review_model.dart';
import 'package:yathra_care/features/reviews/presentation/providers/reviews_providers.dart';

class CustomerReviewsScreen extends ConsumerStatefulWidget {
  final String branchId;
  final String? branchName;
  final String categorySlug;
  final WorkshopModel? workshop;

  const CustomerReviewsScreen({
    super.key,
    this.branchId = '',
    this.branchName,
    this.categorySlug = 'workshop',
    this.workshop,
  });

  CustomerReviewsScreen.forWorkshop({
    super.key,
    required WorkshopModel this.workshop,
  })  : branchId = workshop.id,
        branchName = workshop.name,
        categorySlug = 'workshop';

  @override
  ConsumerState<CustomerReviewsScreen> createState() =>
      _CustomerReviewsScreenState();
}

class _CustomerReviewsScreenState extends ConsumerState<CustomerReviewsScreen> {
  final ScrollController _scrollController = ScrollController();

  String get _effectiveBranchId => widget.branchId.trim().isNotEmpty
      ? widget.branchId.trim()
      : (widget.workshop?.id.trim() ?? '');

  String get _effectiveCategorySlug => widget.categorySlug.trim().isNotEmpty
      ? widget.categorySlug.trim()
      : 'workshop';

  String get _effectiveBranchName => widget.branchName?.trim().isNotEmpty == true
      ? widget.branchName!.trim()
      : (widget.workshop?.name.trim() ?? '');

  BranchReviewsParams get _params => BranchReviewsParams(
        branchId: _effectiveBranchId,
        categorySlug: _effectiveCategorySlug,
      );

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
      ref.read(branchReviewsProvider(_params).notifier).loadMore();
    }
  }

  void _openAddReviewSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _AddReviewBottomSheet(
        branchId: _effectiveBranchId,
        categorySlug: _effectiveCategorySlug,
        branchName: _effectiveBranchName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final reviewsState = ref.watch(branchReviewsProvider(_params));

    final ratingSummary = reviewsState.ratingSummary;
    final reviews = reviewsState.reviews;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Customer Reviews',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            if (_effectiveBranchName.isNotEmpty)
              Text(
                _effectiveBranchName,
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w400,
                  color: cs.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Add Review',
            icon: const Icon(Icons.rate_review_outlined, color: Color(0xFF0552EB)),
            onPressed: () => _openAddReviewSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(branchReviewsProvider(_params).notifier).loadInitial();
          },
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Rating Summary Card
                _buildSummaryCard(context, ratingSummary),
                const SizedBox(height: 16.0),

                // Section Title Row with Add Review Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Reviews (${ratingSummary.reviewCount > 0 ? ratingSummary.reviewCount : reviews.length})',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _openAddReviewSheet(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0552EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14.0, vertical: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.add, size: 16.0),
                      label: const Text(
                        'Add Review',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14.0),

                // Main Reviews Content
                if (reviewsState.isLoading && reviews.isEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ] else if (reviewsState.error != null && reviews.isEmpty) ...[
                  _buildErrorState(context, reviewsState.error!),
                ] else if (reviews.isEmpty) ...[
                  _buildEmptyState(context),
                ] else ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                    itemBuilder: (context, index) {
                      final item = reviews[index];
                      return _buildReviewCard(context, item);
                    },
                  ),

                  if (reviewsState.isLoadingMore) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ] else if (reviewsState.hasMore) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Center(
                        child: OutlinedButton(
                          onPressed: () {
                            ref
                                .read(branchReviewsProvider(_params).notifier)
                                .loadMore();
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: cs.outline),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: const Text('Load More Reviews'),
                        ),
                      ),
                    ),
                  ],
                ],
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

  Widget _buildSummaryCard(BuildContext context, RatingSummary summary) {
    final cs = Theme.of(context).colorScheme;
    final dist = summary.distribution;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Score & Stars
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  summary.averageRating > 0
                      ? summary.averageRating.toStringAsFixed(1)
                      : '0.0',
                  style: TextStyle(
                    fontSize: 36.0,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < summary.averageRating.round()
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.starGold,
                      size: 16.0,
                    ),
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  summary.reviewCount > 0
                      ? '${summary.reviewCount} Reviews'
                      : 'No Reviews',
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 90.0,
            width: 1.0,
            color: cs.outline.withAlpha(120),
            margin: const EdgeInsets.symmetric(horizontal: 12.0),
          ),

          // Right: Distribution Bars
          Expanded(
            flex: 6,
            child: Column(
              children: [
                _buildDistributionRow(context, 5, dist.fraction(5), dist.pctText(5)),
                _buildDistributionRow(context, 4, dist.fraction(4), dist.pctText(4)),
                _buildDistributionRow(context, 3, dist.fraction(3), dist.pctText(3)),
                _buildDistributionRow(context, 2, dist.fraction(2), dist.pctText(2)),
                _buildDistributionRow(context, 1, dist.fraction(1), dist.pctText(1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionRow(
      BuildContext context, int star, double fraction, String pct) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(
            '$star',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(width: 4.0),
          const Icon(Icons.star_rounded, size: 12.0, color: AppColors.starGold),
          const SizedBox(width: 6.0),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 5.0,
                backgroundColor: cs.outline.withAlpha(70),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.starGold),
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          SizedBox(
            width: 32.0,
            child: Text(
              pct,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w500,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(BuildContext context, BranchReviewItem item) {
    final cs = Theme.of(context).colorScheme;
    final ratingInt = item.rating.round().clamp(1, 5);

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20.0,
                backgroundColor: const Color(0xFF0552EB).withAlpha(30),
                child: Text(
                  item.userName.isNotEmpty
                      ? item.userName.substring(0, 1).toUpperCase()
                      : 'U',
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0552EB),
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.userName,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      item.dateText,
                      style: TextStyle(
                        fontSize: 11.0,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                decoration: BoxDecoration(
                  color: AppColors.starGold.withAlpha(30),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.starGold, size: 14.0),
                    const SizedBox(width: 3.0),
                    Text(
                      item.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < ratingInt ? Icons.star_rounded : Icons.star_border_rounded,
                    color: AppColors.starGold,
                    size: 15.0,
                  ),
                ),
              ),
              const SizedBox(width: 6.0),
              Text(
                '(${item.rating.toStringAsFixed(1)}/5)',
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (item.comment.trim().isNotEmpty) ...[
            const SizedBox(height: 8.0),
            Text(
              item.comment.trim(),
              style: TextStyle(
                fontSize: 13.0,
                height: 1.4,
                color: cs.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 48.0,
            color: cs.onSurfaceVariant.withAlpha(150),
          ),
          const SizedBox(height: 12.0),
          Text(
            'No reviews yet for this branch',
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            'Be the first customer to share your experience!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16.0),
          ElevatedButton.icon(
            onPressed: () => _openAddReviewSheet(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0552EB),
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 16.0),
            label: const Text(
              'Write a Review',
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 42.0,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 10.0),
          Text(
            'Unable to load reviews',
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.0,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14.0),
          OutlinedButton(
            onPressed: () {
              ref
                  .read(branchReviewsProvider(_params).notifier)
                  .loadInitial();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}

class _AddReviewBottomSheet extends ConsumerStatefulWidget {
  final String branchId;
  final String categorySlug;
  final String branchName;

  const _AddReviewBottomSheet({
    required this.branchId,
    required this.categorySlug,
    required this.branchName,
  });

  @override
  ConsumerState<_AddReviewBottomSheet> createState() =>
      _AddReviewBottomSheetState();
}

class _AddReviewBottomSheetState extends ConsumerState<_AddReviewBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  int _selectedRating = 5;
  String? _validationError;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String _ratingLabel(int r) {
    switch (r) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return '';
    }
  }

  Future<void> _submit() async {
    if (_selectedRating < 1 || _selectedRating > 5) {
      setState(() => _validationError = 'Please select a star rating from 1 to 5');
      return;
    }

    setState(() => _validationError = null);

    final params = BranchReviewsParams(
      branchId: widget.branchId,
      categorySlug: widget.categorySlug,
    );

    final success = await ref
        .read(branchReviewsProvider(params).notifier)
        .submitReview(
          rating: _selectedRating,
          reviewText: _commentController.text.trim(),
        );

    if (!mounted) return;

    final state = ref.read(branchReviewsProvider(params));

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.submitSuccess ?? 'Review submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      final msg = state.submitError ?? 'Failed to submit review';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final params = BranchReviewsParams(
      branchId: widget.branchId,
      categorySlug: widget.categorySlug,
    );
    final state = ref.watch(branchReviewsProvider(params));
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 20.0,
        right: 20.0,
        top: 20.0,
        bottom: bottomInset + 20.0,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Write a Review',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            if (widget.branchName.isNotEmpty) ...[
              Text(
                widget.branchName,
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12.0),
            ],
            const Divider(),
            const SizedBox(height: 12.0),

            // Rating Selector
            Center(
              child: Column(
                children: [
                  Text(
                    'Your Rating',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      final isSelected = starValue <= _selectedRating;
                      return IconButton(
                        iconSize: 34.0,
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        icon: Icon(
                          isSelected
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: isSelected
                              ? AppColors.starGold
                              : cs.onSurfaceVariant.withAlpha(100),
                        ),
                        onPressed: state.isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _selectedRating = starValue;
                                  _validationError = null;
                                });
                              },
                      );
                    }),
                  ),
                  Text(
                    _ratingLabel(_selectedRating),
                    style: const TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0552EB),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            if (_validationError != null) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  _validationError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12.0),
                ),
              ),
            ],

            // Written Review Field
            Text(
              'Your Review (Optional)',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8.0),
            TextField(
              controller: _commentController,
              enabled: !state.isSubmitting,
              maxLines: 4,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText:
                    'Tell others what you liked about this service, timeliness, staff behavior, etc.',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: cs.onSurfaceVariant.withAlpha(150),
                ),
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: cs.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: cs.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: const BorderSide(color: Color(0xFF0552EB), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16.0),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48.0,
              child: ElevatedButton(
                onPressed: state.isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0552EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 22.0,
                        height: 22.0,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Submit Review',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
