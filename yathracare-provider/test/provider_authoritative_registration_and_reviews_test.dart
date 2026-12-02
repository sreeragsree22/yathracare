import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_review_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';

void main() {
  group('Provider Authoritative Registration & Multi-Branch Tests', () {
    test('1. Category registered under one branch', () {
      final json = {
        'success': true,
        'data': {
          'registered_business_types': [
            {
              'category_id': 'workshop',
              'is_registered': true,
              'registration_status': 'under_review',
              'branch_ids': ['branch_1'],
            }
          ],
          'business_types': ['workshop'],
          'branches': [
            {
              'id': 'branch_1',
              'name': 'Main Branch',
              'is_primary': 1,
              'enabled_service_category_ids': ['workshop'],
            }
          ],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(json).data!;
      expect(complete.isCategoryRegistered('workshop'), isTrue);
      expect(complete.getBranchIdsForCategory('workshop'), equals(['branch_1']));
      expect(complete.registeredBusinessCategorySlugs, equals(['workshop']));
      expect(complete.isCategoryRegistered('towing'), isFalse);
    });

    test('2. Same category registered under multiple branches', () {
      final json = {
        'success': true,
        'data': {
          'registered_business_types': [
            {
              'category_id': 'workshop',
              'is_registered': true,
              'registration_status': 'approved',
              'branch_ids': ['branch_1', 'branch_2'],
            }
          ],
          'business_types': ['workshop'],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(json).data!;
      expect(complete.isCategoryRegistered('workshop'), isTrue);
      final branchIds = complete.getBranchIdsForCategory('workshop');
      expect(branchIds, containsAll(['branch_1', 'branch_2']));
      expect(branchIds.length, equals(2));
    });

    test('3. Different categories registered under different branches', () {
      final json = {
        'success': true,
        'data': {
          'registered_business_types': [
            {
              'category_id': 'workshop',
              'is_registered': true,
              'registration_status': 'approved',
              'branch_ids': ['branch_1'],
            },
            {
              'category_id': 'vehicle_detailing',
              'is_registered': true,
              'registration_status': 'under_review',
              'branch_ids': ['branch_2'],
            }
          ],
          'business_types': ['workshop', 'vehicle_detailing'],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(json).data!;
      expect(complete.getBranchIdsForCategory('workshop'), equals(['branch_1']));
      expect(complete.getBranchIdsForCategory('vehicle_detailing'), equals(['branch_2']));
      expect(complete.registeredBusinessCategorySlugs, containsAll(['workshop', 'vehicle_detailing']));
    });

    test('4. Category registration without individual catalog services retains category-level card', () {
      // In the dashboard, when resolveProviderServices emits a category-level card without catalog items
      final rawServices = [
        const ServiceItemModel(
          id: 'cat_detailing_1',
          name: 'Vehicle Detailing',
          category: 'Vehicle Detailing',
          categorySlug: 'vehicle_detailing',
          location: 'Main Branch',
          branchId: 'branch_2',
          statusBadge: 'under_review',
          servicesOffered: [],
        )
      ];

      final branches = [
        const BranchModel(id: 'branch_1', name: 'HQ', isPrimary: true),
        const BranchModel(id: 'branch_2', name: 'Branch 2', isPrimary: false),
      ];

      final grouped = groupRawServicesToCategories(
        rawServices: rawServices,
        branches: branches,
        targetBranchId: null, // All branches view
      );

      expect(grouped.length, equals(1));
      expect(grouped.first.categorySlug, equals('vehicle_detailing'));
      expect(grouped.first.name, equals('Vehicle Detailing'));
      expect(grouped.first.branchId, equals('branch_2'));
    });

    test('5. Branch enabled but no actual category registration is never marked registered', () {
      final json = {
        'success': true,
        'data': {
          'registered_business_types': <dynamic>[],
          'business_types': <dynamic>[],
          'branches': [
            {
              'id': 'branch_1',
              'name': 'Main Branch',
              'is_primary': 1,
              'enabled_service_category_ids': ['towing', 'fuel', 'workshop'],
            }
          ],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(json).data!;
      expect(complete.registeredBusinessTypes, isEmpty);
      expect(complete.isCategoryRegistered('towing'), isFalse);
      expect(complete.isCategoryRegistered('fuel'), isFalse);
      expect(complete.isCategoryRegistered('workshop'), isFalse);
      expect(complete.registeredBusinessCategorySlugs, isEmpty);
    });

    test('6. Vehicle Care registered without Vehicle Detailing are strictly isolated', () {
      final json = {
        'success': true,
        'data': {
          'registered_business_types': [
            {
              'category_id': 'vehicle_care',
              'is_registered': true,
              'registration_status': 'approved',
              'branch_ids': ['branch_1'],
            }
          ],
          'business_types': ['vehicle_care'],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(json).data!;
      expect(complete.isCategoryRegistered('vehicle_care'), isTrue);
      expect(complete.isCategoryRegistered('vehicle_detailing'), isFalse);

      expect(ServiceIdentifiers.normalize('vehicle_care'), equals('vehicle_care'));
      expect(ServiceIdentifiers.normalize('vehicle_detailing'), equals('vehicle_detailing'));
      expect(ServiceIdentifiers.normalize('vehicle_care'), isNot(equals(ServiceIdentifiers.normalize('vehicle_detailing'))));
    });

    test('7. Vehicle Detailing registered without Vehicle Care are strictly isolated', () {
      final json = {
        'success': true,
        'data': {
          'registered_business_types': [
            {
              'category_id': 'vehicle_detailing',
              'is_registered': true,
              'registration_status': 'under_review',
              'branch_ids': ['branch_2'],
            }
          ],
          'business_types': ['vehicle_detailing'],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(json).data!;
      expect(complete.isCategoryRegistered('vehicle_detailing'), isTrue);
      expect(complete.isCategoryRegistered('vehicle_care'), isFalse);
    });
  });

  group('Dashboard Service Aggregation & Branch Filtering Tests', () {
    final sampleBranches = [
      const BranchModel(id: 'branch_1', name: 'HQ', isPrimary: true),
      const BranchModel(id: 'branch_2', name: 'North Branch', isPrimary: false),
    ];

    final sampleServices = [
      const ServiceItemModel(
        id: 'svc_1',
        name: 'Oil Change',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: 'Branch 1',
        branchId: 'branch_1',
        statusBadge: 'approved',
      ),
      const ServiceItemModel(
        id: 'svc_2',
        name: 'Vehicle Detailing',
        category: 'Vehicle Detailing',
        categorySlug: 'vehicle_detailing',
        location: 'Branch 2',
        branchId: 'branch_2',
        statusBadge: 'under_review',
      ),
    ];

    test('8. Dashboard all-branches aggregation retains all registered services without filter', () {
      final grouped = groupRawServicesToCategories(
        rawServices: sampleServices,
        branches: sampleBranches,
        targetBranchId: null, // All branches
      );

      expect(grouped.length, equals(2));
      final slugs = grouped.map((g) => g.categorySlug).toSet();
      expect(slugs, containsAll(['workshop', 'vehicle_detailing']));
    });

    test('9. Dashboard explicit branch filtering shows only that branch and prevents primary leakage', () {
      // 9a. Filtering for branch_2 only returns branch_2 services
      final branch2Grouped = groupRawServicesToCategories(
        rawServices: sampleServices,
        branches: sampleBranches,
        targetBranchId: 'branch_2',
      );
      expect(branch2Grouped.length, equals(1));
      expect(branch2Grouped.first.categorySlug, equals('vehicle_detailing'));
      expect(branch2Grouped.first.branchId, equals('branch_2'));

      // 9b. Primary branch services with null or branch_1 do not leak into branch_2
      final servicesWithNullBranch = [
        const ServiceItemModel(
          id: 'svc_primary',
          name: 'Wheel Alignment',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: 'Branch 1',
          branchId: null, // primary branch representation
          statusBadge: 'approved',
        ),
        const ServiceItemModel(
          id: 'svc_branch_2',
          name: 'Ceramic Coating',
          category: 'Vehicle Detailing',
          categorySlug: 'vehicle_detailing',
          location: 'Branch 2',
          branchId: 'branch_2',
          statusBadge: 'approved',
        ),
      ];

      final filteredForBranch2 = groupRawServicesToCategories(
        rawServices: servicesWithNullBranch,
        branches: sampleBranches,
        targetBranchId: 'branch_2',
      );
      expect(filteredForBranch2.length, equals(1));
      expect(filteredForBranch2.first.categorySlug, equals('vehicle_detailing'));
      expect(filteredForBranch2.first.branchId, equals('branch_2'));

      // 9c. When filtering for primary branch, null branch_id matches
      final filteredForPrimary = groupRawServicesToCategories(
        rawServices: servicesWithNullBranch,
        branches: sampleBranches,
        targetBranchId: 'branch_1',
      );
      expect(filteredForPrimary.length, equals(1));
      expect(filteredForPrimary.first.categorySlug, equals('workshop'));
    });
  });

  group('Customer Reviews Scoped & Provider-Wide Statistics Tests', () {
    test('10. Branch with zero reviews while provider has reviews elsewhere returns scoped 0.0 and 0 reviews without substituting provider stats', () {
      final jsonZeroReviews = {
        'success': true,
        'data': {
          'average_rating': 0.0,
          'total_reviews': 0,
          'provider_average_rating': 5.0,
          'provider_total_reviews': 3,
          'filters': {
            'branch_id': 'branch_1792757021_504',
            'category_id': null,
          },
          'reviews': <dynamic>[],
          'pagination': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 15,
            'total': 0,
          }
        }
      };

      final response = ProviderReviewsResponse.fromJson(jsonZeroReviews);

      expect(response.averageRating, equals(0.0));
      expect(response.totalReviews, equals(0));
      expect(response.providerAverageRating, equals(5.0));
      expect(response.providerTotalReviews, equals(3));
      expect(response.reviews, isEmpty);
      expect(response.pagination.total, equals(0));
      expect(response.filters['branch_id'], equals('branch_1792757021_504'));
      expect(response.filters['category_id'], isNull);
    });

    test('11. Category with zero reviews while provider has reviews elsewhere returns scoped 0.0 and 0 reviews', () {
      final jsonCategoryZero = {
        'success': true,
        'data': {
          'average_rating': 0.0,
          'total_reviews': 0,
          'provider_average_rating': 4.8,
          'provider_total_reviews': 5,
          'filters': {
            'branch_id': null,
            'category_id': 'vehicle_detailing',
          },
          'reviews': <dynamic>[],
          'pagination': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 15,
            'total': 0,
          }
        }
      };

      final response = ProviderReviewsResponse.fromJson(jsonCategoryZero);
      expect(response.averageRating, equals(0.0));
      expect(response.totalReviews, equals(0));
      expect(response.providerAverageRating, equals(4.8));
      expect(response.providerTotalReviews, equals(5));
      expect(response.filters['category_id'], equals('vehicle_detailing'));
      expect(response.reviews, isEmpty);
    });

    test('12. Provider-wide review statistics with no filters returns provider-wide stats and reviews', () {
      final jsonProviderWide = {
        'success': true,
        'data': {
          'average_rating': 5.0,
          'total_reviews': 3,
          'provider_average_rating': 5.0,
          'provider_total_reviews': 3,
          'filters': {
            'branch_id': null,
            'category_id': null,
          },
          'reviews': [
            {
              'id': 1,
              'branch_id': 'branch_1',
              'category_id': 'workshop',
              'user_name': 'Test User',
              'rating': 5,
              'comment': 'Great job',
              'date_text': '26 Nov 2026',
            }
          ],
          'pagination': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 15,
            'total': 3,
          }
        }
      };

      final response = ProviderReviewsResponse.fromJson(jsonProviderWide);
      expect(response.averageRating, equals(5.0));
      expect(response.totalReviews, equals(3));
      expect(response.providerAverageRating, equals(5.0));
      expect(response.providerTotalReviews, equals(3));
      expect(response.reviews.length, equals(1));
      expect(response.pagination.total, equals(3));
    });

    test('13. Backward compatibility with string array registered_business_types', () {
      // Handles legacy responses where registered_business_types was a list of strings
      final legacyJson = {
        'success': true,
        'data': {
          'registered_business_types': ['workshop', 'towing'],
          'business_types': ['workshop', 'towing'],
        }
      };

      final complete = OnboardingCompleteDetailsModel.fromJson(legacyJson).data!;
      expect(complete.isCategoryRegistered('workshop'), isTrue);
      expect(complete.isCategoryRegistered('towing'), isTrue);
      expect(complete.registeredBusinessCategorySlugs, containsAll(['workshop', 'towing']));
    });
  });
}
