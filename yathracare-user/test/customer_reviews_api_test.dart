import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/reviews/data/models/branch_review_model.dart';
import 'package:yathra_care/features/reviews/data/repositories/reviews_repository.dart';
import 'package:yathra_care/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/customer_reviews_screen.dart';

void main() {
  const sampleBranchReviewsJson = {
    "success": true,
    "data": {
      "branch_id": "branch_1793776544_352",
      "category_id": "workshop",
      "rating_summary": {
        "average_rating": 4.8,
        "review_count": 12,
        "distribution": {
          "five_star": 85,
          "four_star": 12,
          "three_star": 3,
          "two_star": 0,
          "one_star": 0
        }
      },
      "reviews": [
        {
          "id": 1,
          "user_name": "Rahul Menon",
          "rating": 5,
          "date_text": "11 Nov 2026",
          "comment":
              "Very professional service and courteous staff. Highly recommended!"
        },
        {
          "id": 2,
          "user_name": "Ananya Sharma",
          "rating": 4,
          "date_text": "05 Nov 2026",
          "comment": "Good turnaround time for suspension work."
        }
      ],
      "pagination": {
        "current_page": 1,
        "last_page": 2,
        "per_page": 10,
        "total": 12
      }
    }
  };

  group('Branch Reviews Model Parsing Tests', () {
    test('parses BranchReviewsResponse with summary, distribution, and reviews',
        () {
      final response =
          BranchReviewsResponse.fromJson(sampleBranchReviewsJson);

      expect(response.success, isTrue);
      expect(response.branchId, equals('branch_1793776544_352'));
      expect(response.categoryId, equals('workshop'));
      expect(response.ratingSummary.averageRating, equals(4.8));
      expect(response.ratingSummary.reviewCount, equals(12));
      expect(response.ratingSummary.distribution.fiveStar, equals(85.0));
      expect(response.ratingSummary.distribution.fourStar, equals(12.0));
      expect(response.ratingSummary.distribution.fraction(5), closeTo(0.85, 0.01));
      expect(response.ratingSummary.distribution.pctText(5), equals('85%'));

      expect(response.reviews.length, equals(2));
      expect(response.reviews.first.id, equals('1'));
      expect(response.reviews.first.userName, equals('Rahul Menon'));
      expect(response.reviews.first.rating, equals(5.0));
      expect(response.reviews.first.dateText, equals('11 Nov 2026'));
      expect(
        response.reviews.first.comment,
        contains('Very professional service'),
      );

      expect(response.pagination.currentPage, equals(1));
      expect(response.pagination.lastPage, equals(2));
      expect(response.pagination.total, equals(12));
      expect(response.pagination.hasMore, isTrue);
    });

    test('SubmitReviewRequest generates exact request body', () {
      const request = SubmitReviewRequest(
        rating: 5,
        reviewText: 'Fixed suspension quickly.',
        categoryId: 'workshop',
      );

      final json = request.toJson();
      expect(json['rating'], equals(5));
      expect(json['review_text'], equals('Fixed suspension quickly.'));
      expect(json['category_id'], equals('workshop'));
      expect(json.containsKey('review'), isFalse);
    });

    test('SubmitReviewRequest handles rating only without optional review_text', () {
      const request = SubmitReviewRequest(
        rating: 4,
        categoryId: 'fuel',
      );

      final json = request.toJson();
      expect(json['rating'], equals(4));
      expect(json.containsKey('review_text'), isFalse);
      expect(json['category_id'], equals('fuel'));
    });

    test('SubmitReviewResponse parses 201 Created response', () {
      const sampleSubmitResponse = {
        "success": true,
        "message": "Review submitted successfully",
        "data": {
          "id": 16,
          "rating": 5,
          "review_text": "Fixed suspension quickly.",
          "created_at": "2026-11-12T16:00:00.000000Z"
        }
      };

      final response = SubmitReviewResponse.fromJson(sampleSubmitResponse);
      expect(response.success, isTrue);
      expect(response.message, equals('Review submitted successfully'));
      expect(response.reviewId, equals('16'));
      expect(response.rating, equals(5));
      expect(response.reviewText, equals('Fixed suspension quickly.'));
    });
  });

  group('ReviewsRepository API Integration Tests', () {
    test('fetchBranchReviews calls correct endpoint with query parameters',
        () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      Map<String, dynamic>? capturedQuery;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedQuery = options.queryParameters;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleBranchReviewsJson,
              ),
            );
          },
        ),
      );

      final repo = ReviewsRepository(dioClient: dioClient);
      final result = await repo.fetchBranchReviews(
        branchId: 'branch_1793776544_352',
        categoryId: 'workshop',
        page: 1,
        perPage: 10,
      );

      expect(capturedPath,
          equals('/user/branches/branch_1793776544_352/reviews'));
      expect(capturedQuery?['category_id'], equals('workshop'));
      expect(capturedQuery?['page'], equals(1));
      expect(capturedQuery?['per_page'], equals(10));
      expect(result.success, isTrue);
      expect(result.reviews.length, equals(2));
    });

    test('submitBranchReview sends POST request with exact branch and fields',
        () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      String? capturedMethod;
      dynamic capturedData;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedMethod = options.method;
            capturedData = options.data;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 201,
                data: {
                  "success": true,
                  "message": "Review submitted successfully",
                  "data": {
                    "id": 16,
                    "rating": 5,
                    "review_text": "Great service!",
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = ReviewsRepository(dioClient: dioClient);
      final result = await repo.submitBranchReview(
        branchId: 'branch_1793776544_352',
        rating: 5,
        reviewText: 'Great service!',
        categoryId: 'workshop',
      );

      expect(capturedPath,
          equals('/user/branches/branch_1793776544_352/reviews'));
      expect(capturedMethod, equals('POST'));
      expect(capturedData['rating'], equals(5));
      expect(capturedData['review_text'], equals('Great service!'));
      expect(capturedData['category_id'], equals('workshop'));
      expect(result.success, isTrue);
    });

    test('submitBranchReview extracts server error message gracefully',
        () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    "message": "The rating must be between 1 and 5.",
                    "errors": {
                      "rating": ["The rating must be between 1 and 5."]
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = ReviewsRepository(dioClient: dioClient);
      final result = await repo.submitBranchReview(
        branchId: 'branch_1793776544_352',
        rating: 6,
      );

      expect(result.success, isFalse);
      expect(result.message, contains('The rating must be between 1 and 5'));
    });
  });

  group('BranchReviewsNotifier Pagination & State Management Tests', () {
    test('loadInitial loads page 1 and loadMore appends page 2 deduplicated',
        () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      int requestCount = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestCount++;
            final page = options.queryParameters['page'] ?? 1;
            if (page == 1) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: sampleBranchReviewsJson,
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    "success": true,
                    "data": {
                      "branch_id": "branch_1793776544_352",
                      "category_id": "workshop",
                      "rating_summary": {
                        "average_rating": 4.8,
                        "review_count": 12,
                        "distribution": {
                          "five_star": 85,
                          "four_star": 12,
                          "three_star": 3,
                          "two_star": 0,
                          "one_star": 0
                        }
                      },
                      "reviews": [
                        {
                          "id": 3,
                          "user_name": "Karthik Nair",
                          "rating": 5,
                          "date_text": "01 Nov 2026",
                          "comment": "Super clean workshop!"
                        }
                      ],
                      "pagination": {
                        "current_page": 2,
                        "last_page": 2,
                        "per_page": 10,
                        "total": 12
                      }
                    }
                  },
                ),
              );
            }
          },
        ),
      );

      final repo = ReviewsRepository(dioClient: dioClient);
      const params = BranchReviewsParams(
        branchId: 'branch_1793776544_352',
        categorySlug: 'workshop',
      );

      final notifier = BranchReviewsNotifier(repo, params);
      await notifier.loadInitial();

      expect(notifier.state.reviews.length, equals(2));
      expect(notifier.state.hasMore, isTrue);

      // Load next page
      await notifier.loadMore();

      expect(notifier.state.reviews.length, equals(3));
      expect(notifier.state.reviews.last.userName, equals('Karthik Nair'));
      expect(notifier.state.pagination.currentPage, equals(2));
      expect(notifier.state.hasMore, isFalse);
      expect(requestCount, greaterThanOrEqualTo(2));
    });

    test('submitReview fails with friendly message when token is missing',
        () async {
      await AuthSession.instance.clearSession();

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleBranchReviewsJson,
              ),
            );
          },
        ),
      );
      final repo = ReviewsRepository(dioClient: DioClient.withDio(dio));
      const params = BranchReviewsParams(
        branchId: 'branch_1793776544_352',
        categorySlug: 'workshop',
      );

      final notifier = BranchReviewsNotifier(repo, params);
      final success = await notifier.submitReview(rating: 5, reviewText: 'Nice');

      expect(success, isFalse);
      expect(notifier.state.submitError,
          contains('Please sign in with your mobile number'));
    });
  });

  group('CustomerReviewsScreen Widget Tests', () {
    ReviewsRepository createMockRepo() {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleBranchReviewsJson,
              ),
            );
          },
        ),
      );
      return ReviewsRepository(dioClient: DioClient.withDio(dio));
    }

    testWidgets('CustomerReviewsScreen renders rating summary and reviews list',
        (tester) async {
      const sampleReviewsResponse = BranchReviewsResponse(
        success: true,
        branchId: 'branch_1793776544_352',
        categoryId: 'workshop',
        ratingSummary: RatingSummary(
          averageRating: 4.8,
          reviewCount: 12,
          distribution: RatingDistribution(
            fiveStar: 85,
            fourStar: 12,
            threeStar: 3,
          ),
        ),
        reviews: [
          BranchReviewItem(
            id: 'rev_1',
            userName: 'Rahul Menon',
            rating: 5.0,
            dateText: '11 Nov 2026',
            comment: 'Very professional service and courteous staff.',
          ),
        ],
        pagination: ReviewPagination(
          currentPage: 1,
          lastPage: 1,
          total: 12,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchReviewsProvider(
              const BranchReviewsParams(
                branchId: 'branch_1793776544_352',
                categorySlug: 'workshop',
              ),
            ).overrideWith((ref) {
              final notifier = BranchReviewsNotifier(
                createMockRepo(),
                const BranchReviewsParams(
                  branchId: 'branch_1793776544_352',
                  categorySlug: 'workshop',
                ),
              );
              notifier.state = BranchReviewsState(
                isLoading: false,
                response: sampleReviewsResponse,
                reviews: sampleReviewsResponse.reviews,
                ratingSummary: sampleReviewsResponse.ratingSummary,
                pagination: sampleReviewsResponse.pagination,
              );
              return notifier;
            }),
          ],
          child: const MaterialApp(
            home: CustomerReviewsScreen(
              branchId: 'branch_1793776544_352',
              branchName: 'Kalamassery Auto Hub',
              categorySlug: 'workshop',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.text('Kalamassery Auto Hub'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('12 Reviews'), findsOneWidget);
      expect(find.text('Rahul Menon'), findsOneWidget);
      expect(find.textContaining('Very professional service'), findsOneWidget);
      expect(find.text('Add Review'), findsOneWidget);
    });

    testWidgets('Add Review button opens bottom sheet with rating picker',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchReviewsProvider(
              const BranchReviewsParams(
                branchId: 'branch_1793776544_352',
                categorySlug: 'workshop',
              ),
            ).overrideWith((ref) {
              final notifier = BranchReviewsNotifier(
                createMockRepo(),
                const BranchReviewsParams(
                  branchId: 'branch_1793776544_352',
                  categorySlug: 'workshop',
                ),
              );
              notifier.state = const BranchReviewsState(
                isLoading: false,
                reviews: [],
              );
              return notifier;
            }),
          ],
          child: const MaterialApp(
            home: CustomerReviewsScreen(
              branchId: 'branch_1793776544_352',
              branchName: 'Kalamassery Auto Hub',
              categorySlug: 'workshop',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Add Review" button
      await tester.tap(find.text('Add Review'));
      await tester.pumpAndSettle();

      // Bottom sheet should be visible
      expect(find.text('Write a Review'), findsOneWidget);
      expect(find.text('Your Rating'), findsOneWidget);
      expect(find.text('Your Review (Optional)'), findsOneWidget);
      expect(find.text('Submit Review'), findsOneWidget);
    });
  });
}
