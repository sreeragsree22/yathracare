import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';
import 'package:yathra_care/features/dashboard/data/repositories/vehicle_document_repository.dart';
import 'package:yathra_care/features/profile/data/models/user_model.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/vehicles/data/models/user_vehicle_model.dart';

void main() {
  group('CategoryDetailSectionsWidget Unit & Widget Tests', () {
    testWidgets('buildSupportedBrandsSection hides completely when list is empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                context,
                const [],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Supported Brands'), findsNothing);
      expect(find.byType(SizedBox), findsOneWidget);
    });

    testWidgets('buildSupportedBrandsSection renders dynamic brands correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildSupportedBrandsSection(
                context,
                const ['Maruti Suzuki', 'Hyundai', 'Tata'],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Supported Brands'), findsOneWidget);
      expect(find.text('Maruti Suzuki'), findsOneWidget);
      expect(find.text('Hyundai'), findsOneWidget);
      expect(find.text('Tata'), findsOneWidget);
    });

    testWidgets('buildWebsiteRow hides when website is null or empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildWebsiteRow(
                context,
                null,
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.language_rounded), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildWebsiteRow(
                context,
                '   ',
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.language_rounded), findsNothing);
    });

    testWidgets('buildWebsiteRow renders clickable website text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildWebsiteRow(
                context,
                'https://www.autocenter.com',
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.language_rounded), findsOneWidget);
      expect(find.text('https://www.autocenter.com'), findsOneWidget);
    });

    testWidgets('buildPaymentMethodsRow renders chips and hides when empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                context,
                const [],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Payment Methods'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                context,
                const ['UPI', 'Credit Card', 'Cash'],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Payment Methods'), findsOneWidget);
      expect(find.text('UPI'), findsOneWidget);
      expect(find.text('Credit Card'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
    });

    testWidgets('buildCategorySpecificSection formats key-value entries properly and excludes duplicates', (tester) async {
      final sampleData = {
        'service_bays': 4,
        'has_paint_booth': true,
        'warranty_months': '6 Months',
        'about': 'ignored internal field',
        'payment_methods': ['ignored'],
        'live_cctv_support': true,
        'cctv_available': 'Yes',
        'working_hours': '9:00 AM - 6:00 PM',
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CategoryDetailSectionsWidget.buildCategorySpecificSection(
                context,
                sampleData,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('Service Bays'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Has Paint Booth'), findsOneWidget);
      expect(find.text('Yes'), findsOneWidget);
      expect(find.text('Warranty Months'), findsOneWidget);
      expect(find.text('6 Months'), findsOneWidget);
      expect(find.text('About'), findsNothing);
      expect(find.text('Live Cctv Support'), findsNothing);
      expect(find.text('Cctv Available'), findsNothing);
      expect(find.text('Working Hours'), findsNothing);
    });
  });

  group('Listing Adapters & ETA Verification', () {
    test('CategoryBranchItemModel maps effectiveImage and etaText across adapters', () {
      final item = CategoryBranchItemModel.fromJson({
        'id': 'branch_123',
        'branch_id': 'branch_123',
        'name': 'Apex Auto Hub',
        'address': '123 Test Road, Kochi',
        'photo': 'https://relaxplzz.com/yatracare/storage/work/photo.jpg',
        'rating': 4.8,
        'reviews_count': 42,
        'distance': '3.2 km',
        'eta_text': '8 mins',
      });

      final workshop = item.toWorkshopModel();
      expect(workshop.imagePath, equals('https://relaxplzz.com/yatracare/storage/work/photo.jpg'));
      expect(workshop.etaText, equals('8 mins'));

      final doorstep = item.toDoorstepServiceModel();
      expect(doorstep.imagePath, equals('https://relaxplzz.com/yatracare/storage/work/photo.jpg'));
      expect(doorstep.etaText, equals('8 mins'));

      final towing = item.toTowingServiceModel();
      expect(towing.imagePath, equals('https://relaxplzz.com/yatracare/storage/work/photo.jpg'));
      expect(towing.distanceText, equals('3.2 km'));

      final ev = item.toEvChargingStationModel();
      expect(ev.imagePath, equals('https://relaxplzz.com/yatracare/storage/work/photo.jpg'));
      expect(ev.timeAway, equals('8 mins'));

      final fuel = item.toFuelStationModel();
      expect(fuel.imagePath, equals('https://relaxplzz.com/yatracare/storage/work/photo.jpg'));
      expect(fuel.etaText, equals('8 mins'));
    });
  });

  group('Vehicle Documents & User Model Fields', () {
    test('VehicleDocumentRepository does not return fabricated masking numbers', () {
      final repo = VehicleDocumentRepository();
      final docs = repo.getInitialDocumentsForVehicle('v_1');
      for (final doc in docs) {
        expect(doc.maskingNumber, isNot(contains('XXXX-XXXX-4812')));
        expect(doc.maskingNumber, isNot(contains('XXXX-XXXX-7124')));
        expect(doc.maskingNumber, isNot(contains('XXXX-XXXX-3321')));
      }
    });

    test('UserVehicleModel specsSummary includes fuel, variant, year, color', () {
      const vehicle = UserVehicleModel(
        id: '1',
        vehicleType: 'car',
        brand: 'Honda',
        model: 'City',
        variant: 'ZX',
        fuelType: 'Petrol',
        registrationNumber: 'KL-01-AB-1234',
        year: 2023,
        color: 'Pearl White',
      );
      expect(vehicle.specsSummary, equals('Petrol • ZX • 2023 • Pearl White'));
    });

    test('UserModel parses isEmailVerified and createdAt correctly', () {
      final json = {
        'id': 1,
        'name': 'John Doe',
        'email': 'john@example.com',
        'is_email_verified': true,
        'created_at': '2024-01-15T10:00:00Z',
      };
      final user = UserModel.fromJson(json);
      expect(user.isEmailVerified, isTrue);
      expect(user.createdAt, equals('2024-01-15T10:00:00Z'));
    });

    test('TowingServiceModel parses and retains etaText correctly', () {
      final json = {
        'branch_id': 'branch_tow_1',
        'branch_name': 'Super Towing',
        'address': 'Kochi Bypass',
        'rating': 4.7,
        'review_count': 32,
        'eta_text': '15 mins away',
        'distance_text': '3.2 km',
        'phone': '9876543210',
      };
      final item = CategoryBranchItemModel.fromJson(json);
      final towing = item.toTowingServiceModel();
      expect(towing.etaText, equals('15 mins away'));
      expect(towing.distanceText, equals('3.2 km'));
      expect(towing.id, equals('branch_tow_1'));
    });

    test('BranchContactModel parses website correctly', () {
      final json = {
        'phone': '9876543210',
        'whatsapp': '9876543210',
        'email': 'contact@branch.com',
        'website': 'https://branch.com',
      };
      final contact = BranchContactModel.fromJson(json);
      expect(contact.website, equals('https://branch.com'));
      expect(contact.email, equals('contact@branch.com'));
    });

    test('BranchDetailsData parses staff members from API correctly without hardcoding', () {
      final jsonWithStaff = {
        'id': 'branch_ws_1',
        'branch_id': 'branch_ws_1',
        'name': 'Speedy Auto Workshop',
        'staff_count': 8,
      };
      final data = BranchDetailsData.fromJson(jsonWithStaff);
      expect(data.staffMembers, equals('8 Staff'));

      final jsonWithCategoryStaff = {
        'id': 'branch_ws_2',
        'branch_id': 'branch_ws_2',
        'name': 'Speedy Auto Workshop 2',
        'category_specific_data': {
          'mechanics_count': '12 Mechanics',
        },
      };
      final data2 = BranchDetailsData.fromJson(jsonWithCategoryStaff);
      expect(data2.staffMembers, equals('12 Mechanics'));

      final jsonWithNoOfStaff = {
        'id': 'branch_ws_3',
        'branch_id': 'branch_ws_3',
        'name': 'Speedy Auto Workshop 3',
        'no_of_staff': 6,
      };
      final data3 = BranchDetailsData.fromJson(jsonWithNoOfStaff);
      expect(data3.staffMembers, equals('6 Staff'));
    });
  });
}
