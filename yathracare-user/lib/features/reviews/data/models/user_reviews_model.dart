class ReviewedItemModel {
  final dynamic reviewId;
  final String branchId;
  final String branchName;
  final String categorySlug;
  final String? bookingReference;
  final double rating;
  final String? reviewText;
  final String? reply;
  final DateTime? createdAt;
  final String? createdAtRaw;

  const ReviewedItemModel({
    required this.reviewId,
    required this.branchId,
    required this.branchName,
    required this.categorySlug,
    this.bookingReference,
    required this.rating,
    this.reviewText,
    this.reply,
    this.createdAt,
    this.createdAtRaw,
  });

  factory ReviewedItemModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final dateStr = json['created_at']?.toString();
    if (dateStr != null && dateStr.isNotEmpty) {
      parsedDate = DateTime.tryParse(dateStr);
    }

    return ReviewedItemModel(
      reviewId: json['review_id'],
      branchId: json['branch_id']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? 'Service Branch',
      categorySlug: json['category_slug']?.toString() ?? 'workshop',
      bookingReference: json['booking_reference']?.toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      reviewText: json['review_text']?.toString(),
      reply: json['reply']?.toString(),
      createdAt: parsedDate,
      createdAtRaw: dateStr,
    );
  }

  String get formattedDate {
    if (createdAt != null) {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final day = createdAt!.day.toString().padLeft(2, '0');
      final month = months[createdAt!.month - 1];
      final year = createdAt!.year;
      return '$day $month $year';
    }
    return createdAtRaw ?? '';
  }
}

class ToReviewItemModel {
  final dynamic bookingId;
  final String bookingNumber;
  final String branchId;
  final String branchName;
  final String categorySlug;
  final String serviceName;
  final String? vehicleDetails;
  final DateTime? completedAt;
  final String? completedAtRaw;
  final double? totalAmount;

  const ToReviewItemModel({
    required this.bookingId,
    required this.bookingNumber,
    required this.branchId,
    required this.branchName,
    required this.categorySlug,
    required this.serviceName,
    this.vehicleDetails,
    this.completedAt,
    this.completedAtRaw,
    this.totalAmount,
  });

  factory ToReviewItemModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final dateStr = json['completed_at']?.toString();
    if (dateStr != null && dateStr.isNotEmpty) {
      parsedDate = DateTime.tryParse(dateStr);
    }

    return ToReviewItemModel(
      bookingId: json['booking_id'],
      bookingNumber: json['booking_number']?.toString() ?? '',
      branchId: json['branch_id']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? 'Service Branch',
      categorySlug: json['category_slug']?.toString() ?? 'workshop',
      serviceName: json['service_name']?.toString() ?? 'Automotive Service',
      vehicleDetails: json['vehicle_details']?.toString(),
      completedAt: parsedDate,
      completedAtRaw: dateStr,
      totalAmount: (json['total_amount'] as num?)?.toDouble(),
    );
  }

  String get formattedDate {
    if (completedAt != null) {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final day = completedAt!.day.toString().padLeft(2, '0');
      final month = months[completedAt!.month - 1];
      final year = completedAt!.year;
      return '$day $month $year';
    }
    return completedAtRaw ?? '';
  }
}

class UserReviewsResponse {
  final bool success;
  final String? message;
  final List<ReviewedItemModel> reviewed;
  final List<ToReviewItemModel> toReview;

  const UserReviewsResponse({
    required this.success,
    this.message,
    this.reviewed = const [],
    this.toReview = const [],
  });

  factory UserReviewsResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final message = json['message'] as String?;

    final data = json['data'];
    if (data is Map<String, dynamic>) {
      final reviewedList = (data['reviewed'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(ReviewedItemModel.fromJson)
              .toList() ??
          const [];

      final toReviewList = (data['to_review'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(ToReviewItemModel.fromJson)
              .toList() ??
          const [];

      return UserReviewsResponse(
        success: success,
        message: message,
        reviewed: reviewedList,
        toReview: toReviewList,
      );
    }

    return UserReviewsResponse(
      success: success,
      message: message,
      reviewed: const [],
      toReview: const [],
    );
  }
}
