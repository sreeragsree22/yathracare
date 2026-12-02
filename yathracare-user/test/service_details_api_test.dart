import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/ambulance/presentation/screens/ambulance_details_screen.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/services_repository.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';
import 'package:yathra_care/features/tyre_replacement/presentation/screens/tyre_replacement_details_screen.dart';
import 'package:yathra_care/features/workshops/presentation/screens/customer_reviews_screen.dart';

void main() {
  const sampleWorkshopDetailsJson = {
    "success": true,
    "message": "Workshop details retrieved successfully",
    "data": {
      "id": "branch_1793776544_352",
      "branch_id": "branch_1793776544_352",
      "provider_id": "prov_98124",
      "category_id": "workshop",
      "name": "City Auto Garage",
      "legal_name": "City Auto Garage Pvt Ltd",
      "thumbnail_url": "https://relaxplzz.com/yatracare/uploads/branches/thumb_352.jpg",
      "photos": [
        "https://relaxplzz.com/yatracare/uploads/branches/photo1.jpg",
        "https://relaxplzz.com/yatracare/uploads/branches/photo2.jpg"
      ],
      "location": {
        "address": "45 MG Road, Near Metro Pillar 112",
        "landmark": "Opposite Town Hall",
        "city": "Ernakulam",
        "state": "Kerala",
        "pincode": "682016",
        "latitude": 10.108420,
        "longitude": 76.356210,
        "distance_km": 2.4,
        "distance_text": "2.4 km away",
        "eta_minutes": 8,
        "eta_text": "8 mins away"
      },
      "contact": {
        "phone": "+91 9847123456",
        "whatsapp": "+91 9847123456",
        "email": "cityauto@example.com",
        "website": "https://cityautogarage.com"
      },
      "timings": {
        "is_open_now": true,
        "working_days_text": "Mon - Sat",
        "working_hours_text": "08:30 AM - 08:00 PM",
        "is_24x7": false
      },
      "rating_summary": {
        "average_rating": 4.8,
        "review_count": 0,
        "distribution": {
          "five_star": 0,
          "four_star": 0,
          "three_star": 0,
          "two_star": 0,
          "one_star": 0
        }
      },
      "verification": {
        "is_verified": true,
        "badge_text": "Verified Partner"
      },
      "about": "Premier automotive workshop offering full diagnostics, engine repair, and body detailing.",
      "experience_years": 12,
      "customers_served": "15,000+",
      "payment_methods": ["UPI", "Credit Card", "Cash", "Net Banking"],
      "services_offered": [
        {
          "id": "srv_1",
          "name": "General Service",
          "icon": "https://relaxplzz.com/yatracare/icons/services/general.png"
        },
        {
          "id": "srv_2",
          "name": "Brake Inspection",
          "icon": "https://relaxplzz.com/yatracare/icons/services/brake.png"
        }
      ],
      "supported_vehicles": ["Hatchback", "Sedan", "SUV", "Luxury"],
      "supported_brands": ["Maruti Suzuki", "Hyundai", "Tata", "Toyota"],
      "category_specific_data": {
        "bays_count": 6,
        "has_paint_booth": true,
        "service_warranty_months": 6
      },
      "reviews_preview": {
        "total_reviews": 0,
        "recent_reviews": [
          {
            "id": "default_rev_1",
            "user_name": "Customer",
            "rating": 5,
            "date_text": "Recently",
            "comment": "Default placeholder text from backend"
          }
        ]
      }
    }
  };

  const sampleFuelDetailsJson = {
    "success": true,
    "message": "Fuel details retrieved successfully",
    "data": {
      "id": "fuel_branch_882",
      "branch_id": "fuel_branch_882",
      "provider_id": "prov_fuel_01",
      "category_id": "fuel",
      "name": "IndianOil Smart Fuel Point",
      "legal_name": "Smart Fuel Station LLP",
      "thumbnail_url": null,
      "photos": [],
      "location": {
        "address": "NH 66, Aluva Bypass",
        "landmark": "Near Metro Station",
        "city": "Aluva",
        "state": "Kerala",
        "pincode": "683101",
        "latitude": 10.1123,
        "longitude": 76.3512,
        "distance_km": 1.2,
        "distance_text": "1.2 km away",
        "eta_minutes": 4,
        "eta_text": "4 mins away"
      },
      "contact": {
        "phone": "+91 9447112233",
        "whatsapp": "+91 9447112233"
      },
      "timings": {
        "is_open_now": true,
        "working_days_text": "All Days",
        "working_hours_text": "Open 24 Hours",
        "is_24x7": true
      },
      "rating_summary": {
        "average_rating": 4.9,
        "review_count": 8,
        "distribution": {
          "five_star": 90,
          "four_star": 10,
          "three_star": 0,
          "two_star": 0,
          "one_star": 0
        }
      },
      "verification": {
        "is_verified": true,
        "badge_text": "Verified Station"
      },
      "about": "24/7 smart fueling station with nitrogen air and digital payments.",
      "experience_years": 8,
      "customers_served": "50,000+",
      "payment_methods": ["UPI", "Card", "Cash"],
      "services_offered": [],
      "supported_vehicles": ["Bike", "Car", "Heavy Vehicle"],
      "supported_brands": [],
      "category_specific_data": {
        "fuel_types": ["Petrol", "Diesel", "CNG", "XP95"],
        "has_nitrogen_air": true
      },
      "reviews_preview": {
        "total_reviews": 8,
        "recent_reviews": [
          {
            "id": 101,
            "user_name": "Siddharth Verma",
            "rating": 5,
            "date_text": "Yesterday",
            "comment": "Quick fueling and clean restrooms!"
          }
        ]
      }
    }
  };

  const sampleTyreRepairDetailsJson = {
    "success": true,
    "message": "Tyre Repair details retrieved successfully",
    "data": {
      "id": "branch_1792733032_518",
      "branch_id": "branch_1792733032_518",
      "provider_id": 30,
      "category_id": "tyre_repair",
      "name": "Aluva Highway Sub-Branch",
      "legal_name": "Antigravity Express Workshop - Aluva",
      "thumbnail_url": null,
      "photos": [],
      "location": {
        "address": "NH-544 Bypass Road, Near Metro Terminal, Aluva",
        "landmark": "Adjacent to IOCL Fuel Station",
        "latitude": 10.10842,
        "longitude": 76.35621,
        "distance_km": null,
        "distance_text": "Nearby",
        "eta_text": "15-20 mins"
      },
      "contact": {
        "phone": "9447123456",
        "whatsapp": "9447123456",
        "email": "aluva.workshop@antigravitycare.com"
      },
      "timings": {
        "working_days": "Mon-Sun",
        "working_hours": "24 Hours",
        "is_open_now": true,
        "closes_at_text": "Open Today"
      },
      "rating_summary": {
        "average_rating": 0.0,
        "review_count": 0,
        "distribution": {
          "five_star": 0,
          "four_star": 0,
          "three_star": 0,
          "two_star": 0,
          "one_star": 0
        }
      },
      "verification": {
        "is_verified": false,
        "status": "ACTIVE"
      },
      "about": "Description about Tyre Repair services",
      "experience_years": 5,
      "customers_served": 250,
      "payment_methods": ["Cash", "UPI", "Cards"],
      "services_offered": [
        {
          "id": "29",
          "name": "On-site Tyre Repair",
          "icon_url": "https://relaxplzz.com/yatracare/icons/services/tyre.svg"
        },
        {
          "id": "30",
          "name": "Nitrogen Air",
          "icon_url": "https://relaxplzz.com/yatracare/icons/services/services.svg"
        }
      ],
      "supported_vehicles": ["Two Wheeler", "Four Wheeler"],
      "supported_brands": ["Maruti Suzuki", "Hyundai", "Tata Motors", "Honda", "Toyota"],
      "category_specific_data": {
        "service_radius": "10km",
        "about": "Description about Tyre Repair services",
        "years_of_experience": 5,
        "languages_known": ["Malayalam", "English", "Hindi"],
        "supported_tyre_brands": ["MRF", "CEAT", "Apollo"],
        "jobs_completed": 1000
      },
      "reviews_preview": {
        "average_rating": 0.0,
        "total_reviews": 0,
        "distribution": {
          "five_star": 0,
          "four_star": 0,
          "three_star": 0,
          "two_star": 0,
          "one_star": 0
        },
        "recent_reviews": []
      }
    }
  };

  group('Comprehensive Branch Details Model Parsing Tests', () {
    test('parses Workshop branch profile correctly with all fields and null-safety', () {
      final response = BranchDetailsResponse.fromJson(sampleWorkshopDetailsJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Workshop details retrieved successfully'));
      expect(response.data, isNotNull);

      final branch = response.data!;
      expect(branch.id, equals('branch_1793776544_352'));
      expect(branch.branchId, equals('branch_1793776544_352'));
      expect(branch.providerId, equals('prov_98124'));
      expect(branch.categoryId, equals('workshop'));
      expect(branch.name, equals('City Auto Garage'));
      expect(branch.legalName, equals('City Auto Garage Pvt Ltd'));
      expect(branch.thumbnailUrl, contains('thumb_352.jpg'));
      expect(branch.photos.length, equals(2));

      // Location
      expect(branch.location.address, contains('45 MG Road'));
      expect(branch.location.landmark, equals('Opposite Town Hall'));
      expect(branch.location.fullAddress, contains('Opposite Town Hall'));
      expect(branch.location.distanceText, equals('2.4 km away'));
      expect(branch.location.etaText, equals('8 mins away'));

      // Contact
      expect(branch.contact.phone, equals('+91 9847123456'));
      expect(branch.contact.whatsapp, equals('+91 9847123456'));
      expect(branch.contact.email, equals('cityauto@example.com'));

      // Timings
      expect(branch.timings.isOpenNow, isTrue);
      expect(branch.timings.workingDaysText, equals('Mon - Sat'));
      expect(branch.timings.workingHoursText, equals('08:30 AM - 08:00 PM'));
      expect(branch.timings.is24x7, isFalse);

      // Rating summary
      expect(branch.ratingSummary.averageRating, equals(4.8));
      expect(branch.ratingSummary.reviewCount, equals(0));

      // Verification & About
      expect(branch.verification.isVerified, isTrue);
      expect(branch.verification.badgeText, equals('Verified Partner'));
      expect(branch.about, contains('Premier automotive workshop'));
      expect(branch.experienceYears, equals(12));
      expect(branch.customersServed, equals('15,000+'));
      expect(branch.paymentMethods, contains('UPI'));

      // Services & Vehicles
      expect(branch.servicesOffered.length, equals(2));
      expect(branch.servicesOffered.first.name, equals('General Service'));
      expect(branch.supportedVehicles, contains('Sedan'));
      expect(branch.supportedBrands, contains('Tata'));
      expect(branch.categorySpecificData['bays_count'], equals(6));

      // CRITICAL RULE: total_reviews == 0 MUST filter out default_rev_1!
      expect(branch.reviewsPreview.totalReviews, equals(0));
      expect(branch.reviewsPreview.hasActualReviews, isFalse);
      expect(branch.reviewsPreview.actualReviews, isEmpty);
      expect(branch.hasActualReviews, isFalse);
      expect(branch.actualRecentReview, isNull);
    });

    test('parses Fuel Station branch profile with genuine customer reviews', () {
      final response = BranchDetailsResponse.fromJson(sampleFuelDetailsJson);

      expect(response.success, isTrue);
      expect(response.data, isNotNull);

      final branch = response.data!;
      expect(branch.categoryId, equals('fuel'));
      expect(branch.name, equals('IndianOil Smart Fuel Point'));
      expect(branch.timings.is24x7, isTrue);
      expect(branch.ratingSummary.averageRating, equals(4.9));
      expect(branch.ratingSummary.reviewCount, equals(8));
      expect(branch.ratingSummary.distribution.fiveStar, equals(90));

      // Has genuine reviews
      expect(branch.reviewsPreview.totalReviews, equals(8));
      expect(branch.reviewsPreview.hasActualReviews, isTrue);
      expect(branch.reviewsPreview.actualReviews.length, equals(1));
      expect(branch.actualRecentReview, isNotNull);
      expect(branch.actualRecentReview!.userName, equals('Siddharth Verma'));
      expect(branch.actualRecentReview!.comment, contains('clean restrooms'));
      expect(branch.categorySpecificData['has_nitrogen_air'], isTrue);
    });
  });

  group('ServicesRepository Branch Details API Tests', () {
    test('fetchBranchDetails sends GET with optional latitude and longitude query params', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.method, equals('GET'));
            expect(
              options.path,
              contains('/user/services/workshop/details/branch_1793776544_352'),
            );
            expect(options.queryParameters['latitude'], equals(10.108420));
            expect(options.queryParameters['longitude'], equals(76.356210));

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleWorkshopDetailsJson,
              ),
            );
          },
        ),
      );

      final dioClient = DioClient.withDio(dio);
      final repo = ServicesRepository(dioClient: dioClient);

      final result = await repo.fetchBranchDetails(
        categorySlug: 'workshop',
        branchId: 'branch_1793776544_352',
        latitude: 10.108420,
        longitude: 76.356210,
      );

      expect(result.success, isTrue);
      expect(result.data?.id, equals('branch_1793776544_352'));
      expect(result.data?.name, equals('City Auto Garage'));
      expect(result.data?.hasActualReviews, isFalse);
    });

    test('fetchBranchDetails works without location query params', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.queryParameters.containsKey('latitude'), isFalse);
            expect(options.queryParameters.containsKey('longitude'), isFalse);

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleFuelDetailsJson,
              ),
            );
          },
        ),
      );

      final dioClient = DioClient.withDio(dio);
      final repo = ServicesRepository(dioClient: dioClient);

      final result = await repo.fetchBranchDetails(
        categorySlug: 'fuel',
        branchId: 'fuel_branch_882',
      );

      expect(result.success, isTrue);
      expect(result.data?.name, equals('IndianOil Smart Fuel Point'));
      expect(result.data?.hasActualReviews, isTrue);
    });
  });

  group('BranchDetailReviewPreviewWidget UI Tests', () {
    testWidgets('displays "No customer reviews yet." and NOT fake Alex Thomas when total_reviews == 0', (tester) async {
      final branch = BranchDetailsResponse.fromJson(sampleWorkshopDetailsJson).data!;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BranchDetailReviewPreviewWidget(
              branchId: branch.id,
              branchName: branch.displayName,
              categorySlug: 'workshop',
              averageRating: branch.ratingSummary.averageRating,
              totalReviews: branch.ratingSummary.reviewCount,
              distribution: branch.ratingSummary.distribution,
              reviewsPreview: branch.reviewsPreview,
            ),
          ),
        ),
      );

      // Verify header title and review count
      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.textContaining('(0 Reviews)'), findsOneWidget);

      // Verify empty review preview placeholder is shown
      expect(find.text('No customer reviews yet.'), findsOneWidget);

      // CRITICAL: Must NEVER show fake review placeholders like "Alex Thomas" or "default_rev_1"
      expect(find.text('Alex Thomas'), findsNothing);
      expect(find.text('default_rev_1'), findsNothing);
      expect(find.text('Default placeholder text from backend'), findsNothing);
    });

    testWidgets('displays actual genuine review when total_reviews > 0', (tester) async {
      final branch = BranchDetailsResponse.fromJson(sampleFuelDetailsJson).data!;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BranchDetailReviewPreviewWidget(
              branchId: branch.id,
              branchName: branch.displayName,
              categorySlug: 'fuel',
              averageRating: branch.ratingSummary.averageRating,
              totalReviews: branch.ratingSummary.reviewCount,
              distribution: branch.ratingSummary.distribution,
              reviewsPreview: branch.reviewsPreview,
            ),
          ),
        ),
      );

      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.textContaining('(8 Reviews)'), findsOneWidget);

      // Real review is rendered
      expect(find.text('Siddharth Verma'), findsOneWidget);
      expect(find.text('Quick fueling and clean restrooms!'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);

      // Fake review is not rendered
      expect(find.text('Alex Thomas'), findsNothing);
      expect(find.text('No customer reviews yet.'), findsNothing);
    });

    testWidgets('clicking View More navigates to CustomerReviewsScreen with proper branch and category params', (tester) async {
      final branch = BranchDetailsResponse.fromJson(sampleWorkshopDetailsJson).data!;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: BranchDetailReviewPreviewWidget(
                branchId: branch.id,
                branchName: branch.displayName,
                categorySlug: 'workshop',
                averageRating: branch.ratingSummary.averageRating,
                totalReviews: branch.ratingSummary.reviewCount,
                distribution: branch.ratingSummary.distribution,
                reviewsPreview: branch.reviewsPreview,
              ),
            ),
          ),
        ),
      );

      final viewMoreFinder = find.text('View More');
      expect(viewMoreFinder, findsOneWidget);

      await tester.tap(viewMoreFinder);
      await tester.pumpAndSettle();

      // CustomerReviewsScreen is opened
      expect(find.byType(CustomerReviewsScreen), findsOneWidget);
    });
  });

  group('17 Branch Categories Exhaustive Verification', () {
    const all17Categories = [
      'workshop',
      'fuel',
      'taxi_service',
      'doorstep_service',
      'towing',
      'service_station',
      'ev_charging',
      'vehicle_detailing',
      'pollution_check',
      'market_place',
      'vehicle_scrap',
      'ambulance',
      'rental',
      'tyre_repair',
      'vehicle_care',
      'parking',
      'accessories',
    ];

    test('all 17 categories are defined and distinct', () {
      expect(all17Categories.length, equals(17));
      expect(all17Categories.toSet().length, equals(17));
    });

    for (final slug in all17Categories) {
      test('category "$slug" sends GET to /user/services/$slug/details/{branchId} with GPS coords', () async {
        final dio = Dio();
        final testBranchId = 'branch_${slug}_test_99';
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              expect(options.method, equals('GET'));
              expect(options.path, contains('/user/services/$slug/details/$testBranchId'));
              expect(options.queryParameters['latitude'], equals(10.108420));
              expect(options.queryParameters['longitude'], equals(76.356210));

              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    "success": true,
                    "message": "$slug details retrieved successfully",
                    "data": {
                      "id": testBranchId,
                      "branch_id": testBranchId,
                      "category_id": slug,
                      "name": "Verified $slug Branch",
                      "location": {
                        "address": "Test Street",
                        "distance_km": 3.2,
                        "distance_text": "3.2 km away",
                        "eta_minutes": 10,
                        "eta_text": "10 mins away",
                      },
                      "rating_summary": {
                        "average_rating": 4.7,
                        "review_count": 0,
                      },
                      "reviews_preview": {
                        "total_reviews": 0,
                        "recent_reviews": [
                          {
                            "id": "default_rev_1",
                            "user_name": "Customer",
                            "rating": 5,
                            "date_text": "Recently",
                            "comment": "Default placeholder text from backend",
                          }
                        ],
                      },
                    },
                  },
                ),
              );
            },
          ),
        );

        final repo = ServicesRepository(dioClient: DioClient.withDio(dio));
        final result = await repo.fetchBranchDetails(
          categorySlug: slug,
          branchId: testBranchId,
          latitude: 10.108420,
          longitude: 76.356210,
        );

        expect(result.success, isTrue);
        expect(result.data, isNotNull);
        expect(result.data!.categoryId, equals(slug));
        expect(result.data!.branchId, equals(testBranchId));
        expect(result.data!.hasActualReviews, isFalse);
        expect(result.data!.reviewsPreview.actualReviews, isEmpty);
      });
    }

    testWidgets('AmbulanceDetailsScreen displays mock hero image and no fake reviews when total_reviews == 0', (tester) async {
      const mockAmbulance = AmbulanceServiceModel(
        id: 'amb_branch_101',
        name: 'City Cardiac Ambulance',
        imagePath: 'assets/images/ambulance.png',
        rating: 4.8,
        reviewCount: 0,
        distanceText: '1.5 km away',
        locationText: 'Aluva Metro',
        phoneNumber: '+91 9898989898',
        servicesOffered: ['ICU', 'Oxygen', '24/7'],
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AmbulanceDetailsScreen(service: mockAmbulance),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Test AMBULANCE Branch'), findsOneWidget);
      expect(find.text('No customer reviews yet.'), findsOneWidget);
      expect(find.text('Alex Thomas'), findsNothing);
      expect(find.text('default_rev_1'), findsNothing);
    });
  });

  group('Tyre Repair Verified Branch branch_1792733032_518 Full Integration Tests', () {
    test('parses branch_1792733032_518 exact API values with all specific fields', () {
      final response = BranchDetailsResponse.fromJson(sampleTyreRepairDetailsJson);

      expect(response.success, isTrue);
      expect(response.data, isNotNull);
      final branch = response.data!;

      expect(branch.id, equals('branch_1792733032_518'));
      expect(branch.name, equals('Aluva Highway Sub-Branch'));
      expect(branch.experienceYears, equals(5));
      expect(branch.experienceText, equals('5 years'));
      expect(branch.customersServed, equals('250'));
      expect(branch.jobsCompleted, equals('1,000'));
      expect(branch.timings.workingDays, equals('Mon-Sun'));
      expect(branch.timings.workingHours, equals('24 Hours'));
      expect(branch.timings.isOpenNow, isTrue);
      expect(branch.timings.closesAtText, equals('Open Today'));
      expect(branch.serviceRadius, equals('10km'));
      expect(branch.languagesKnown, equals('Malayalam, English, Hindi'));
      expect(branch.supportedTyreBrands, equals(['MRF', 'CEAT', 'Apollo']));
      expect(branch.supportedVehicles, equals(['Two Wheeler', 'Four Wheeler']));
      expect(branch.supportedBrands, equals(['Maruti Suzuki', 'Hyundai', 'Tata Motors', 'Honda', 'Toyota']));
      expect(branch.servicesOffered.map((s) => s.name).toList(), equals(['On-site Tyre Repair', 'Nitrogen Air']));
      expect(branch.paymentMethods, equals(['Cash', 'UPI', 'Cards']));
      expect(branch.ratingSummary.averageRating, equals(0.0));
      expect(branch.ratingSummary.reviewCount, equals(0));
      expect(branch.verification.isVerified, isFalse);
    });

    testWidgets('TyreReplacementDetailsScreen renders all API fields and respects display rules', (tester) async {
      final branchDetails = BranchDetailsResponse.fromJson(sampleTyreRepairDetailsJson);

      const mockService = TyreServiceModel(
        id: 'branch_1792733032_518',
        name: 'Initial Name',
        logoPath: 'assets/images/tyre.png',
        imagePath: 'assets/images/tyre.png',
        rating: 4.5,
        reviewCount: 12,
        distanceText: '2.5 km',
        locationText: 'Old Location',
        phoneNumber: '+91 9999999999',
        servicesOffered: ['Old Tyre Service'],
        openingHours: '08:00 AM - 08:00 PM',
        priceStartsFrom: 199.0,
        experience: '2 years',
        jobsCompleted: '50',
        workArea: 'Aluva',
        languages: 'Malayalam',
        aboutText: 'Initial description',
        isOpen: false,
        isVerified: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'tyre_repair', branchId: 'branch_1792733032_518'),
            ).overrideWith((ref) => Future.value(branchDetails)),
          ],
          child: const MaterialApp(
            home: TyreReplacementDetailsScreen(service: mockService),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Title
      expect(find.text('Aluva Highway Sub-Branch'), findsOneWidget);

      // Open status (Open badge, NOT Available, NOT Closed)
      expect(find.text('Open'), findsOneWidget);

      // Experience & Specifications
      expect(find.text('5 years'), findsWidgets);
      expect(find.text('250 Customers'), findsWidgets);
      expect(find.text('1,000 Jobs'), findsWidgets);
      expect(find.text('Mon-Sun'), findsWidgets);
      expect(find.text('24 Hours'), findsWidgets);
      expect(find.text('10km'), findsWidgets);
      expect(find.text('Malayalam, English, Hindi'), findsWidgets);

      // Services Offered
      expect(find.text('On-site Tyre Repair'), findsOneWidget);
      expect(find.text('Nitrogen Air'), findsOneWidget);

      // Supported Vehicles
      expect(find.text('Supported Vehicles'), findsOneWidget);
      expect(find.text('Two Wheeler'), findsOneWidget);
      expect(find.text('Four Wheeler'), findsOneWidget);

      // Supported Brands (Vehicle)
      expect(find.text('Supported Vehicle Brands'), findsOneWidget);
      expect(find.text('Maruti Suzuki'), findsOneWidget);
      expect(find.text('Hyundai'), findsOneWidget);
      expect(find.text('Tata Motors'), findsOneWidget);

      // Supported Tyre Brands
      expect(find.text('Supported Tyre Brands'), findsOneWidget);
      expect(find.text('MRF'), findsOneWidget);
      expect(find.text('CEAT'), findsOneWidget);
      expect(find.text('Apollo'), findsOneWidget);

      // Payment Methods
      expect(find.text('Payment Methods'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('UPI'), findsOneWidget);
      expect(find.text('Cards'), findsOneWidget);

      // General Details Section heading rule
      expect(find.text('Category Details'), findsNothing);

      // is_verified is false -> Verified badge must be hidden
      expect(find.text('Verified'), findsNothing);

      // Hardcoded dummy workers must be removed
      expect(find.text('10+ Workers'), findsNothing);
    });
  });
}
