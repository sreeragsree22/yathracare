import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';

void main() {
  group('Brand-Based Service Centre Filtering API Contract Tests', () {
    const sampleBrandResponseJson = {
      "success": true,
      "data": {
        "brand": {
          "id": null,
          "name": "Maruti Suzuki",
          "slug": "maruti-suzuki",
          "logo_url": "https://relaxplzz.com/yatracare/superadmin_assets/img/logo-small.png"
        },
        "service_centres": [
          {
            "branch_id": "branch_1792732033_391",
            "name": "Aluva Highway Sub-Branch",
            "provider_name": "Antigravity Express Workshop - Aluva",
            "category_id": "workshop",
            "is_authorized": false,
            "photo_url": null,
            "address": "NH-544 Bypass Road, Near Metro Terminal, Aluva",
            "landmark": "Adjacent to IOCL Fuel Station",
            "contact_number": "9447123456",
            "latitude": 10.10842,
            "longitude": 76.35621,
            "distance_km": null,
            "distance_text": null,
            "rating": 0,
            "review_count": 0,
            "working_days": "Mon-Sun",
            "working_hours": "24 Hours",
            "is_open": true,
            "supported_brands": ["Maruti Suzuki", "Hyundai", "Tata Motors"],
            "enabled_categories": ["workshop", "towing", "tyre_repair"]
          }
        ],
        "pagination": {
          "current_page": 1,
          "per_page": 15,
          "total": 12,
          "last_page": 1
        }
      }
    };

    test('Parses BrandServiceCentresResponse correctly according to specification', () {
      final parsed = BrandServiceCentresResponse.fromJson(sampleBrandResponseJson);

      expect(parsed.success, isTrue);
      expect(parsed.brand, isNotNull);
      expect(parsed.brand!.name, equals('Maruti Suzuki'));
      expect(parsed.brand!.slug, equals('maruti-suzuki'));
      expect(parsed.brand!.id, isNull);
      expect(parsed.brand!.logoUrl, equals('https://relaxplzz.com/yatracare/superadmin_assets/img/logo-small.png'));

      expect(parsed.serviceCentres.length, equals(1));
      final centre = parsed.serviceCentres.first;
      expect(centre.branchId, equals('branch_1792732033_391'));
      expect(centre.name, equals('Aluva Highway Sub-Branch'));
      expect(centre.providerName, equals('Antigravity Express Workshop - Aluva'));
      expect(centre.categoryId, equals('workshop'));
      expect(centre.isAuthorized, isFalse);
      expect(centre.photoUrl, isNull);
      expect(centre.address, equals('NH-544 Bypass Road, Near Metro Terminal, Aluva'));
      expect(centre.landmark, equals('Adjacent to IOCL Fuel Station'));
      expect(centre.contactNumber, equals('9447123456'));
      expect(centre.latitude, equals(10.10842));
      expect(centre.longitude, equals(76.35621));
      expect(centre.distanceKm, isNull);
      expect(centre.distanceText, isNull);
      expect(centre.rating, equals(0.0));
      expect(centre.reviewCount, equals(0));
      expect(centre.workingDays, equals('Mon-Sun'));
      expect(centre.workingHours, equals('24 Hours'));
      expect(centre.isOpen, isTrue);
      expect(centre.supportedBrands, equals(['Maruti Suzuki', 'Hyundai', 'Tata Motors']));
      expect(centre.enabledCategories, equals(['workshop', 'towing', 'tyre_repair']));

      expect(parsed.pagination.currentPage, equals(1));
      expect(parsed.pagination.perPage, equals(15));
      expect(parsed.pagination.total, equals(12));
      expect(parsed.pagination.lastPage, equals(1));
      expect(parsed.pagination.hasMore, isFalse);

      final workshop = centre.toWorkshopModel();
      expect(workshop.id, equals('branch_1792732033_391'));
      expect(workshop.name, equals('Aluva Highway Sub-Branch'));
      expect(workshop.phoneNumber, equals('9447123456'));
    });

    test('Parses BrandInfoModel from /api/user/brands with auto-slug generation', () {
      final brandJson = {
        "id": 1,
        "name": "Maruti Suzuki",
        "logo_url": "https://relaxplzz.com/yatracare/storage/brands/maruti.png",
        "vehicle_category": "car"
      };

      final brand = BrandInfoModel.fromJson(brandJson);
      expect(brand.id, equals(1));
      expect(brand.name, equals('Maruti Suzuki'));
      expect(brand.slug, equals('maruti-suzuki'));
      expect(brand.logoUrl, equals('https://relaxplzz.com/yatracare/storage/brands/maruti.png'));
      expect(brand.vehicleCategory, equals('car'));
    });

    test('Parses BrandServiceCentreItem services_offered and effectiveServices', () {
      final centreJson = {
        "branch_id": "branch_101",
        "name": "Kochi City Service Centre",
        "category_id": "workshop",
        "address": "MG Road, Kochi",
        "services_offered": ["General Service", "Engine Diagnostics", "AC Repair"],
        "enabled_categories": ["workshop", "towing"],
        "is_open": true,
      };

      final centre = BrandServiceCentreItem.fromJson(centreJson);
      expect(centre.servicesOffered, equals(["General Service", "Engine Diagnostics", "AC Repair"]));
      expect(centre.effectiveServices, equals(["General Service", "Engine Diagnostics", "AC Repair"]));

      final model = centre.toWorkshopModel();
      expect(model.servicesOffered, contains("General Service"));
    });

    test('ApiEndpoints.brandServiceCentres and userBrands generate expected endpoints', () {
      expect(
        ApiEndpoints.brandServiceCentres('maruti-suzuki'),
        equals('/user/brands/maruti-suzuki/service-centres'),
      );
      expect(
        ApiEndpoints.userBrands,
        equals('/user/brands'),
      );
    });
  });

  group('User-Level Reviews API Contract Tests', () {
    const sampleUserReviewsJson = {
      "success": true,
      "message": "User reviews and pending reviews retrieved successfully",
      "data": {
        "reviewed": [
          {
            "review_id": 14,
            "branch_id": "branch_1793427767_894",
            "branch_name": "Branch 2 - Kochi",
            "category_slug": "workshop",
            "booking_reference": "YC-BK-88219",
            "rating": 5,
            "review_text": "Excellent and prompt engine diagnostics service!",
            "reply": "Thank you for trusting YathraCare!",
            "created_at": "2026-11-18T10:15:30+05:30"
          }
        ],
        "to_review": [
          {
            "booking_id": 101,
            "booking_number": "YC-BK-88219",
            "branch_id": "branch_1792730136_616",
            "branch_name": "Apex Auto Care & Garage - Ernakulam",
            "category_slug": "workshop",
            "service_name": "Full Engine Diagnostics & Periodic Service",
            "vehicle_details": "Hyundai Creta (KL 07 CD 4589)",
            "completed_at": "2026-11-15T10:03:16+05:30",
            "total_amount": 4500.00
          }
        ]
      }
    };

    test('Parses UserReviewsResponse with reviewed and to_review lists', () {
      final parsed = UserReviewsResponse.fromJson(sampleUserReviewsJson);

      expect(parsed.success, isTrue);
      expect(parsed.reviewed.length, equals(1));
      expect(parsed.toReview.length, equals(1));

      final reviewed = parsed.reviewed.first;
      expect(reviewed.reviewId, equals(14));
      expect(reviewed.branchId, equals('branch_1793427767_894'));
      expect(reviewed.branchName, equals('Branch 2 - Kochi'));
      expect(reviewed.categorySlug, equals('workshop'));
      expect(reviewed.bookingReference, equals('YC-BK-88219'));
      expect(reviewed.rating, equals(5.0));
      expect(reviewed.reviewText, equals('Excellent and prompt engine diagnostics service!'));
      expect(reviewed.reply, equals('Thank you for trusting YathraCare!'));
      expect(reviewed.createdAt, isNotNull);
      expect(reviewed.formattedDate, equals('18 Nov 2026'));

      final toReview = parsed.toReview.first;
      expect(toReview.bookingId, equals(101));
      expect(toReview.bookingNumber, equals('YC-BK-88219'));
      expect(toReview.branchId, equals('branch_1792730136_616'));
      expect(toReview.branchName, equals('Apex Auto Care & Garage - Ernakulam'));
      expect(toReview.categorySlug, equals('workshop'));
      expect(toReview.serviceName, equals('Full Engine Diagnostics & Periodic Service'));
      expect(toReview.vehicleDetails, equals('Hyundai Creta (KL 07 CD 4589)'));
      expect(toReview.totalAmount, equals(4500.00));
      expect(toReview.completedAt, isNotNull);
      expect(toReview.formattedDate, equals('15 Nov 2026'));
    });

    test('ApiEndpoints.userReviews matches specification', () {
      expect(ApiEndpoints.userReviews, equals('/user/reviews'));
    });
  });
}
