final class ProviderDashboardSummaryModel {
  const ProviderDashboardSummaryModel({
    required this.providerName,
    this.totalServices = 5,
    this.activeServices = 4,
    this.pendingApproval = 1,
    this.averageRating = 4.5,
    this.targetRating = 4.8,
    this.monthlyReward = 2000,
    this.yearlyReward = 10000,
    this.isOnline = true,
    this.totalReviews = 128,
    this.ratingBreakdown = const <int, double>{
      5: 0.78,
      4: 0.14,
      3: 0.05,
      2: 0.02,
      1: 0.01,
    },
  });

  final String providerName;
  final int totalServices;
  final int activeServices;
  final int pendingApproval;
  final double averageRating;
  final double targetRating;
  final int monthlyReward;
  final int yearlyReward;
  final bool isOnline;
  final int totalReviews;
  final Map<int, double> ratingBreakdown;

  ProviderDashboardSummaryModel copyWith({
    String? providerName,
    int? totalServices,
    int? activeServices,
    int? pendingApproval,
    double? averageRating,
    double? targetRating,
    int? monthlyReward,
    int? yearlyReward,
    bool? isOnline,
    int? totalReviews,
    Map<int, double>? ratingBreakdown,
  }) {
    return ProviderDashboardSummaryModel(
      providerName: providerName ?? this.providerName,
      totalServices: totalServices ?? this.totalServices,
      activeServices: activeServices ?? this.activeServices,
      pendingApproval: pendingApproval ?? this.pendingApproval,
      averageRating: averageRating ?? this.averageRating,
      targetRating: targetRating ?? this.targetRating,
      monthlyReward: monthlyReward ?? this.monthlyReward,
      yearlyReward: yearlyReward ?? this.yearlyReward,
      isOnline: isOnline ?? this.isOnline,
      totalReviews: totalReviews ?? this.totalReviews,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
    );
  }

  factory ProviderDashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['rating_breakdown'] as Map<String, dynamic>?;
    final Map<int, double> breakdown = <int, double>{};
    if (rawBreakdown != null) {
      rawBreakdown.forEach((key, value) {
        final intKey = int.tryParse(key);
        if (intKey != null) {
          breakdown[intKey] = (value as num).toDouble();
        }
      });
    }

    return ProviderDashboardSummaryModel(
      providerName: json['provider_name'] as String? ?? 'Auto Care Hub',
      totalServices: json['total_services'] as int? ?? 0,
      activeServices: json['active_services'] as int? ?? 0,
      pendingApproval: json['pending_approval'] as int? ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 4.5,
      targetRating: (json['target_rating'] as num?)?.toDouble() ?? 4.8,
      monthlyReward: json['monthly_reward'] as int? ?? 2000,
      yearlyReward: json['yearly_reward'] as int? ?? 10000,
      isOnline: json['is_online'] as bool? ?? true,
      totalReviews: json['total_reviews'] as int? ?? 128,
      ratingBreakdown: breakdown.isNotEmpty
          ? breakdown
          : const <int, double>{
              5: 0.78,
              4: 0.14,
              3: 0.05,
              2: 0.02,
              1: 0.01,
            },
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'provider_name': providerName,
      'total_services': totalServices,
      'active_services': activeServices,
      'pending_approval': pendingApproval,
      'average_rating': averageRating,
      'target_rating': targetRating,
      'monthly_reward': monthlyReward,
      'yearly_reward': yearlyReward,
      'is_online': isOnline,
      'total_reviews': totalReviews,
      'rating_breakdown':
          ratingBreakdown.map((key, value) => MapEntry(key.toString(), value)),
    };
  }
}
