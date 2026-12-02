import 'package:yathracare_provider/core/constants/service_identifiers.dart';

final class ProviderReviewModel {
  const ProviderReviewModel({
    required this.id,
    this.branchId,
    this.categoryId,
    required this.userName,
    this.avatarUrl,
    required this.rating,
    required this.comment,
    required this.timeAgo,
    this.createdAt,
    this.reply,
  });

  final String id;
  final String? branchId;
  final String? categoryId;
  final String userName;
  final String? avatarUrl;
  final double rating;
  final String comment;
  final String timeAgo;
  final DateTime? createdAt;
  final String? reply;

  /// Returns the canonical display name for the service associated with this review.
  String get serviceName {
    if (categoryId != null && categoryId!.trim().isNotEmpty) {
      return ServiceIdentifiers.getDisplayName(categoryId!);
    }
    return 'Service';
  }

  ProviderReviewModel copyWith({
    String? id,
    String? branchId,
    String? categoryId,
    String? userName,
    String? avatarUrl,
    double? rating,
    String? comment,
    String? timeAgo,
    DateTime? createdAt,
    String? reply,
  }) {
    return ProviderReviewModel(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      categoryId: categoryId ?? this.categoryId,
      userName: userName ?? this.userName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      timeAgo: timeAgo ?? this.timeAgo,
      createdAt: createdAt ?? this.createdAt,
      reply: reply ?? this.reply,
    );
  }

  factory ProviderReviewModel.fromJson(Map<String, dynamic> json) {
    final catId = json['category_id']?.toString() ??
        json['category_slug']?.toString() ??
        json['category']?.toString();

    final rawName = json['customer_name']?.toString() ??
        json['user_name']?.toString();

    final rawComment = json['review_text']?.toString() ??
        json['comment']?.toString();

    final rawDate = json['date_text']?.toString() ??
        json['time_ago']?.toString();

    return ProviderReviewModel(
      id: (json['id'] ?? '').toString(),
      branchId: json['branch_id']?.toString(),
      categoryId: catId != null && catId.trim().isNotEmpty
          ? ServiceIdentifiers.normalize(catId)
          : null,
      userName: rawName != null && rawName.trim().isNotEmpty
          ? rawName.trim()
          : 'Customer',
      avatarUrl: json['avatar_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      comment: rawComment != null && rawComment.trim().isNotEmpty
          ? rawComment.trim()
          : '',
      timeAgo: rawDate != null && rawDate.trim().isNotEmpty
          ? rawDate.trim()
          : 'Recently',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      reply: json['reply']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'branch_id': branchId,
      'category_id': categoryId,
      'user_name': userName,
      'customer_name': userName,
      'avatar_url': avatarUrl,
      'rating': rating,
      'comment': comment,
      'review_text': comment,
      'time_ago': timeAgo,
      'date_text': timeAgo,
      'created_at': createdAt?.toIso8601String(),
      'reply': reply,
    };
  }
}

class ProviderReviewsPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const ProviderReviewsPagination({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 15,
    this.total = 0,
  });

  bool get hasMore => currentPage < lastPage;

  factory ProviderReviewsPagination.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProviderReviewsPagination();
    return ProviderReviewsPagination(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 15,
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

class ProviderReviewsResponse {
  final bool success;
  final String message;
  final double averageRating;
  final int totalReviews;
  final double providerAverageRating;
  final int providerTotalReviews;
  final Map<String, dynamic> filters;
  final Map<int, double> ratingBreakdown;
  final List<ProviderReviewModel> reviews;
  final ProviderReviewsPagination pagination;

  const ProviderReviewsResponse({
    this.success = true,
    this.message = '',
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.providerAverageRating = 0.0,
    this.providerTotalReviews = 0,
    this.filters = const {},
    this.ratingBreakdown = const {},
    this.reviews = const [],
    this.pagination = const ProviderReviewsPagination(),
  });

  factory ProviderReviewsResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final message = json['message']?.toString() ?? '';
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawReviews = data['reviews'];
    final List<ProviderReviewModel> parsedReviews = [];
    if (rawReviews is List) {
      for (final item in rawReviews) {
        if (item is Map<String, dynamic>) {
          parsedReviews.add(ProviderReviewModel.fromJson(item));
        }
      }
    }

    final rawFilters = data['filters'] is Map<String, dynamic>
        ? data['filters'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawSummary = data['rating_summary'] is Map<String, dynamic>
        ? data['rating_summary'] as Map<String, dynamic>
        : null;

    final avgRating = (data['average_rating'] as num?)?.toDouble() ??
        (rawSummary?['average_rating'] as num?)?.toDouble() ??
        (parsedReviews.isNotEmpty
            ? parsedReviews.map((r) => r.rating).reduce((a, b) => a + b) /
                parsedReviews.length
            : 0.0);

    final totalCount = (data['total_reviews'] as num?)?.toInt() ??
        (rawSummary?['review_count'] as num?)?.toInt() ??
        (data['pagination'] is Map
            ? (data['pagination']['total'] as num?)?.toInt()
            : null) ??
        parsedReviews.length;

    final providerAvg =
        (data['provider_average_rating'] as num?)?.toDouble() ?? avgRating;
    final providerTotal =
        (data['provider_total_reviews'] as num?)?.toInt() ?? totalCount;

    // Calculate or parse rating distribution breakdown
    final Map<int, double> breakdown = {};
    final rawDist = (rawSummary?['distribution'] is Map<String, dynamic>)
        ? rawSummary!['distribution'] as Map<String, dynamic>
        : (data['distribution'] is Map<String, dynamic>
            ? data['distribution'] as Map<String, dynamic>
            : null);

    if (rawDist != null) {
      breakdown[5] = ((rawDist['five_star'] as num?)?.toDouble() ?? 0.0) / 100.0;
      breakdown[4] = ((rawDist['four_star'] as num?)?.toDouble() ?? 0.0) / 100.0;
      breakdown[3] = ((rawDist['three_star'] as num?)?.toDouble() ?? 0.0) / 100.0;
      breakdown[2] = ((rawDist['two_star'] as num?)?.toDouble() ?? 0.0) / 100.0;
      breakdown[1] = ((rawDist['one_star'] as num?)?.toDouble() ?? 0.0) / 100.0;
    } else if (parsedReviews.isNotEmpty) {
      final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      for (final r in parsedReviews) {
        final star = r.rating.round().clamp(1, 5);
        counts[star] = (counts[star] ?? 0) + 1;
      }
      final total = parsedReviews.length;
      breakdown[5] = counts[5]! / total;
      breakdown[4] = counts[4]! / total;
      breakdown[3] = counts[3]! / total;
      breakdown[2] = counts[2]! / total;
      breakdown[1] = counts[1]! / total;
    } else {
      breakdown[5] = 0.0;
      breakdown[4] = 0.0;
      breakdown[3] = 0.0;
      breakdown[2] = 0.0;
      breakdown[1] = 0.0;
    }

    final pagination = ProviderReviewsPagination.fromJson(
      data['pagination'] as Map<String, dynamic>?,
    );

    return ProviderReviewsResponse(
      success: success,
      message: message,
      averageRating: avgRating,
      totalReviews: totalCount,
      providerAverageRating: providerAvg,
      providerTotalReviews: providerTotal,
      filters: rawFilters,
      ratingBreakdown: breakdown,
      reviews: parsedReviews,
      pagination: pagination,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'data': {
          'average_rating': averageRating,
          'total_reviews': totalReviews,
          'provider_average_rating': providerAverageRating,
          'provider_total_reviews': providerTotalReviews,
          'filters': filters,
          'reviews': reviews.map((r) => r.toJson()).toList(),
          'pagination': pagination.toJson(),
        },
      };
}
