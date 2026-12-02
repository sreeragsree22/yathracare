class ReviewItemModel {
  final String id;
  final String serviceName;
  final String categoryKey;
  final String categoryName;
  final String imagePath;
  final String serviceSpecs; // e.g. "Engine Repair • 12 May 2026"
  final String dateText;
  final bool isVerified;
  final bool isReviewed;
  final double? userRating;
  final String? userComment;
  final String? reviewedDate;

  const ReviewItemModel({
    required this.id,
    required this.serviceName,
    required this.categoryKey,
    required this.categoryName,
    required this.imagePath,
    required this.serviceSpecs,
    required this.dateText,
    this.isVerified = true,
    this.isReviewed = false,
    this.userRating,
    this.userComment,
    this.reviewedDate,
  });

  ReviewItemModel copyWith({
    String? id,
    String? serviceName,
    String? categoryKey,
    String? categoryName,
    String? imagePath,
    String? serviceSpecs,
    String? dateText,
    bool? isVerified,
    bool? isReviewed,
    double? userRating,
    String? userComment,
    String? reviewedDate,
  }) {
    return ReviewItemModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      categoryKey: categoryKey ?? this.categoryKey,
      categoryName: categoryName ?? this.categoryName,
      imagePath: imagePath ?? this.imagePath,
      serviceSpecs: serviceSpecs ?? this.serviceSpecs,
      dateText: dateText ?? this.dateText,
      isVerified: isVerified ?? this.isVerified,
      isReviewed: isReviewed ?? this.isReviewed,
      userRating: userRating ?? this.userRating,
      userComment: userComment ?? this.userComment,
      reviewedDate: reviewedDate ?? this.reviewedDate,
    );
  }
}
