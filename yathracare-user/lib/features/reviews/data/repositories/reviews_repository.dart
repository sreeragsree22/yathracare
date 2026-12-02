import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/reviews/data/models/branch_review_model.dart';
import 'package:yathra_care/features/reviews/data/models/review_item_model.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';

class ReviewsRepository {
  final DioClient _dioClient;

  ReviewsRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Fetch user-level reviews and pending reviews using GET /api/user/reviews
  /// Resolves user identity from authenticated Bearer token without passing user IDs
  Future<UserReviewsResponse> getUserReviews() async {
    final url = ApiEndpoints.userReviews;
    debugPrint('-------------------- [GET USER REVIEWS API REQUEST] --------------------');
    debugPrint('🌐 [UserReviewsRequest] Endpoint: $url');
    debugPrint('📋 [UserReviewsRequest] Auth: Sanctum Bearer token attached by DioClient');
    debugPrint('------------------------------------------------------------------------');

    try {
      final response = await _dioClient.client.get(url);
      final data = response.data;

      if (data is Map<String, dynamic>) {
        final parsed = UserReviewsResponse.fromJson(data);
        debugPrint('-------------------- [GET USER REVIEWS API RESPONSE] -------------------');
        debugPrint('✅ [UserReviewsResponse] Reviewed: ${parsed.reviewed.length} | To Review: ${parsed.toReview.length} (HTTP ${response.statusCode})');
        debugPrint('------------------------------------------------------------------------');
        return parsed;
      }

      return const UserReviewsResponse(
        success: false,
        message: 'Invalid response format from server',
      );
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to retrieve user reviews');
      debugPrint('❌ [UserReviewsError] Dio Error: $errorMsg (Status: ${e.response?.statusCode})');
      return UserReviewsResponse(
        success: false,
        message: errorMsg,
      );
    } catch (e) {
      debugPrint('❌ [UserReviewsError] Unexpected Error: $e');
      return UserReviewsResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<BranchReviewsResponse> fetchBranchReviews({
    required String branchId,
    String? categoryId,
    int page = 1,
    int perPage = 10,
  }) async {
    final cleanBranchId = branchId.trim();
    final cleanCategory = categoryId?.trim();
    final url = ApiEndpoints.branchReviews(cleanBranchId);

    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (cleanCategory != null && cleanCategory.isNotEmpty) {
      queryParams['category_id'] = cleanCategory;
    }

    debugPrint('-------------------- [BRANCH REVIEWS API REQUEST] --------------------');
    debugPrint('🌐 [BranchReviewsRequest] Branch: $cleanBranchId | Category: ${cleanCategory ?? "(all)"} | Page: $page (per_page: $perPage)');
    debugPrint('📍 [BranchReviewsRequest] Endpoint: $url');
    debugPrint('📋 [BranchReviewsRequest] Query Params: $queryParams');
    debugPrint('----------------------------------------------------------------------');

    try {
      final response = await _dioClient.client.get(
        url,
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = BranchReviewsResponse.fromJson(data);
        debugPrint('-------------------- [BRANCH REVIEWS API RESPONSE] -------------------');
        debugPrint('✅ [BranchReviewsResponse] Branch: $cleanBranchId | Reviews: ${parsed.reviews.length} | Page: ${parsed.pagination.currentPage}/${parsed.pagination.lastPage} | Avg: ${parsed.ratingSummary.averageRating} (HTTP ${response.statusCode})');
        debugPrint('----------------------------------------------------------------------');
        return parsed;
      }

      return BranchReviewsResponse(
        success: false,
        message: 'Invalid response format',
        branchId: cleanBranchId,
      );
    } catch (e) {
      debugPrint('--------------------- [BRANCH REVIEWS API ERROR] ---------------------');
      debugPrint('❌ [BranchReviewsError] Branch: $cleanBranchId | Category: $cleanCategory | Page: $page');
      debugPrint('⚠️ [BranchReviewsError] Error: $e');
      debugPrint('----------------------------------------------------------------------');
      return BranchReviewsResponse(
        success: false,
        message: e.toString(),
        branchId: cleanBranchId,
      );
    }
  }

  Future<SubmitReviewResponse> submitBranchReview({
    required String branchId,
    required int rating,
    String? reviewText,
    String? categoryId,
  }) async {
    final cleanBranchId = branchId.trim();
    final cleanCategory = categoryId?.trim();
    final url = ApiEndpoints.branchReviews(cleanBranchId);

    final request = SubmitReviewRequest(
      rating: rating,
      reviewText: reviewText,
      categoryId: cleanCategory,
    );

    debugPrint('-------------------- [SUBMIT REVIEW API REQUEST] --------------------');
    debugPrint('🌐 [SubmitReviewRequest] Branch: $cleanBranchId | Category: ${cleanCategory ?? "(none)"} | Rating: $rating');
    debugPrint('📍 [SubmitReviewRequest] Endpoint: $url');
    debugPrint('📝 [SubmitReviewRequest] Review Text: ${reviewText != null && reviewText.trim().isNotEmpty ? reviewText.trim() : "(none)"}');
    debugPrint('----------------------------------------------------------------------');

    try {
      final response = await _dioClient.client.post(
        url,
        data: request.toJson(),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = SubmitReviewResponse.fromJson(data);
        debugPrint('-------------------- [SUBMIT REVIEW API RESPONSE] -------------------');
        debugPrint('✅ [SubmitReviewResponse] Success: ${parsed.success} | Msg: ${parsed.message} | ReviewId: ${parsed.reviewId} (HTTP ${response.statusCode})');
        debugPrint('----------------------------------------------------------------------');
        return parsed;
      }

      return const SubmitReviewResponse(
        success: false,
        message: 'Invalid response format from server',
      );
    } on DioException catch (dioErr) {
      String errMsg = dioErr.message ?? 'Submission failed';
      if (dioErr.response?.data is Map<String, dynamic>) {
        final respMap = dioErr.response!.data as Map<String, dynamic>;
        if (respMap['message'] != null) {
          errMsg = respMap['message'].toString();
        } else if (respMap['errors'] is Map) {
          final errs = respMap['errors'] as Map;
          errMsg = errs.values.map((v) => v is List ? v.join(', ') : v.toString()).join(' | ');
        }
      }

      debugPrint('--------------------- [SUBMIT REVIEW API ERROR] ---------------------');
      debugPrint('❌ [SubmitReviewError] Branch: $cleanBranchId | Status: ${dioErr.response?.statusCode}');
      debugPrint('⚠️ [SubmitReviewError] Error Message: $errMsg');
      debugPrint('----------------------------------------------------------------------');

      return SubmitReviewResponse(
        success: false,
        message: errMsg,
      );
    } catch (e) {
      debugPrint('--------------------- [SUBMIT REVIEW API ERROR] ---------------------');
      debugPrint('❌ [SubmitReviewError] Branch: $cleanBranchId');
      debugPrint('⚠️ [SubmitReviewError] Unexpected: $e');
      debugPrint('----------------------------------------------------------------------');

      return SubmitReviewResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  List<ReviewItemModel> getInitialReviews() {
    return [
      // To Review Items
      const ReviewItemModel(
        id: 'rev_to_1',
        serviceName: 'Manoda Auto Service',
        categoryKey: 'workshop',
        categoryName: 'Workshop',
        imagePath: AppImages.workshopManoda,
        serviceSpecs: 'Engine Repair • 12 May 2026',
        dateText: '12 May 2026',
        isVerified: true,
        isReviewed: false,
      ),
      const ReviewItemModel(
        id: 'rev_to_2',
        serviceName: 'Rohit Shankar',
        categoryKey: 'mechanic',
        categoryName: 'Mechanic',
        imagePath: AppImages.mechanic,
        serviceSpecs: 'Engine Repair • 12 May 2026',
        dateText: '12 May 2026',
        isVerified: true,
        isReviewed: false,
      ),

      // Reviewed Items matching Screenshot 2
      const ReviewItemModel(
        id: 'rev_done_1',
        serviceName: 'FastTow Services',
        categoryKey: 'towing',
        categoryName: 'Towing',
        imagePath: AppImages.towing,
        serviceSpecs: 'Car Towing • 12 May 2026',
        dateText: '12 May 2026',
        isVerified: true,
        isReviewed: true,
        userRating: 4.5,
        userComment: 'Very quick response and professional service. Helped me a lot!',
        reviewedDate: '12 May 2026',
      ),
      const ReviewItemModel(
        id: 'rev_done_2',
        serviceName: 'FastTow Services',
        categoryKey: 'towing',
        categoryName: 'Towing',
        imagePath: AppImages.towing,
        serviceSpecs: 'Car Towing • 12 May 2026',
        dateText: '12 May 2026',
        isVerified: true,
        isReviewed: true,
        userRating: 4.5,
        userComment: 'Very quick response and professional service. Helped me a lot!',
        reviewedDate: '12 May 2026',
      ),
      const ReviewItemModel(
        id: 'rev_done_3',
        serviceName: 'FastTow Services',
        categoryKey: 'towing',
        categoryName: 'Towing',
        imagePath: AppImages.towing,
        serviceSpecs: 'Car Towing • 12 May 2026',
        dateText: '12 May 2026',
        isVerified: true,
        isReviewed: true,
        userRating: 4.5,
        userComment: 'Very quick response and professional service. Helped me a lot!',
        reviewedDate: '12 May 2026',
      ),
    ];
  }
}
