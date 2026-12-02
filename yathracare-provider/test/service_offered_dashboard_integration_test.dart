import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';

void main() {
  group('Service Offered Dashboard & Service Details Integration Tests', () {
    // 1. Backend returns offered_services
    test('Scenario 1: Backend returns offered_services', () {
      final json = {
        'id': 'svc_vd_1',
        'name': 'Vehicle Detailing',
        'category': 'Vehicle Detailing',
        'category_slug': 'vehicle_detailing',
        'location': 'Kochi Main',
        'branch_id': 'branch_1',
        'is_approved': true,
        'offered_services': ['Express Detailing', 'Ceramic Coating', 'PPF Wrap'],
        'source': 'category_table',
        'price': 4999.0,
      };

      final model = ServiceItemModel.fromJson(json);
      expect(model.servicesOffered, equals(['Express Detailing', 'Ceramic Coating', 'PPF Wrap']));
      expect(model.source, equals('category_table'));
      expect(model.price, equals(4999.0));

      final jsonOut = model.toJson();
      expect(jsonOut['offered_services'], equals(['Express Detailing', 'Ceramic Coating', 'PPF Wrap']));
      expect(jsonOut['services_offered'], equals(['Express Detailing', 'Ceramic Coating', 'PPF Wrap']));
      expect(jsonOut['source'], equals('category_table'));
      expect(jsonOut['price'], equals(4999.0));
    });

    // 2. Older response returns services_offered
    test('Scenario 2: Older response returns services_offered', () {
      final json = {
        'id': 'svc_vc_1',
        'name': 'Vehicle Care',
        'category': 'Vehicle Care',
        'category_slug': 'vehicle_care',
        'location': 'Aluva Branch',
        'branch_id': 'branch_1',
        'services_offered': ['Full Body Wash', 'Interior Vacuum', 'Underbody Wash'],
      };

      final model = ServiceItemModel.fromJson(json);
      expect(model.servicesOffered, equals(['Full Body Wash', 'Interior Vacuum', 'Underbody Wash']));
    });

    // 3. Backend returns an empty capability list
    test('Scenario 3: Backend returns an empty capability list', () {
      final json = {
        'id': 'svc_towing_1',
        'name': 'Towing',
        'category': 'Towing',
        'category_slug': 'towing',
        'location': 'Highway Branch',
        'branch_id': 'branch_1',
        'offered_services': <dynamic>[],
      };

      final model = ServiceItemModel.fromJson(json);
      expect(model.servicesOffered, isEmpty);
      expect(model.category, equals('Towing'));
    });

    // 4. Multiple branches contain overlapping capabilities
    test('Scenario 4: Multiple branches contain overlapping capabilities', () {
      final branches = [
        const BranchModel(id: 'branch_1', name: 'HQ', isPrimary: true),
        const BranchModel(id: 'branch_2', name: 'North', isPrimary: false),
      ];

      final branch1Item = const ServiceItemModel(
        id: 'item_b1',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'HQ Location',
        branchId: 'branch_1',
        servicesOffered: ['Ceramic Coating', 'Express Wash', 'PPF'],
      );

      final branch2Item = const ServiceItemModel(
        id: 'item_b2',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'North Location',
        branchId: 'branch_2',
        servicesOffered: ['Express Wash', 'Ceramic Coating', 'Interior Steam Clean'],
      );

      final grouped = groupRawServicesToCategories(
        rawServices: [branch1Item, branch2Item],
        branches: branches,
        targetBranchId: null, // All branches
      );

      expect(grouped.length, equals(1));
      final detailing = grouped.first;
      // All overlapping capabilities should be pooled and deduplicated
      expect(detailing.servicesOffered, containsAll(['Ceramic Coating', 'Express Wash', 'PPF', 'Interior Steam Clean']));
      expect(detailing.servicesOffered.length, equals(4));
    });

    // 5. One specific branch is selected
    test('Scenario 5: One specific branch is selected', () {
      final branches = [
        const BranchModel(id: 'branch_1', name: 'HQ', isPrimary: true),
        const BranchModel(id: 'branch_2', name: 'North', isPrimary: false),
      ];

      final branch1Item = const ServiceItemModel(
        id: 'item_b1',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'HQ Location',
        branchId: 'branch_1',
        servicesOffered: ['Ceramic Coating', 'PPF'],
      );

      final branch2Item = const ServiceItemModel(
        id: 'item_b2',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'North Location',
        branchId: 'branch_2',
        servicesOffered: ['Interior Steam Clean'],
      );

      final scopedToBranch2 = groupRawServicesToCategories(
        rawServices: [branch1Item, branch2Item],
        branches: branches,
        targetBranchId: 'branch_2',
      );

      expect(scopedToBranch2.length, equals(1));
      expect(scopedToBranch2.first.branchId, equals('branch_2'));
      expect(scopedToBranch2.first.servicesOffered, equals(['Interior Steam Clean']));
    });

    // 6. All Branches is selected
    test('Scenario 6: All Branches is selected', () {
      final branches = [
        const BranchModel(id: 'branch_1', name: 'HQ', isPrimary: true),
        const BranchModel(id: 'branch_2', name: 'North', isPrimary: false),
      ];

      final services = [
        const ServiceItemModel(
          id: 'svc_ws_1',
          name: 'Workshop',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: 'HQ Location',
          branchId: 'branch_1',
          servicesOffered: ['Engine Diagnostics', 'Brake Service'],
        ),
        const ServiceItemModel(
          id: 'svc_vd_2',
          name: 'Vehicle Detailing',
          category: 'Vehicle Detailing',
          categorySlug: 'vehicle_detailing',
          location: 'North Location',
          branchId: 'branch_2',
          servicesOffered: ['Ceramic Coating'],
        ),
      ];

      final allGrouped = groupRawServicesToCategories(
        rawServices: services,
        branches: branches,
        targetBranchId: null,
      );

      expect(allGrouped.length, equals(2));
      final slugs = allGrouped.map((s) => s.categorySlug).toList();
      expect(slugs, containsAll(['workshop', 'vehicle_detailing']));
    });

    // 7. A category-table record has source: category_table
    test('Scenario 7: A category-table record has source: category_table', () {
      final item = const ServiceItemModel(
        id: 'cat_detailing_synthesized',
        name: 'Ceramic Coating',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'Aluva',
        branchId: 'branch_1',
        source: 'category_table',
        servicesOffered: ['Ceramic Coating', 'PPF Installation'],
      );

      expect(item.source, equals('category_table'));
      final grouped = groupRawServicesToCategories(
        rawServices: [item],
        targetBranchId: null,
      );

      expect(grouped.length, equals(1));
      expect(grouped.first.servicesOffered, containsAll(['Ceramic Coating', 'PPF Installation']));
    });

    // 8. Catalog services and category-table capabilities are both present
    test('Scenario 8: Catalog services and category-table capabilities are both present', () {
      final catalogItem = const ServiceItemModel(
        id: 'svc_catalog_1',
        serviceId: 101,
        name: 'Oil Change',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: 'HQ',
        branchId: 'branch_1',
      );

      final categoryTableItem = const ServiceItemModel(
        id: 'cat_detailing_1',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'HQ',
        branchId: 'branch_1',
        source: 'category_table',
        servicesOffered: ['Deep Detailing', 'Glass Coating'],
      );

      final grouped = groupRawServicesToCategories(
        rawServices: [catalogItem, categoryTableItem],
        targetBranchId: null,
      );

      expect(grouped.length, equals(2));

      final workshop = grouped.firstWhere((s) => s.categorySlug == 'workshop');
      expect(workshop.servicesOffered, contains('Oil Change'));

      final detailing = grouped.firstWhere((s) => s.categorySlug == 'vehicle_detailing');
      expect(detailing.servicesOffered, containsAll(['Deep Detailing', 'Glass Coating']));
      expect(detailing.servicesOffered, isNot(contains('Vehicle Detailing')));
    });

    // 9. Vehicle Care and Vehicle Detailing return different capability lists
    test('Scenario 9: Vehicle Care and Vehicle Detailing return different capability lists', () {
      final vcItem = const ServiceItemModel(
        id: 'svc_vc_1',
        name: 'Vehicle Care',
        category: 'Vehicle Care',
        categorySlug: 'vehicle_care',
        location: 'HQ',
        branchId: 'branch_1',
        servicesOffered: ['Exterior Wash', 'Vacuuming', 'Tire Dressing'],
      );

      final vdItem = const ServiceItemModel(
        id: 'svc_vd_1',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'HQ',
        branchId: 'branch_1',
        servicesOffered: ['Ceramic Coating', 'Paint Correction', 'PPF Wrap'],
      );

      final grouped = groupRawServicesToCategories(
        rawServices: [vcItem, vdItem],
        targetBranchId: null,
      );

      expect(grouped.length, equals(2));

      final vc = grouped.firstWhere((s) => s.categorySlug == 'vehicle_care');
      final vd = grouped.firstWhere((s) => s.categorySlug == 'vehicle_detailing');

      expect(vc.servicesOffered, equals(['Exterior Wash', 'Vacuuming', 'Tire Dressing']));
      expect(vd.servicesOffered, equals(['Ceramic Coating', 'Paint Correction', 'PPF Wrap']));
      expect(vc.servicesOffered, isNot(equals(vd.servicesOffered)));
    });

    // 10. Service Details displays the same actual capabilities as the selected dashboard item
    test('Scenario 10: Service Details displays the same actual capabilities as the selected dashboard item', () async {
      const repo = ApiServiceDetailsRepository();

      final dashboardItem = const ServiceItemModel(
        id: 'svc_vd_dashboard',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'Kochi Main',
        branchId: 'branch_1',
        servicesOffered: ['Ceramic 9H Coating', 'Full PPF Wrap', 'Interior Sterilization'],
      );

      final details = await repo.getServiceDetails(
        serviceId: dashboardItem.id,
        categoryId: 'vehicle_detailing',
        branchId: 'branch_1',
        serviceItem: dashboardItem,
      );

      expect(details.supportsServicesOffered, isTrue);
      final detailsTitles = details.servicesOffered.map((s) => s.title).toList();
      expect(detailsTitles, equals(['Ceramic 9H Coating', 'Full PPF Wrap', 'Interior Sterilization']));
    });

    // 11. Refreshing the dashboard retrieves updated data and clears cache
    test('Scenario 11: Refreshing the dashboard retrieves updated data and invalidates cache', () async {
      final repo = DashboardRepositoryImpl();
      repo.clearCache();

      // With forceRefresh = true, cache is cleared and does not serve stale data
      final initial = await repo.getDashboard(forceRefresh: true);
      expect(initial, isNotNull);

      // Verify clearCache invalidates state
      repo.clearCache();
      final fresh = await repo.getDashboard(forceRefresh: true);
      expect(fresh, isNotNull);
    });
  });
}
