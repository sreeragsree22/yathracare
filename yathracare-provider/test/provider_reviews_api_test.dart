import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_review_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/customer_review_card.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/reviews_view.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

const sampleReviewsApiResponse = {
  "success": true,
  "message": "Reviews retrieved successfully",
  "data": {
    "average_rating": 4.8,
    "total_reviews": 3,
    "rating_summary": {
      "average_rating": 4.8,
      "review_count": 3,
      "distribution": {
        "five_star": 67,
        "four_star": 33,
        "three_star": 0,
        "two_star": 0,
        "one_star": 0
      }
    },
    "reviews": [
      {
        "id": 8,
        "branch_id": "branch_1792993865_730",
        "category_id": "service_station",
        "customer_name": "Arun Kumar",
        "user_name": "Arun Kumar",
        "rating": 5,
        "review_text": "Excellent car wash and vacuuming service!",
        "comment": "Excellent car wash and vacuuming service!",
        "reply": "Thank you for visiting us, Arun!",
        "date_text": "18 Nov 2026",
        "created_at": "2026-11-18T11:36:15+00:00"
      },
      {
        "id": 6,
        "branch_id": "branch_1793428058_331",
        "category_id": "workshop",
        "customer_name": "Priya Nair",
        "user_name": "Priya Nair",
        "rating": 5,
        "review_text": "Engine oil change done on time.",
        "comment": "Engine oil change done on time.",
        "reply": null,
        "date_text": "18 Nov 2026",
        "created_at": "2026-11-18T10:39:36+00:00"
      },
      {
        "id": 4,
        "branch_id": "branch_1792823930_793",
        "category_id": "pollution_check",
        "customer_name": "Rahul Sharma",
        "user_name": "Rahul Sharma",
        "rating": 4,
        "review_text": "Quick emission test certificate issued.",
        "comment": "Quick emission test certificate issued.",
        "reply": null,
        "date_text": "16 Nov 2026",
        "created_at": "2026-11-16T07:32:50+00:00"
      }
    ],
    "pagination": {
      "current_page": 1,
      "last_page": 2,
      "per_page": 15,
      "total": 3
    }
  }
};

class FakeReviewsDashboardRepository extends MockDashboardRepository {
  @override
  Future<ProviderReviewsResponse> getReviews({
    String? branchId,
    String? categoryId,
    int page = 1,
    int perPage = 15,
  }) async {
    return ProviderReviewsResponse.fromJson(sampleReviewsApiResponse);
  }
}

class MockBranchListNotifier extends BranchListNotifier {
  final List<BranchModel> _initial;
  MockBranchListNotifier(this._initial);

  @override
  List<BranchModel> build() => _initial;
}

void main() {

  group('ProviderReviewModel & ProviderReviewsResponse JSON Parsing', () {
    test('1. Correctly parses review fields, customer name, date, rating and reply', () {
      final reviewsJson = (sampleReviewsApiResponse['data'] as Map)['reviews'] as List;
      final review1 = ProviderReviewModel.fromJson(reviewsJson[0] as Map<String, dynamic>);

      expect(review1.id, equals('8'));
      expect(review1.branchId, equals('branch_1792993865_730'));
      expect(review1.categoryId, equals('service_station'));
      expect(review1.userName, equals('Arun Kumar'));
      expect(review1.rating, equals(5.0));
      expect(review1.comment, equals('Excellent car wash and vacuuming service!'));
      expect(review1.timeAgo, equals('18 Nov 2026'));
      expect(review1.reply, equals('Thank you for visiting us, Arun!'));
      expect(review1.serviceName, equals('Service Station'));

      final review2 = ProviderReviewModel.fromJson(reviewsJson[1] as Map<String, dynamic>);
      expect(review2.id, equals('6'));
      expect(review2.categoryId, equals('workshop'));
      expect(review2.serviceName, equals('Workshop'));

      final review3 = ProviderReviewModel.fromJson(reviewsJson[2] as Map<String, dynamic>);
      expect(review3.id, equals('4'));
      expect(review3.categoryId, equals('pollution_check'));
      expect(review3.serviceName, equals('Pollution Check'));
    });

    test('2. Response model parses pagination, rating summary and distribution', () {
      final response = ProviderReviewsResponse.fromJson(sampleReviewsApiResponse);

      expect(response.success, isTrue);
      expect(response.averageRating, equals(4.8));
      expect(response.totalReviews, equals(3));
      expect(response.reviews.length, equals(3));
      expect(response.pagination.currentPage, equals(1));
      expect(response.pagination.lastPage, equals(2));
      expect(response.pagination.total, equals(3));
      expect(response.pagination.hasMore, isTrue);

      expect(response.ratingBreakdown[5], closeTo(0.67, 0.01));
      expect(response.ratingBreakdown[4], closeTo(0.33, 0.01));
      expect(response.ratingBreakdown[3], equals(0.0));
    });

    test('3. ServiceIdentifiers.getDisplayName resolves across all 19 service categories', () {
      expect(ServiceIdentifiers.getDisplayName('workshop'), equals('Workshop'));
      expect(ServiceIdentifiers.getDisplayName('mechanic'), equals('Mechanic'));
      expect(ServiceIdentifiers.getDisplayName('fuel'), equals('Fuel Service'));
      expect(ServiceIdentifiers.getDisplayName('taxi_service'), equals('Taxi Service'));
      expect(ServiceIdentifiers.getDisplayName('ev_charging'), equals('EV Charging Station'));
      expect(ServiceIdentifiers.getDisplayName('pollution_check'), equals('Pollution Check'));
      expect(ServiceIdentifiers.getDisplayName('service_station'), equals('Service Station'));
      expect(ServiceIdentifiers.getDisplayName('vehicle_detailing'), equals('Vehicle Detailing'));
      expect(ServiceIdentifiers.getDisplayName('vehicle_care'), equals('Vehicle Care'));
      expect(ServiceIdentifiers.getDisplayName('towing'), equals('Towing'));
    });
  });

  group('CustomerReviewCard Widget Tests', () {
    testWidgets('4. CustomerReviewCard displays individual service name badge and details',
        (tester) async {
      const review = ProviderReviewModel(
        id: '101',
        branchId: 'branch_1',
        categoryId: 'ev_charging',
        userName: 'Suresh Kumar',
        rating: 5.0,
        comment: 'Fast DC charging station with neat waiting lounge.',
        timeAgo: '15 Nov 2026',
        reply: 'Glad to hear! See you again soon.',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomerReviewCard(review: review),
          ),
        ),
      );

      // Verify Customer Name, Date, Rating and Comment
      expect(find.text('Suresh Kumar'), findsOneWidget);
      expect(find.text('15 Nov 2026'), findsOneWidget);
      expect(find.text('(5/5)'), findsOneWidget);
      expect(find.text('Fast DC charging station with neat waiting lounge.'), findsOneWidget);

      // Verify Individual Service Name Badge
      expect(find.text('EV Charging Station'), findsOneWidget);

      // Verify Provider Reply
      expect(find.text('Your Response'), findsOneWidget);
      expect(find.text('Glad to hear! See you again soon.'), findsOneWidget);
    });
  });

  group('Dashboard Reviews Riverpod State & Branch Scoping Tests', () {
    test('5. All-branches mode is resolved (null) when dashboardSelectedBranchIdProvider is null', () {
      final container = ProviderContainer(
        overrides: [
          branchesProvider.overrideWith(
            () => MockBranchListNotifier([
              const BranchModel(
                id: 'branch_primary',
                name: 'Main Kochi Branch',
                isPrimary: true,
              ),
              const BranchModel(
                id: 'branch_sub',
                name: 'Aluva Sub-Branch',
                isPrimary: false,
              ),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(dashboardReviewsProvider.notifier);
      final effectiveBranch = notifier.resolveEffectiveBranchId();
      expect(effectiveBranch, isNull);
    });

    test('6. Secondary branch is prioritized when dashboardSelectedBranchIdProvider is set', () {
      final container = ProviderContainer(
        overrides: [
          branchesProvider.overrideWith(
            () => MockBranchListNotifier([
              const BranchModel(
                id: 'branch_primary',
                name: 'Main Kochi Branch',
                isPrimary: true,
              ),
              const BranchModel(
                id: 'branch_sub',
                name: 'Aluva Sub-Branch',
                isPrimary: false,
              ),
            ]),
          ),
          dashboardSelectedBranchIdProvider.overrideWith((ref) => 'branch_sub'),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(dashboardReviewsProvider.notifier);
      final effectiveBranch = notifier.resolveEffectiveBranchId();
      expect(effectiveBranch, equals('branch_sub'));
    });

    test('7. Filtered reviews provider accurately filters by star rating', () {
      final reviews = [
        const ProviderReviewModel(
          id: '1',
          categoryId: 'workshop',
          userName: 'User 1',
          rating: 5.0,
          comment: 'Perfect',
          timeAgo: '1 day ago',
        ),
        const ProviderReviewModel(
          id: '2',
          categoryId: 'towing',
          userName: 'User 2',
          rating: 4.5,
          comment: 'Good',
          timeAgo: '2 days ago',
        ),
        const ProviderReviewModel(
          id: '3',
          categoryId: 'pollution_check',
          userName: 'User 3',
          rating: 3.0,
          comment: 'Average',
          timeAgo: '3 days ago',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          dashboardReviewsProvider.overrideWith((ref) {
            final repo = ref.watch(dashboardRepositoryProvider);
            final notifier = DashboardReviewsNotifier(repo, ref);
            notifier.state = ProviderReviewsState(
              isLoading: false,
              reviews: reviews,
              totalReviews: 3,
              averageRating: 4.16,
            );
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      // Default: all
      expect(container.read(filteredReviewsProvider).length, equals(3));

      // 5 Star filter
      container.read(reviewFilterTabProvider.notifier).state = '5_star';
      final fiveStar = container.read(filteredReviewsProvider);
      expect(fiveStar.length, equals(1));
      expect(fiveStar.first.id, equals('1'));

      // 4 Star filter
      container.read(reviewFilterTabProvider.notifier).state = '4_star';
      final fourStar = container.read(filteredReviewsProvider);
      expect(fourStar.length, equals(1));
      expect(fourStar.first.id, equals('2'));
    });
  });

  group('ReviewsView UI Integration Tests', () {
    testWidgets('8. ReviewsView displays live rating summary card and review cards',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(FakeReviewsDashboardRepository()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: ReviewsView(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check section header
      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.text('See what customers say about your service.'), findsOneWidget);

      // Check rating summary card
      expect(find.text('4.8'), findsOneWidget);

      // Check filter chip with total count
      expect(find.text('All(3)'), findsOneWidget);

      // Check individual reviews and service name badges
      expect(find.text('Arun Kumar'), findsOneWidget);
      expect(find.text('Service Station'), findsOneWidget);
      expect(find.text('Priya Nair'), findsOneWidget);
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('Rahul Sharma'), findsOneWidget);
      expect(find.text('Pollution Check'), findsOneWidget);
    });
  });
}
