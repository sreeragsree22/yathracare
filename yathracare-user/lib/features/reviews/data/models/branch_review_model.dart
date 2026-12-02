class RatingDistribution {
  final double fiveStar;
  final double fourStar;
  final double threeStar;
  final double twoStar;
  final double oneStar;

  const RatingDistribution({
    this.fiveStar = 0.0,
    this.fourStar = 0.0,
    this.threeStar = 0.0,
    this.twoStar = 0.0,
    this.oneStar = 0.0,
  });

  factory RatingDistribution.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RatingDistribution();
    return RatingDistribution(
      fiveStar: (json['five_star'] as num?)?.toDouble() ?? 0.0,
      fourStar: (json['four_star'] as num?)?.toDouble() ?? 0.0,
      threeStar: (json['three_star'] as num?)?.toDouble() ?? 0.0,
      twoStar: (json['two_star'] as num?)?.toDouble() ?? 0.0,
      oneStar: (json['one_star'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'five_star': fiveStar,
        'four_star': fourStar,
        'three_star': threeStar,
        'two_star': twoStar,
        'one_star': oneStar,
      };

  double fraction(int star) {
    switch (star) {
      case 5:
        return (fiveStar / 100.0).clamp(0.0, 1.0);
      case 4:
        return (fourStar / 100.0).clamp(0.0, 1.0);
      case 3:
        return (threeStar / 100.0).clamp(0.0, 1.0);
      case 2:
        return (twoStar / 100.0).clamp(0.0, 1.0);
      case 1:
        return (oneStar / 100.0).clamp(0.0, 1.0);
      default:
        return 0.0;
    }
  }

  String pctText(int star) {
    switch (star) {
      case 5:
        return '${fiveStar.toInt()}%';
      case 4:
        return '${fourStar.toInt()}%';
      case 3:
        return '${threeStar.toInt()}%';
      case 2:
        return '${twoStar.toInt()}%';
      case 1:
        return '${oneStar.toInt()}%';
      default:
        return '0%';
    }
  }
}

class RatingSummary {
  final double averageRating;
  final int reviewCount;
  final RatingDistribution distribution;

  const RatingSummary({
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.distribution = const RatingDistribution(),
  });

  factory RatingSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RatingSummary();
    return RatingSummary(
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      distribution: RatingDistribution.fromJson(
        json['distribution'] is Map<String, dynamic>
            ? json['distribution'] as Map<String, dynamic>
            : null,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'average_rating': averageRating,
        'review_count': reviewCount,
        'distribution': distribution.toJson(),
      };
}

class BranchReviewItem {
  final String id;
  final String userName;
  final double rating;
  final String dateText;
  final String comment;

  const BranchReviewItem({
    required this.id,
    required this.userName,
    required this.rating,
    required this.dateText,
    required this.comment,
  });

  factory BranchReviewItem.fromJson(Map<String, dynamic> json) {
    return BranchReviewItem(
      id: (json['id'] ?? '').toString(),
      userName: json['user_name']?.toString() ?? 'Customer',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      dateText: json['date_text']?.toString() ??
          json['created_at']?.toString() ??
          'Recently',
      comment: json['comment']?.toString() ??
          json['review_text']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_name': userName,
        'rating': rating,
        'date_text': dateText,
        'comment': comment,
      };
}

class ReviewPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const ReviewPagination({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 10,
    this.total = 0,
  });

  bool get hasMore => currentPage < lastPage;

  factory ReviewPagination.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReviewPagination();
    return ReviewPagination(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'current_page': currentPage,
        'last_page': lastPage,
        'per_page': perPage,
        'total': total,
      };
}

class BranchReviewsResponse {
  final bool success;
  final String message;
  final String branchId;
  final String? categoryId;
  final RatingSummary ratingSummary;
  final List<BranchReviewItem> reviews;
  final ReviewPagination pagination;

  const BranchReviewsResponse({
    required this.success,
    this.message = '',
    required this.branchId,
    this.categoryId,
    this.ratingSummary = const RatingSummary(),
    this.reviews = const [],
    this.pagination = const ReviewPagination(),
  });

  factory BranchReviewsResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final message = json['message']?.toString() ?? '';
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawReviews = data['reviews'];
    final List<BranchReviewItem> parsedReviews;
    if (rawReviews is List) {
      parsedReviews = rawReviews
          .whereType<Map<String, dynamic>>()
          .map(BranchReviewItem.fromJson)
          .toList();
    } else {
      parsedReviews = const [];
    }

    return BranchReviewsResponse(
      success: success,
      message: message,
      branchId: data['branch_id']?.toString() ?? '',
      categoryId: data['category_id']?.toString(),
      ratingSummary: RatingSummary.fromJson(
        data['rating_summary'] is Map<String, dynamic>
            ? data['rating_summary'] as Map<String, dynamic>
            : null,
      ),
      reviews: parsedReviews,
      pagination: ReviewPagination.fromJson(
        data['pagination'] is Map<String, dynamic>
            ? data['pagination'] as Map<String, dynamic>
            : null,
      ),
    );
  }

  BranchReviewsResponse copyWith({
    bool? success,
    String? message,
    String? branchId,
    String? categoryId,
    RatingSummary? ratingSummary,
    List<BranchReviewItem>? reviews,
    ReviewPagination? pagination,
  }) {
    return BranchReviewsResponse(
      success: success ?? this.success,
      message: message ?? this.message,
      branchId: branchId ?? this.branchId,
      categoryId: categoryId ?? this.categoryId,
      ratingSummary: ratingSummary ?? this.ratingSummary,
      reviews: reviews ?? this.reviews,
      pagination: pagination ?? this.pagination,
    );
  }
}

class SubmitReviewRequest {
  final int rating;
  final String? reviewText;
  final String? categoryId;

  const SubmitReviewRequest({
    required this.rating,
    this.reviewText,
    this.categoryId,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'rating': rating,
    };
    if (reviewText != null && reviewText!.trim().isNotEmpty) {
      map['review_text'] = reviewText!.trim();
    }
    if (categoryId != null && categoryId!.trim().isNotEmpty) {
      map['category_id'] = categoryId!.trim();
    }
    return map;
  }
}

class SubmitReviewResponse {
  final bool success;
  final String message;
  final String? reviewId;
  final int? rating;
  final String? reviewText;
  final String? createdAt;

  const SubmitReviewResponse({
    required this.success,
    this.message = '',
    this.reviewId,
    this.rating,
    this.reviewText,
    this.createdAt,
  });

  factory SubmitReviewResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final message = json['message']?.toString() ?? '';
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    return SubmitReviewResponse(
      success: success,
      message: message,
      reviewId: data['id']?.toString(),
      rating: (data['rating'] as num?)?.toInt(),
      reviewText: data['review_text']?.toString(),
      createdAt: data['created_at']?.toString(),
    );
  }
}

