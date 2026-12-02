import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/delete_service_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_summary_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_review_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

class CustomDashboardRepository implements DashboardRepository {
  CustomDashboardRepository(this._response);
  final ProviderDashboardResponse _response;

  @override
  Future<ProviderDashboardResponse> getDashboard({
    String? serviceId,
    String? serviceName,
    String? category,
    String? branchId,
    String? filter,
    bool forceRefresh = false,
  }) async =>
      _response;

  @override
  Future<List<ServiceItemModel>> getServices() async =>
      _response.data?.servicesSummary?.items ?? const <ServiceItemModel>[];

  @override
  Future<ServiceItemModel> addService(ServiceItemModel service) async => service;

  @override
  Future<ServiceItemModel> updateService(ServiceItemModel service) async =>
      service;

  @override
  Future<DeleteServiceResponse> deleteService(String serviceId,
      {String? categorySlug, String? branchId}) async =>
      const DeleteServiceResponse(success: true, message: 'Deleted');

  @override
  Future<ProviderReviewsResponse> getReviews({
    String? branchId,
    int page = 1,
    int perPage = 15,
  }) async =>
      const ProviderReviewsResponse(success: true, reviews: []);

  @override
  Future<ProviderDashboardSummaryModel> getDashboardSummary() async =>
      const ProviderDashboardSummaryModel(providerName: 'Auto Care Hub');

  @override
  void clearCache() {}
}

void main() {
  group('Dashboard Grouping, Category Headings & Presentation Tests', () {
    test('1. Sub-services group into correct category headings and omit business name headings', () {
      final rawServices = [
        // Workshop sub-services
        const ServiceItemModel(
          id: 'srv_44',
          serviceId: 23,
          name: 'AC Repair',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),
        const ServiceItemModel(
          id: 'srv_45',
          serviceId: 24,
          name: 'Engine Repair',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),
        // Workshop business detail record (service_id == null)
        const ServiceItemModel(
          id: 'srv_13',
          name: 'ABC Motors',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),

        // Tyre Repair sub-services
        const ServiceItemModel(
          id: 'srv_51',
          serviceId: 29,
          name: 'On-site Tyre Repair',
          category: 'Tyre Repair',
          categorySlug: 'tyre_repair',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),
        const ServiceItemModel(
          id: 'srv_52',
          serviceId: 30,
          name: 'Nitrogen Air',
          category: 'Tyre Repair',
          categorySlug: 'tyre_repair',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),
        // Tyre Repair business record
        const ServiceItemModel(
          id: 'srv_45_biz',
          name: 'ABC Motors tty',
          category: 'Tyre repair',
          categorySlug: 'tyre_repair',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),

        // Ambulance sub-services
        const ServiceItemModel(
          id: 'srv_43',
          serviceId: 22,
          name: 'Emergency Ambulance',
          category: 'Ambulance',
          categorySlug: 'ambulance',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),

        // Accessories sub-services
        const ServiceItemModel(
          id: 'srv_70',
          serviceId: 38,
          name: 'tty',
          category: 'Accessories',
          categorySlug: 'accessories',
          location: '123, MG Road, Kochi',
          branchId: 'branch_1',
          isApproved: false,
        ),
      ];

      final grouped = groupRawServicesToCategories(
        rawServices: rawServices,
        targetBranchId: 'branch_1',
      );

      // Exactly 4 category cards: Workshop, Tyre Repair, Ambulance, Accessories
      expect(grouped.length, 4);

      // Find Workshop
      final workshop = grouped.firstWhere((s) => s.categorySlug == 'workshop');
      expect(workshop.name, 'Workshop');
      expect(workshop.servicesOffered, containsAll(['AC Repair', 'Engine Repair']));
      expect(workshop.servicesOffered.contains('ABC Motors'), isFalse);

      // Find Tyre Repair
      final tyre = grouped.firstWhere((s) => s.categorySlug == 'tyre_repair');
      expect(tyre.name, 'Tyre Repair');
      expect(tyre.servicesOffered, containsAll(['On-site Tyre Repair', 'Nitrogen Air']));
      expect(tyre.servicesOffered.contains('ABC Motors tty'), isFalse);

      // Find Ambulance
      final ambulance = grouped.firstWhere((s) => s.categorySlug == 'ambulance');
      expect(ambulance.name, 'Ambulance');
      expect(ambulance.servicesOffered, contains('Emergency Ambulance'));

      // Find Accessories
      final accessories = grouped.firstWhere((s) => s.categorySlug == 'accessories');
      expect(accessories.name, 'Accessories');
      expect(accessories.servicesOffered, contains('tty'));

      // Verify no business name like "ABC Motors" is used as a card heading
      for (final card in grouped) {
        expect(card.name.contains('ABC Motors'), isFalse);
      }
    });

    test('2. Same category across different branches merges to single category card on dashboard but remains branch-scoped when targetBranchId is specified', () {
      final rawServices = [
        const ServiceItemModel(
          id: 'b1_w',
          serviceId: 1,
          name: 'AC Repair',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: 'Main Branch Location',
          branchId: 'branch_1',
          isApproved: true,
        ),
        const ServiceItemModel(
          id: 'b2_w',
          serviceId: 2,
          name: 'Engine Repair',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: 'Branch 2 Location',
          branchId: 'branch_2',
          isApproved: false,
        ),
      ];

      // On global dashboard (targetBranchId == null), unified into 1 card representing the Workshop category
      final groupedAll = groupRawServicesToCategories(rawServices: rawServices);
      expect(groupedAll.length, 1);
      expect(groupedAll.first.categorySlug, 'workshop');
      expect(groupedAll.first.servicesOffered, containsAll(['AC Repair', 'Engine Repair']));

      // When scoped to a branch (targetBranchId != null), scoped strictly to that branch
      final b1Grouped = groupRawServicesToCategories(rawServices: rawServices, targetBranchId: 'branch_1');
      expect(b1Grouped.length, 1);
      expect(b1Grouped.first.branchId, 'branch_1');
      expect(b1Grouped.first.isApproved, isTrue);

      final b2Grouped = groupRawServicesToCategories(rawServices: rawServices, targetBranchId: 'branch_2');
      expect(b2Grouped.length, 1);
      expect(b2Grouped.first.branchId, 'branch_2');
      expect(b2Grouped.first.isApproved, isFalse);
    });

    test('3. Greeting displays primary business name and ignores individual sub-service names', () {
      const response = ProviderDashboardResponse(
        success: true,
        message: 'Success',
        data: ProviderDashboardData(
          providerInfo: ProviderInfoModel(
            id: 30,
            businessName: 'Antigravity Express Workshop - Aluva',
            ownerName: 'Rajesh Kumar',
          ),
          greeting: DashboardGreetingModel(
            title: 'Hello, Collection',
            selectedServiceName: 'Collection',
          ),
          selectedServiceName: 'Collection',
          servicesSummary: ServicesSummaryModel(
            items: [
              ServiceItemModel(
                id: 's1',
                serviceId: 5,
                name: 'Collection',
                category: 'Vehicle Scrap',
                categorySlug: 'vehicle_scrap',
                location: '123 Road',
                branchId: 'b1',
                isApproved: false,
              ),
            ],
          ),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          dashboardResponseProvider.overrideWithValue(response),
        ],
      );
      addTearDown(container.dispose);

      final summary = container.read(dashboardSummaryProvider);
      // Must display primary business name, NOT "Collection"
      expect(summary.providerName, 'Antigravity Express Workshop - Aluva');
      expect(summary.providerName.contains('Collection'), isFalse);
    });

    test('4. Greeting falls back to primary branch name if provider_info business_name is Pending', () {
      const response = ProviderDashboardResponse(
        success: true,
        message: 'Success',
        data: ProviderDashboardData(
          providerInfo: ProviderInfoModel(
            id: 32,
            businessName: 'Pending',
            ownerName: 'Pending',
          ),
          branchesSummary: BranchesSummaryModel(
            items: [
              BranchModel(
                id: 'b1',
                name: 'ABC Motors tty',
                address: '123 MG Road',
                isPrimary: true,
              ),
            ],
          ),
          greeting: DashboardGreetingModel(
            title: 'Hello, Tyre Replacement',
            selectedServiceName: 'Tyre Replacement',
          ),
          selectedServiceName: 'Tyre Replacement',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          dashboardResponseProvider.overrideWithValue(response),
        ],
      );
      addTearDown(container.dispose);

      final summary = container.read(dashboardSummaryProvider);
      // Must fall back to primary branch name
      expect(summary.providerName, 'ABC Motors tty');
      expect(summary.providerName.contains('Tyre Replacement'), isFalse);
    });

    testWidgets('5. Dashboard UI displays correct category headings, sub-services subtitle, and accurate counts', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const response = ProviderDashboardResponse(
        success: true,
        message: 'Success',
        data: ProviderDashboardData(
          providerInfo: ProviderInfoModel(
            id: 30,
            businessName: 'Antigravity Express Workshop - Aluva',
          ),
          servicesSummary: ServicesSummaryModel(
            items: [
              ServiceItemModel(
                id: 's1',
                serviceId: 23,
                name: 'AC Repair',
                category: 'Workshop',
                categorySlug: 'workshop',
                location: '123, MG Road, Kochi',
                branchId: 'b1',
                isApproved: true,
                isAvailable: true,
              ),
              ServiceItemModel(
                id: 's2',
                serviceId: 24,
                name: 'Engine Repair',
                category: 'Workshop',
                categorySlug: 'workshop',
                location: '123, MG Road, Kochi',
                branchId: 'b1',
                isApproved: true,
                isAvailable: true,
              ),
              ServiceItemModel(
                id: 's3',
                serviceId: 29,
                name: 'On-site Tyre Repair',
                category: 'Tyre Repair',
                categorySlug: 'tyre_repair',
                location: '123, MG Road, Kochi',
                branchId: 'b1',
                isApproved: false,
                isAvailable: false,
                statusBadge: 'Pending',
              ),
            ],
          ),
          branchesSummary: BranchesSummaryModel(
            totalBranches: 1,
            items: [
              BranchModel(
                id: 'b1',
                name: 'Main Branch',
                address: '123, MG Road, Kochi',
                isPrimary: true,
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider
                .overrideWithValue(CustomDashboardRepository(response)),
            dashboardResponseProvider.overrideWithValue(response),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Heading greetings check
      expect(find.textContaining('Hello, Antigravity Express Workshop - Aluva'), findsOneWidget);

      // Counts: 2 categories total (Workshop [approved], Tyre Repair [pending])
      expect(find.text('Your Services (2)'), findsOneWidget);
      expect(find.text('All(2)'), findsOneWidget);
      expect(find.text('Active(1)'), findsOneWidget);
      expect(find.text('Pending(1)'), findsOneWidget);

      // Card headings check: Category names are shown, NOT sub-services
      expect(find.text('Workshop'), findsWidgets);
      expect(find.text('Tyre Repair'), findsWidgets);

      // Subtitles check: Sub-services listed under category
      expect(find.text('AC Repair, Engine Repair'), findsOneWidget);
      expect(find.text('On-site Tyre Repair'), findsOneWidget);

      // Status badges
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    test('7. Updated backend response parses category_metrics, item_metrics, and prefilled subtitles for 10 category cards', () {
      final backendJson = <String, dynamic>{
        "success": true,
        "message": "Provider dashboard retrieved successfully",
        "data": {
          "provider_info": {
            "id": 32,
            "business_name": "ABC Motors",
            "owner_name": "John Davis",
            "email": "example123@gmail.com",
            "status": "UNDER_REVIEW",
            "is_online": false,
            "unread_notifications_count": 0
          },
          "greeting": {
            "title": "Hello, ABC Motors",
            "selected_service_name": "Tyre Replacement",
            "subtitle": "Manage your services , track requests and grow with Yatra Care"
          },
          "selected_service_name": "Tyre Replacement",
          "metrics": {
            "total_services": 10,
            "active_services": 0,
            "pending_approval": 10,
            "average_rating": 0,
            "target_rating": 4.8,
            "total_reviews": 0,
            "category_metrics": {
              "total_categories": 10,
              "active_categories": 0,
              "pending_categories": 10
            },
            "item_metrics": {
              "total_items": 26,
              "active_items": 0,
              "pending_items": 26
            }
          },
          "services_summary": {
            "counts": {
              "all": 10,
              "active": 0,
              "pending": 10,
              "total_categories": 10,
              "total_items": 26
            },
            "active_filter": "all",
            "items": [
              {
                "id": "cat_1",
                "category_slug": "tyre_repair",
                "category_name": "Tyre Repair",
                "name": "Tyre Repair",
                "category": "Tyre Replacement, Puncture repair, On-site Tyre Repair, Nitrogen Air",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_58", "name": "Tyre Replacement"},
                  {"id": "srv_59", "name": "Puncture repair"},
                  {"id": "srv_60", "name": "On-site Tyre Repair"},
                  {"id": "srv_61", "name": "Nitrogen Air"}
                ]
              },
              {
                "id": "cat_2",
                "category_slug": "accessories",
                "category_name": "Accessories",
                "name": "Accessories",
                "category": "dffd",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_69", "name": "dffd"}
                ]
              },
              {
                "id": "cat_3",
                "category_slug": "ambulance",
                "category_name": "Ambulance",
                "name": "Ambulance",
                "category": "Emergency Ambulance, ICU Ambulance",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_71", "name": "Emergency Ambulance"},
                  {"id": "srv_72", "name": "ICU Ambulance"}
                ]
              },
              {
                "id": "cat_4",
                "category_slug": "parking",
                "category_name": "Parking",
                "name": "Parking",
                "category": "Covered Parking, CCTV Security, EV Charging",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_79", "name": "Covered Parking"},
                  {"id": "srv_80", "name": "CCTV Security"},
                  {"id": "srv_81", "name": "EV Charging"}
                ]
              },
              {
                "id": "cat_5",
                "category_slug": "workshop",
                "category_name": "Workshop",
                "name": "Workshop",
                "category": "AC Repair, Engine Repair, Tyre Service, Battery Service, Electrical",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_82", "name": "AC Repair"},
                  {"id": "srv_83", "name": "Engine Repair"},
                  {"id": "srv_84", "name": "Tyre Service"},
                  {"id": "srv_85", "name": "Battery Service"},
                  {"id": "srv_86", "name": "Electrical"}
                ]
              },
              {
                "id": "cat_6",
                "category_slug": "vehicle_care",
                "category_name": "Vehicle Care",
                "name": "Vehicle Care",
                "category": "Full Body Wash, Oil Change, Ceramic Coating, Paint Protection, Branch 2 - Vehicle Detailing",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_105", "name": "Full Body Wash"},
                  {"id": "srv_106", "name": "Oil Change"},
                  {"id": "srv_107", "name": "Ceramic Coating"},
                  {"id": "srv_108", "name": "Paint Protection"},
                  {"id": "srv_26", "name": "Branch 2 - Vehicle Detailing"}
                ]
              },
              {
                "id": "cat_7",
                "category_slug": "service_station",
                "category_name": "Service Station",
                "name": "Service Station",
                "category": "xffxxf",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_110", "name": "xffxxf"}
                ]
              },
              {
                "id": "cat_8",
                "category_slug": "towing",
                "category_name": "Towing",
                "name": "Towing",
                "category": "ABC Motors tty - Towing",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_21", "name": "ABC Motors tty - Towing"}
                ]
              },
              {
                "id": "cat_9",
                "category_slug": "pollution_check",
                "category_name": "Pollution check",
                "name": "Pollution check",
                "category": "ABC Motorseed, Branch 2 - Pollution Checkccv",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_22", "name": "ABC Motorseed"},
                  {"id": "srv_23", "name": "Branch 2 - Pollution Checkccv"}
                ]
              },
              {
                "id": "cat_10",
                "category_slug": "vehicle_scrap",
                "category_name": "Vehicle scrap",
                "name": "Vehicle scrap",
                "category": "ABC Motors tty - Vehicle Scrap",
                "location": "123, MG Road, Kochi, Kerala- 682016tttrry2hh",
                "is_approved": false,
                "is_available": true,
                "status_badge": "Pending",
                "status_color": "#F59E0B",
                "branch_id": "branch_1793776544_352",
                "services": [
                  {"id": "srv_25", "name": "ABC Motors tty - Vehicle Scrap"}
                ]
              }
            ]
          }
        }
      };

      final parsed = ProviderDashboardResponse.fromJson(backendJson);
      expect(parsed.success, isTrue);
      expect(parsed.data?.metrics?.totalServices, 10);
      expect(parsed.data?.metrics?.pendingApproval, 10);
      expect(parsed.data?.metrics?.categoryMetrics?.totalCategories, 10);
      expect(parsed.data?.metrics?.categoryMetrics?.pendingCategories, 10);
      expect(parsed.data?.metrics?.itemMetrics?.totalItems, 26);
      expect(parsed.data?.metrics?.itemMetrics?.pendingItems, 26);

      final counts = parsed.data?.servicesSummary?.counts;
      expect(counts?.all, 10);
      expect(counts?.totalCategories, 10);
      expect(counts?.totalItems, 26);

      final rawList = parsed.data!.servicesSummary!.items;
      expect(rawList.length, 10);

      final grouped = groupRawServicesToCategories(
        rawServices: rawList,
        providerStatus: 'UNDER_REVIEW',
      );
      expect(grouped.length, 10);

      // Verify prefilled category subtitles match exactly without client workarounds
      final tyreCard = grouped.firstWhere((s) => s.categorySlug == 'tyre_repair');
      expect(tyreCard.category, 'Tyre Replacement, Puncture repair, On-site Tyre Repair, Nitrogen Air');
      expect(tyreCard.statusBadge, 'Pending');

      final vehicleCareCard = grouped.firstWhere((s) => s.categorySlug == 'vehicle_care');
      expect(vehicleCareCard.category, 'Full Body Wash, Oil Change, Ceramic Coating, Paint Protection, Branch 2 - Vehicle Detailing');

      final accessoriesCard = grouped.firstWhere((s) => s.categorySlug == 'accessories');
      expect(accessoriesCard.category, 'dffd');
    });
  });
}
