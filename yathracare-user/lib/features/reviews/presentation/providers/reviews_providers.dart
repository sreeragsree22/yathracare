import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/features/reviews/data/models/branch_review_model.dart';
import 'package:yathra_care/features/reviews/data/models/review_item_model.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';
import 'package:yathra_care/features/reviews/data/repositories/reviews_repository.dart';

export 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepository();
});

class UserReviewsState {
  final bool isLoading;
  final bool isSubmitting;
  final String? error;
  final String? submitError;
  final String? submitSuccess;
  final List<ReviewedItemModel> reviewed;
  final List<ToReviewItemModel> toReview;

  const UserReviewsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
    this.submitError,
    this.submitSuccess,
    this.reviewed = const [],
    this.toReview = const [],
  });

  UserReviewsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    String? submitError,
    bool clearSubmitError = false,
    String? submitSuccess,
    bool clearSubmitSuccess = false,
    List<ReviewedItemModel>? reviewed,
    List<ToReviewItemModel>? toReview,
  }) {
    return UserReviewsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      submitSuccess: clearSubmitSuccess ? null : (submitSuccess ?? this.submitSuccess),
      reviewed: reviewed ?? this.reviewed,
      toReview: toReview ?? this.toReview,
    );
  }
}

class UserReviewsNotifier extends StateNotifier<UserReviewsState> {
  final ReviewsRepository _repository;

  UserReviewsNotifier(this._repository) : super(const UserReviewsState());

  Future<void> loadUserReviews() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _repository.getUserReviews();
      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          clearError: true,
          reviewed: response.reviewed,
          toReview: response.toReview,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message ?? 'Failed to load reviews',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> submitReview({
    required String branchId,
    required int rating,
    String? reviewText,
    String? categoryId,
  }) async {
    state = state.copyWith(
      isSubmitting: true,
      clearSubmitError: true,
      clearSubmitSuccess: true,
    );

    try {
      final res = await _repository.submitBranchReview(
        branchId: branchId,
        rating: rating,
        reviewText: reviewText,
        categoryId: categoryId,
      );

      if (res.success) {
        state = state.copyWith(
          isSubmitting: false,
          submitSuccess: res.message.isNotEmpty ? res.message : 'Review submitted successfully',
          clearSubmitError: true,
        );
        // Refresh User Reviews from backend so reviewed booking moves from to_review to reviewed
        await loadUserReviews();
        return true;
      } else {
        state = state.copyWith(
          isSubmitting: false,
          submitError: res.message.isNotEmpty ? res.message : 'Failed to submit review',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        submitError: e.toString(),
      );
      return false;
    }
  }
}

final userReviewsProvider = StateNotifierProvider<UserReviewsNotifier, UserReviewsState>((ref) {
  final repo = ref.watch(reviewsRepositoryProvider);
  return UserReviewsNotifier(repo);
});

final hasRatedAppProvider = StateProvider<bool>((ref) => false);

class ReviewsNotifier extends StateNotifier<List<ReviewItemModel>> {
  final Ref _ref;

  ReviewsNotifier(ReviewsRepository repository, this._ref)
      : super(repository.getInitialReviews());

  void submitReview({
    required String reviewId,
    double? appRating,
    required double providerRating,
    String? comment,
  }) {
    if (appRating != null && appRating > 0) {
      _ref.read(hasRatedAppProvider.notifier).state = true;
    }

    state = state.map((item) {
      if (item.id == reviewId) {
        return item.copyWith(
          isReviewed: true,
          userRating: providerRating,
          userComment: comment?.trim().isNotEmpty == true
              ? comment!.trim()
              : 'Service completed and reviewed.',
          reviewedDate: '13 May 2026',
        );
      }
      return item;
    }).toList();
  }
}

final reviewsProvider =
    StateNotifierProvider<ReviewsNotifier, List<ReviewItemModel>>((ref) {
  final repo = ref.watch(reviewsRepositoryProvider);
  return ReviewsNotifier(repo, ref);
});

// Branch Reviews State & Notifier for Service Details
class BranchReviewsParams {
  final String branchId;
  final String? categorySlug;

  const BranchReviewsParams({
    required this.branchId,
    this.categorySlug,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchReviewsParams &&
          runtimeType == other.runtimeType &&
          branchId == other.branchId &&
          categorySlug == other.categorySlug;

  @override
  int get hashCode => branchId.hashCode ^ (categorySlug?.hashCode ?? 0);
}

class BranchReviewsState {
  final bool isLoading;
  final bool isLoadingMore;
  final bool isSubmitting;
  final String? error;
  final String? submitError;
  final String? submitSuccess;
  final BranchReviewsResponse? response;
  final List<BranchReviewItem> reviews;
  final RatingSummary ratingSummary;
  final ReviewPagination pagination;

  const BranchReviewsState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.error,
    this.submitError,
    this.submitSuccess,
    this.response,
    this.reviews = const [],
    this.ratingSummary = const RatingSummary(),
    this.pagination = const ReviewPagination(),
  });

  bool get hasMore => pagination.hasMore;

  BranchReviewsState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    String? submitError,
    bool clearSubmitError = false,
    String? submitSuccess,
    bool clearSubmitSuccess = false,
    BranchReviewsResponse? response,
    List<BranchReviewItem>? reviews,
    RatingSummary? ratingSummary,
    ReviewPagination? pagination,
  }) {
    return BranchReviewsState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      submitSuccess:
          clearSubmitSuccess ? null : (submitSuccess ?? this.submitSuccess),
      response: response ?? this.response,
      reviews: reviews ?? this.reviews,
      ratingSummary: ratingSummary ?? this.ratingSummary,
      pagination: pagination ?? this.pagination,
    );
  }
}

class BranchReviewsNotifier extends StateNotifier<BranchReviewsState> {
  final ReviewsRepository _repository;
  final BranchReviewsParams _params;

  BranchReviewsNotifier(this._repository, this._params)
      : super(const BranchReviewsState()) {
    loadInitial();
  }

  Future<void> loadInitial() async {
    if (_params.branchId.trim().isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Invalid branch ID',
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final res = await _repository.fetchBranchReviews(
        branchId: _params.branchId,
        categoryId: _params.categorySlug,
        page: 1,
        perPage: 10,
      );

      if (res.success) {
        state = state.copyWith(
          isLoading: false,
          response: res,
          reviews: res.reviews,
          ratingSummary: res.ratingSummary,
          pagination: res.pagination,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: res.message.isNotEmpty
              ? res.message
              : 'Failed to load reviews for this branch',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);

    final nextPage = state.pagination.currentPage + 1;
    try {
      final res = await _repository.fetchBranchReviews(
        branchId: _params.branchId,
        categoryId: _params.categorySlug,
        page: nextPage,
        perPage: 10,
      );

      if (res.success) {
        final existingIds = state.reviews.map((r) => r.id).toSet();
        final newItems =
            res.reviews.where((r) => !existingIds.contains(r.id)).toList();

        state = state.copyWith(
          isLoadingMore: false,
          response: res,
          reviews: [...state.reviews, ...newItems],
          ratingSummary: res.ratingSummary.reviewCount > 0
              ? res.ratingSummary
              : state.ratingSummary,
          pagination: res.pagination,
        );
      } else {
        state = state.copyWith(isLoadingMore: false);
      }
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<bool> submitReview({
    required int rating,
    String? reviewText,
  }) async {
    if (state.isSubmitting) return false;

    // Check auth token
    final token = await AuthSession.instance.getToken();
    if (token == null || token.trim().isEmpty) {
      state = state.copyWith(
        submitError:
            'Please sign in with your mobile number to submit a review.',
      );
      return false;
    }

    state = state.copyWith(
      isSubmitting: true,
      clearSubmitError: true,
      clearSubmitSuccess: true,
    );

    try {
      final res = await _repository.submitBranchReview(
        branchId: _params.branchId,
        rating: rating,
        reviewText: reviewText,
        categoryId: _params.categorySlug,
      );

      if (res.success) {
        state = state.copyWith(
          isSubmitting: false,
          submitSuccess: res.message.isNotEmpty
              ? res.message
              : 'Review submitted successfully',
          clearSubmitError: true,
        );

        // Refresh reviews and rating summary
        await loadInitial();
        return true;
      } else {
        state = state.copyWith(
          isSubmitting: false,
          submitError: res.message.isNotEmpty
              ? res.message
              : 'Failed to submit review',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        submitError: e.toString(),
      );
      return false;
    }
  }
}

final branchReviewsProvider = StateNotifierProvider.family<
    BranchReviewsNotifier, BranchReviewsState, BranchReviewsParams>((ref, params) {
  final repo = ref.watch(reviewsRepositoryProvider);
  return BranchReviewsNotifier(repo, params);
});
