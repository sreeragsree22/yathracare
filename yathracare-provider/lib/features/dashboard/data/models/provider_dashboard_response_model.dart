import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

/// Root response model for GET /api/provider/dashboard
class ProviderDashboardResponse {
  final bool success;
  final String message;
  final ProviderDashboardData? data;

  const ProviderDashboardResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProviderDashboardResponse.fromJson(Map<String, dynamic> json) {
    return ProviderDashboardResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? ProviderDashboardData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
    };
  }
}

/// The `data` envelope inside GET /api/provider/dashboard
class ProviderDashboardData {
  final ProviderInfoModel? providerInfo;
  final DashboardGreetingModel? greeting;
  final String selectedServiceName;
  final DashboardMetricsModel? metrics;
  final ServiceRewardsModel? serviceRewards;
  final ApprovalAlertModel? approvalAlert;
  final ServicesSummaryModel? servicesSummary;
  final BranchesSummaryModel? branchesSummary;
  final NavigationMetaModel? navigationMeta;

  const ProviderDashboardData({
    this.providerInfo,
    this.greeting,
    this.selectedServiceName = '',
    this.metrics,
    this.serviceRewards,
    this.approvalAlert,
    this.servicesSummary,
    this.branchesSummary,
    this.navigationMeta,
  });

  factory ProviderDashboardData.fromJson(Map<String, dynamic> json) {
    return ProviderDashboardData(
      providerInfo: json['provider_info'] is Map<String, dynamic>
          ? ProviderInfoModel.fromJson(json['provider_info'] as Map<String, dynamic>)
          : null,
      greeting: json['greeting'] is Map<String, dynamic>
          ? DashboardGreetingModel.fromJson(json['greeting'] as Map<String, dynamic>)
          : null,
      selectedServiceName: json['selected_service_name'] as String? ?? '',
      metrics: json['metrics'] is Map<String, dynamic>
          ? DashboardMetricsModel.fromJson(json['metrics'] as Map<String, dynamic>)
          : null,
      serviceRewards: json['service_rewards'] is Map<String, dynamic>
          ? ServiceRewardsModel.fromJson(json['service_rewards'] as Map<String, dynamic>)
          : null,
      approvalAlert: json['approval_alert'] is Map<String, dynamic>
          ? ApprovalAlertModel.fromJson(json['approval_alert'] as Map<String, dynamic>)
          : null,
      servicesSummary: json['services_summary'] is Map<String, dynamic>
          ? ServicesSummaryModel.fromJson(json['services_summary'] as Map<String, dynamic>)
          : null,
      branchesSummary: json['branches_summary'] is Map<String, dynamic>
          ? BranchesSummaryModel.fromJson(json['branches_summary'] as Map<String, dynamic>)
          : null,
      navigationMeta: json['navigation_meta'] is Map<String, dynamic>
          ? NavigationMetaModel.fromJson(json['navigation_meta'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (providerInfo != null) 'provider_info': providerInfo!.toJson(),
      if (greeting != null) 'greeting': greeting!.toJson(),
      'selected_service_name': selectedServiceName,
      if (metrics != null) 'metrics': metrics!.toJson(),
      if (serviceRewards != null) 'service_rewards': serviceRewards!.toJson(),
      if (approvalAlert != null) 'approval_alert': approvalAlert!.toJson(),
      if (servicesSummary != null) 'services_summary': servicesSummary!.toJson(),
      if (branchesSummary != null) 'branches_summary': branchesSummary!.toJson(),
      if (navigationMeta != null) 'navigation_meta': navigationMeta!.toJson(),
    };
  }
}

/// Provider information in GET /api/provider/dashboard
class ProviderInfoModel {
  final int? id;
  final String businessName;
  final String ownerName;
  final String email;
  final String status;
  final bool isOnline;
  final int unreadNotificationsCount;

  const ProviderInfoModel({
    this.id,
    this.businessName = '',
    this.ownerName = '',
    this.email = '',
    this.status = '',
    this.isOnline = true,
    this.unreadNotificationsCount = 0,
  });

  factory ProviderInfoModel.fromJson(Map<String, dynamic> json) {
    return ProviderInfoModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? ''),
      businessName: json['business_name'] as String? ?? '',
      ownerName: json['owner_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      status: json['status'] as String? ?? '',
      isOnline: json['is_online'] as bool? ?? true,
      unreadNotificationsCount: (json['unread_notifications_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_name': businessName,
      'owner_name': ownerName,
      'email': email,
      'status': status,
      'is_online': isOnline,
      'unread_notifications_count': unreadNotificationsCount,
    };
  }
}

/// Greeting information
class DashboardGreetingModel {
  final String title;
  final String selectedServiceName;
  final String subtitle;

  const DashboardGreetingModel({
    this.title = '',
    this.selectedServiceName = '',
    this.subtitle = '',
  });

  factory DashboardGreetingModel.fromJson(Map<String, dynamic> json) {
    return DashboardGreetingModel(
      title: json['title'] as String? ?? '',
      selectedServiceName: json['selected_service_name'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'selected_service_name': selectedServiceName,
      'subtitle': subtitle,
    };
  }
}

/// Category-level metrics breakdown
class CategoryMetricsModel {
  final int totalCategories;
  final int activeCategories;
  final int pendingCategories;

  const CategoryMetricsModel({
    this.totalCategories = 0,
    this.activeCategories = 0,
    this.pendingCategories = 0,
  });

  factory CategoryMetricsModel.fromJson(Map<String, dynamic> json) {
    return CategoryMetricsModel(
      totalCategories: (json['total_categories'] as num?)?.toInt() ?? 0,
      activeCategories: (json['active_categories'] as num?)?.toInt() ?? 0,
      pendingCategories: (json['pending_categories'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'total_categories': totalCategories,
    'active_categories': activeCategories,
    'pending_categories': pendingCategories,
  };
}

/// Item-level metrics breakdown
class ItemMetricsModel {
  final int totalItems;
  final int activeItems;
  final int pendingItems;

  const ItemMetricsModel({
    this.totalItems = 0,
    this.activeItems = 0,
    this.pendingItems = 0,
  });

  factory ItemMetricsModel.fromJson(Map<String, dynamic> json) {
    return ItemMetricsModel(
      totalItems: (json['total_items'] as num?)?.toInt() ?? 0,
      activeItems: (json['active_items'] as num?)?.toInt() ?? 0,
      pendingItems: (json['pending_items'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'total_items': totalItems,
    'active_items': activeItems,
    'pending_items': pendingItems,
  };
}

/// Dashboard high-level statistics/metrics
class DashboardMetricsModel {
  final int totalServices;
  final int activeServices;
  final int pendingApproval;
  final double averageRating;
  final double targetRating;
  final int totalReviews;
  final CategoryMetricsModel? categoryMetrics;
  final ItemMetricsModel? itemMetrics;

  const DashboardMetricsModel({
    this.totalServices = 0,
    this.activeServices = 0,
    this.pendingApproval = 0,
    this.averageRating = 0.0,
    this.targetRating = 4.8,
    this.totalReviews = 0,
    this.categoryMetrics,
    this.itemMetrics,
  });

  factory DashboardMetricsModel.fromJson(Map<String, dynamic> json) {
    return DashboardMetricsModel(
      totalServices: (json['total_services'] as num?)?.toInt() ?? 0,
      activeServices: (json['active_services'] as num?)?.toInt() ?? 0,
      pendingApproval: (json['pending_approval'] as num?)?.toInt() ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      targetRating: (json['target_rating'] as num?)?.toDouble() ?? 4.8,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      categoryMetrics: json['category_metrics'] is Map<String, dynamic>
          ? CategoryMetricsModel.fromJson(json['category_metrics'] as Map<String, dynamic>)
          : null,
      itemMetrics: json['item_metrics'] is Map<String, dynamic>
          ? ItemMetricsModel.fromJson(json['item_metrics'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_services': totalServices,
      'active_services': activeServices,
      'pending_approval': pendingApproval,
      'average_rating': averageRating,
      'target_rating': targetRating,
      'total_reviews': totalReviews,
      if (categoryMetrics != null) 'category_metrics': categoryMetrics!.toJson(),
      if (itemMetrics != null) 'item_metrics': itemMetrics!.toJson(),
    };
  }
}

/// Service Rewards information
class ServiceRewardsModel {
  final double currentRating;
  final double targetRating;
  final String progressRatio;
  final double progressPercentage;
  final int monthlyReward;
  final int yearlyReward;
  final String currency;
  final String currencySymbol;
  final String formattedMonthlyReward;
  final String formattedYearlyReward;

  const ServiceRewardsModel({
    this.currentRating = 0.0,
    this.targetRating = 4.8,
    this.progressRatio = '',
    this.progressPercentage = 0.0,
    this.monthlyReward = 0,
    this.yearlyReward = 0,
    this.currency = 'INR',
    this.currencySymbol = '₹',
    this.formattedMonthlyReward = '',
    this.formattedYearlyReward = '',
  });

  factory ServiceRewardsModel.fromJson(Map<String, dynamic> json) {
    return ServiceRewardsModel(
      currentRating: (json['current_rating'] as num?)?.toDouble() ?? 0.0,
      targetRating: (json['target_rating'] as num?)?.toDouble() ?? 4.8,
      progressRatio: json['progress_ratio'] as String? ?? '',
      progressPercentage: (json['progress_percentage'] as num?)?.toDouble() ?? 0.0,
      monthlyReward: (json['monthly_reward'] as num?)?.toInt() ?? 0,
      yearlyReward: (json['yearly_reward'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      currencySymbol: json['currency_symbol'] as String? ?? '₹',
      formattedMonthlyReward: json['formatted_monthly_reward'] as String? ?? '',
      formattedYearlyReward: json['formatted_yearly_reward'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_rating': currentRating,
      'target_rating': targetRating,
      'progress_ratio': progressRatio,
      'progress_percentage': progressPercentage,
      'monthly_reward': monthlyReward,
      'yearly_reward': yearlyReward,
      'currency': currency,
      'currency_symbol': currencySymbol,
      'formatted_monthly_reward': formattedMonthlyReward,
      'formatted_yearly_reward': formattedYearlyReward,
    };
  }
}

/// Approval pending alert banner model
class ApprovalAlertModel {
  final bool show;
  final int pendingCount;
  final String title;
  final String message;

  const ApprovalAlertModel({
    this.show = false,
    this.pendingCount = 0,
    this.title = '',
    this.message = '',
  });

  factory ApprovalAlertModel.fromJson(Map<String, dynamic> json) {
    return ApprovalAlertModel(
      show: json['show'] as bool? ?? false,
      pendingCount: (json['pending_count'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'show': show,
      'pending_count': pendingCount,
      'title': title,
      'message': message,
    };
  }
}

/// Services summary with category counts and list of service items
class ServicesSummaryModel {
  final ServicesCountsModel counts;
  final String activeFilter;
  final List<ServiceItemModel> items;
  final List<ServiceItemModel> categories;
  final List<ServiceItemModel> rawItems;

  const ServicesSummaryModel({
    this.counts = const ServicesCountsModel(),
    this.activeFilter = 'all',
    this.items = const [],
    this.categories = const [],
    this.rawItems = const [],
  });

  factory ServicesSummaryModel.fromJson(Map<String, dynamic> json) {
    final countsModel = json['counts'] is Map<String, dynamic>
        ? ServicesCountsModel.fromJson(json['counts'] as Map<String, dynamic>)
        : const ServicesCountsModel();

    final List<ServiceItemModel> serviceItems = [];
    final rawItemsList = json['items'] ?? json['services'] ?? json['data'];
    final seenIds = <String>{};
    if (rawItemsList is List) {
      for (final item in rawItemsList) {
        if (item is Map<String, dynamic>) {
          final s = ServiceItemModel.fromJson(item);
          // Prevent duplicate service cards
          if (s.id.isNotEmpty && !seenIds.add(s.id)) continue;
          serviceItems.add(s);
        }
      }
    }

    final List<ServiceItemModel> categoriesList = [];
    if (json['categories'] is List) {
      for (final item in json['categories'] as List) {
        if (item is Map<String, dynamic>) {
          categoriesList.add(ServiceItemModel.fromJson(item));
        }
      }
    }

    final List<ServiceItemModel> rawItemsListParsed = [];
    if (json['raw_items'] is List) {
      for (final item in json['raw_items'] as List) {
        if (item is Map<String, dynamic>) {
          rawItemsListParsed.add(ServiceItemModel.fromJson(item));
        }
      }
    }

    return ServicesSummaryModel(
      counts: countsModel,
      activeFilter: json['active_filter'] as String? ?? 'all',
      items: serviceItems,
      categories: categoriesList,
      rawItems: rawItemsListParsed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'counts': counts.toJson(),
      'active_filter': activeFilter,
      'items': items.map((e) => e.toJson()).toList(),
      if (categories.isNotEmpty)
        'categories': categories.map((e) => e.toJson()).toList(),
      if (rawItems.isNotEmpty)
        'raw_items': rawItems.map((e) => e.toJson()).toList(),
    };
  }
}

/// Filter count breakdown for 'all', 'active', 'pending'
class ServicesCountsModel {
  final int all;
  final int active;
  final int pending;
  final int totalCategories;
  final int totalItems;

  const ServicesCountsModel({
    this.all = 0,
    this.active = 0,
    this.pending = 0,
    this.totalCategories = 0,
    this.totalItems = 0,
  });

  factory ServicesCountsModel.fromJson(Map<String, dynamic> json) {
    final allCount = (json['all'] as num?)?.toInt() ?? 0;
    return ServicesCountsModel(
      all: allCount,
      active: (json['active'] as num?)?.toInt() ?? 0,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      totalCategories:
          (json['total_categories'] as num?)?.toInt() ?? allCount,
      totalItems: (json['total_items'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'all': all,
      'active': active,
      'pending': pending,
      'total_categories': totalCategories,
      'total_items': totalItems,
    };
  }
}

/// Branches summary representation in GET /api/provider/dashboard
class BranchesSummaryModel {
  final int totalBranches;
  final List<BranchModel> items;

  const BranchesSummaryModel({
    this.totalBranches = 0,
    this.items = const [],
  });

  factory BranchesSummaryModel.fromJson(Map<String, dynamic> json) {
    final List<BranchModel> branchItems = [];
    final rawItems = json['items'];
    final seenIds = <String>{};
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) {
          final b = BranchModel.fromJson(item);
          if (b.id.isNotEmpty && !seenIds.add(b.id)) continue;
          branchItems.add(b);
        }
      }
    }

    return BranchesSummaryModel(
      totalBranches: (json['total_branches'] as num?)?.toInt() ?? branchItems.length,
      items: branchItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_branches': totalBranches,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}

/// Navigation meta metadata
class NavigationMetaModel {
  final String activeTab;
  final bool hasApprovedServices;
  final String sosContactNumber;
  final String sosTitle;
  final double averageRating;
  final int totalReviews;

  const NavigationMetaModel({
    this.activeTab = 'dashboard',
    this.hasApprovedServices = true,
    this.sosContactNumber = '',
    this.sosTitle = '',
    this.averageRating = 0.0,
    this.totalReviews = 0,
  });

  factory NavigationMetaModel.fromJson(Map<String, dynamic> json) {
    String sosContact = '';
    String sosTitleStr = '';
    if (json['sos'] is Map<String, dynamic>) {
      final sos = json['sos'] as Map<String, dynamic>;
      sosContact = sos['contact_number'] as String? ?? '';
      sosTitleStr = sos['title'] as String? ?? '';
    }

    double avgRating = 0.0;
    int reviewsTotal = 0;
    if (json['reviews'] is Map<String, dynamic>) {
      final rev = json['reviews'] as Map<String, dynamic>;
      avgRating = (rev['average_rating'] as num?)?.toDouble() ?? 0.0;
      reviewsTotal = (rev['total_reviews'] as num?)?.toInt() ?? 0;
    }

    return NavigationMetaModel(
      activeTab: json['active_tab'] as String? ?? 'dashboard',
      hasApprovedServices: json['has_approved_services'] as bool? ?? true,
      sosContactNumber: sosContact,
      sosTitle: sosTitleStr,
      averageRating: avgRating,
      totalReviews: reviewsTotal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'active_tab': activeTab,
      'has_approved_services': hasApprovedServices,
      'sos': {
        'contact_number': sosContactNumber,
        'title': sosTitle,
      },
      'reviews': {
        'average_rating': averageRating,
        'total_reviews': totalReviews,
      },
    };
  }
}

