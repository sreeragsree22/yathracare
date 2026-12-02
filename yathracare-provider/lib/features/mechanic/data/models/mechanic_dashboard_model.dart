class ServiceRequestModel {
  const ServiceRequestModel({
    required this.id,
    required this.customerName,
    required this.distance,
    required this.carModel,
    required this.serviceType,
    required this.estimatedTime,
  });

  final String id;
  final String customerName;
  final String distance;
  final String carModel;
  final String serviceType;
  final String estimatedTime;

  ServiceRequestModel copyWith({
    String? id,
    String? customerName,
    String? distance,
    String? carModel,
    String? serviceType,
    String? estimatedTime,
  }) {
    return ServiceRequestModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      distance: distance ?? this.distance,
      carModel: carModel ?? this.carModel,
      serviceType: serviceType ?? this.serviceType,
      estimatedTime: estimatedTime ?? this.estimatedTime,
    );
  }

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      distance: json['distance'] as String? ?? '',
      carModel: json['car_model'] as String? ?? '',
      serviceType: json['service_type'] as String? ?? '',
      estimatedTime: json['estimated_time'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'distance': distance,
      'car_model': carModel,
      'service_type': serviceType,
      'estimated_time': estimatedTime,
    };
  }
}

class CurrentJobModel {
  const CurrentJobModel({
    required this.id,
    required this.customerName,
    required this.carModel,
    required this.serviceType,
    this.phoneNumber = '1234',
    this.address = 'MG Road, Kochi',
  });

  final String id;
  final String customerName;
  final String carModel;
  final String serviceType;
  final String phoneNumber;
  final String address;

  CurrentJobModel copyWith({
    String? id,
    String? customerName,
    String? carModel,
    String? serviceType,
    String? phoneNumber,
    String? address,
  }) {
    return CurrentJobModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      carModel: carModel ?? this.carModel,
      serviceType: serviceType ?? this.serviceType,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
    );
  }

  factory CurrentJobModel.fromJson(Map<String, dynamic> json) {
    return CurrentJobModel(
      id: json['id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      carModel: json['car_model'] as String? ?? '',
      serviceType: json['service_type'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '1234',
      address: json['address'] as String? ?? 'MG Road, Kochi',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'car_model': carModel,
      'service_type': serviceType,
      'phone_number': phoneNumber,
      'address': address,
    };
  }
}

class RewardsSummaryModel {
  const RewardsSummaryModel({
    this.currentRating = 4.6,
    this.targetRating = 4.8,
    this.neededReviews = 6,
    this.walletBalance = 750,
    this.monthlyCompleted = 19,
    this.monthlyTarget = 25,
  });

  final double currentRating;
  final double targetRating;
  final int neededReviews;
  final int walletBalance;
  final int monthlyCompleted;
  final int monthlyTarget;

  RewardsSummaryModel copyWith({
    double? currentRating,
    double? targetRating,
    int? neededReviews,
    int? walletBalance,
    int? monthlyCompleted,
    int? monthlyTarget,
  }) {
    return RewardsSummaryModel(
      currentRating: currentRating ?? this.currentRating,
      targetRating: targetRating ?? this.targetRating,
      neededReviews: neededReviews ?? this.neededReviews,
      walletBalance: walletBalance ?? this.walletBalance,
      monthlyCompleted: monthlyCompleted ?? this.monthlyCompleted,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
    );
  }

  factory RewardsSummaryModel.fromJson(Map<String, dynamic> json) {
    return RewardsSummaryModel(
      currentRating: (json['current_rating'] as num?)?.toDouble() ?? 4.6,
      targetRating: (json['target_rating'] as num?)?.toDouble() ?? 4.8,
      neededReviews: json['needed_reviews'] as int? ?? 6,
      walletBalance: json['wallet_balance'] as int? ?? 750,
      monthlyCompleted: json['monthly_completed'] as int? ?? 19,
      monthlyTarget: json['monthly_target'] as int? ?? 25,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_rating': currentRating,
      'target_rating': targetRating,
      'needed_reviews': neededReviews,
      'wallet_balance': walletBalance,
      'monthly_completed': monthlyCompleted,
      'monthly_target': monthlyTarget,
    };
  }
}

class MechanicDashboardModel {
  const MechanicDashboardModel({
    this.mechanicName = 'Arun',
    this.isOnline = true,
    this.newJobsCount = 4,
    this.acceptedJobsCount = 1,
    this.completedRequestsCount = 6,
    this.newServiceRequests = const [
      ServiceRequestModel(
        id: 'req_1',
        customerName: 'Ravi Kumar',
        distance: '1.2 km',
        carModel: 'Honda City',
        serviceType: 'Tyre',
        estimatedTime: '10-15 mins',
      ),
    ],
    this.currentJob = const CurrentJobModel(
      id: 'job_1',
      customerName: 'Priya Nair',
      carModel: 'Maruti Swift',
      serviceType: 'Battery',
      phoneNumber: '1234',
      address: 'MG Road, Kochi',
    ),
    this.rewardsSummary = const RewardsSummaryModel(),
  });

  final String mechanicName;
  final bool isOnline;
  final int newJobsCount;
  final int acceptedJobsCount;
  final int completedRequestsCount;
  final List<ServiceRequestModel> newServiceRequests;
  final CurrentJobModel? currentJob;
  final RewardsSummaryModel rewardsSummary;

  MechanicDashboardModel copyWith({
    String? mechanicName,
    bool? isOnline,
    int? newJobsCount,
    int? acceptedJobsCount,
    int? completedRequestsCount,
    List<ServiceRequestModel>? newServiceRequests,
    CurrentJobModel? currentJob,
    RewardsSummaryModel? rewardsSummary,
  }) {
    return MechanicDashboardModel(
      mechanicName: mechanicName ?? this.mechanicName,
      isOnline: isOnline ?? this.isOnline,
      newJobsCount: newJobsCount ?? this.newJobsCount,
      acceptedJobsCount: acceptedJobsCount ?? this.acceptedJobsCount,
      completedRequestsCount:
          completedRequestsCount ?? this.completedRequestsCount,
      newServiceRequests: newServiceRequests ?? this.newServiceRequests,
      currentJob: currentJob ?? this.currentJob,
      rewardsSummary: rewardsSummary ?? this.rewardsSummary,
    );
  }

  factory MechanicDashboardModel.fromJson(Map<String, dynamic> json) {
    return MechanicDashboardModel(
      mechanicName: json['mechanic_name'] as String? ?? 'Asif',
      isOnline: json['is_online'] as bool? ?? true,
      newJobsCount: json['new_jobs_count'] as int? ?? 4,
      acceptedJobsCount: json['accepted_jobs_count'] as int? ?? 1,
      completedRequestsCount: json['completed_requests_count'] as int? ?? 6,
      newServiceRequests: (json['new_service_requests'] as List<dynamic>?)
              ?.map((e) =>
                  ServiceRequestModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      currentJob: json['current_job'] != null
          ? CurrentJobModel.fromJson(
              json['current_job'] as Map<String, dynamic>)
          : null,
      rewardsSummary: json['rewards_summary'] != null
          ? RewardsSummaryModel.fromJson(
              json['rewards_summary'] as Map<String, dynamic>)
          : const RewardsSummaryModel(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mechanic_name': mechanicName,
      'is_online': isOnline,
      'new_jobs_count': newJobsCount,
      'accepted_jobs_count': acceptedJobsCount,
      'completed_requests_count': completedRequestsCount,
      'new_service_requests':
          newServiceRequests.map((e) => e.toJson()).toList(),
      'current_job': currentJob?.toJson(),
      'rewards_summary': rewardsSummary.toJson(),
    };
  }
}
