import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';

/// Available approval states for development and testing preview.
///
/// - [production]: Standard production behavior; respects backend verification status.
/// - [underReview]: Simulates provider in UNDER_REVIEW status (shows Verification Pending overlay).
/// - [approved]: Simulates provider in APPROVED status (shows full Provider Dashboard).
enum DevApprovalState {
  production,
  underReview,
  approved,
}

/// Available data scenarios for previewing the dashboard with mock data.
enum DevDashboardDataScenario {
  liveApi,
  mockFull,
  mockEmpty,
}

/// Manages development-only approval state override.
/// Strictly disabled and no-op in release builds (`kReleaseMode`).
class DevApprovalStateNotifier extends StateNotifier<DevApprovalState> {
  DevApprovalStateNotifier() : super(DevApprovalState.production);

  void setApprovalState(DevApprovalState newState) {
    if (kReleaseMode) return;
    state = newState;
  }

  void reset() {
    state = DevApprovalState.production;
  }
}

/// Riverpod provider for the development approval state override.
final devApprovalStateProvider =
    StateNotifierProvider<DevApprovalStateNotifier, DevApprovalState>((ref) {
  return DevApprovalStateNotifier();
});

/// Manages development-only dashboard data scenario override.
/// Strictly disabled and no-op in release builds (`kReleaseMode`).
class DevDashboardScenarioNotifier
    extends StateNotifier<DevDashboardDataScenario> {
  DevDashboardScenarioNotifier() : super(DevDashboardDataScenario.liveApi);

  void setScenario(DevDashboardDataScenario newScenario) {
    if (kReleaseMode) return;
    state = newScenario;
  }

  void reset() {
    state = DevDashboardDataScenario.liveApi;
  }
}

/// Riverpod provider for the development data scenario override.
final devDashboardScenarioProvider = StateNotifierProvider<
    DevDashboardScenarioNotifier, DevDashboardDataScenario>((ref) {
  return DevDashboardScenarioNotifier();
});

/// Comprehensive mock datasets for testing dashboard rendering states.
class DevDashboardMocks {
  DevDashboardMocks._();

  static const List<ServiceItemModel> mockFullServices = [
    ServiceItemModel(
      id: 'mock_srv_1',
      name: 'Speedy Auto Workshop',
      category: 'Workshop',
      categorySlug: 'workshop',
      location: '123, MG Road, Kochi',
      isApproved: true,
      isAvailable: true,
      statusBadge: 'Approved',
      branchId: 'branch_hq_1',
    ),
    ServiceItemModel(
      id: 'mock_srv_2',
      name: '24x7 Express Towing',
      category: 'Towing',
      categorySlug: 'towing',
      location: 'Palarivattom Bypass, Kochi',
      isApproved: true,
      isAvailable: true,
      statusBadge: 'Approved',
      branchId: 'branch_hq_1',
    ),
    ServiceItemModel(
      id: 'mock_srv_3',
      name: 'Sparkle Car Spa & Detailing',
      category: 'Vehicle Care',
      categorySlug: 'vehicle_care',
      location: 'Edappally Toll, Kochi',
      isApproved: true,
      isAvailable: false,
      statusBadge: 'Approved',
      branchId: 'branch_2',
    ),
    ServiceItemModel(
      id: 'mock_srv_4',
      name: 'Doorstep Emergency Mechanic',
      category: 'Doorstep Service',
      categorySlug: 'doorstep_service',
      location: '123, MG Road, Kochi',
      isApproved: false,
      isAvailable: true,
      statusBadge: 'Pending',
      branchId: 'branch_hq_1',
    ),
  ];

  static const ProviderDashboardResponse mockFullDashboardResponse =
      ProviderDashboardResponse(
    success: true,
    message: 'Dashboard fetched successfully (Mock Full)',
    data: ProviderDashboardData(
      providerInfo: ProviderInfoModel(
        businessName: 'Kochi Auto Care Hub',
        ownerName: 'John Davis',
        status: 'APPROVED',
        isOnline: true,
      ),
      metrics: DashboardMetricsModel(
        totalServices: 4,
        activeServices: 3,
        pendingApproval: 1,
        averageRating: 4.8,
        totalReviews: 142,
      ),
      serviceRewards: ServiceRewardsModel(
        currentRating: 4.8,
        targetRating: 4.9,
        monthlyReward: 2500,
        yearlyReward: 15000,
      ),
      servicesSummary: ServicesSummaryModel(
        counts: ServicesCountsModel(all: 4, active: 3, pending: 1),
        items: mockFullServices,
      ),
      approvalAlert: ApprovalAlertModel(
        show: true,
        pendingCount: 1,
        message: '1 service awaiting admin approval.',
      ),
      navigationMeta: NavigationMetaModel(hasApprovedServices: true),
      greeting: DashboardGreetingModel(
        title: 'Good morning',
        selectedServiceName: 'Kochi Auto Care Hub',
      ),
      selectedServiceName: 'Kochi Auto Care Hub',
    ),
  );

  static const ProviderDashboardResponse mockEmptyDashboardResponse =
      ProviderDashboardResponse(
    success: true,
    message: 'Dashboard fetched successfully (Mock Empty)',
    data: ProviderDashboardData(
      providerInfo: ProviderInfoModel(
        businessName: 'New Auto Care Hub',
        ownerName: 'John Davis',
        status: 'UNDER_REVIEW',
        isOnline: false,
      ),
      metrics: DashboardMetricsModel(
        totalServices: 0,
        activeServices: 0,
        pendingApproval: 0,
        averageRating: 0.0,
        totalReviews: 0,
      ),
      serviceRewards: ServiceRewardsModel(
        currentRating: 0.0,
        targetRating: 4.8,
        monthlyReward: 0,
        yearlyReward: 0,
      ),
      servicesSummary: ServicesSummaryModel(
        counts: ServicesCountsModel(all: 0, active: 0, pending: 0),
        items: <ServiceItemModel>[],
      ),
      approvalAlert: ApprovalAlertModel(
        show: false,
        pendingCount: 0,
        message: '',
      ),
      navigationMeta: NavigationMetaModel(hasApprovedServices: false),
      greeting: DashboardGreetingModel(
        title: 'Welcome',
        selectedServiceName: 'New Auto Care Hub',
      ),
      selectedServiceName: 'New Auto Care Hub',
    ),
  );
}
