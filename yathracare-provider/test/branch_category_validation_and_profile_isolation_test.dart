import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/data/models/accessories_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/marketplace_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/towing_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/vehicle_scrap_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/workshop_business_details_model.dart';

void main() {
  group('Backend Branch-Level Category Validation Tests', () {
    test('AccessoriesBusinessDetailsModel correctly parses is_enabled: false and is_configured: false', () {
      final json = {
        'success': true,
        'message': 'Accessories is not enabled for this branch.',
        'data': {
          'id': null,
          'provider_id': 32,
          'branch_id': 'branch_1794208994_636',
          'is_enabled': false,
          'is_configured': false,
          'business_name': '',
          'owner_name': '',
          'working_days': 'Mon-Sat',
          'working_hours': '09:00 - 18:00',
          'contact_number': '1234567890',
          'whatsapp_number': '1234567890',
          'email': '',
          'branch': {
            'id': 'branch_1794208994_636',
            'name': 'Branch 2',
            'address': '123, MG Road, Kochi, Kerala- 682016tttrry2hh',
            'landmark': 'ttttrry2hh',
            'latitude': null,
            'longitude': null,
            'contact_number': '1234567890',
            'whatsapp_number': '1234567890',
            'working_days': 'Mon-Sat',
            'working_hours': '09:00 AM - 06:00 PM',
            'is_primary': false,
            'enabled_service_category_ids': ['vehicle_care'],
            'is_document_verified': false,
            'status': 'ACTIVE',
            'created_at': '2026-11-09T07:23:14.000000Z',
          }
        }
      };

      final response = AccessoriesDetailsResponse.fromJson(json);
      expect(response.success, isTrue);
      expect(response.data, isNotNull);
      final model = response.data!;
      expect(model.id, isNull);
      expect(model.providerId, equals(32));
      expect(model.branchId, equals('branch_1794208994_636'));
      expect(model.isEnabled, isFalse);
      expect(model.isConfigured, isFalse);
      expect(model.branch, isNotNull);
      expect(model.branch!.enabledServiceCategoryIds, contains('vehicle_care'));
      expect(model.branch!.isCategoryEnabled('accessories'), isFalse);

      final serviceModel = model.toServiceBusinessDetailsModel(
        categoryId: 'accessories',
        categoryTitle: 'Accessories',
      );
      expect(serviceModel.id, isNull);
      expect(serviceModel.isEnabled, isFalse);
      expect(serviceModel.isConfigured, isFalse);
      expect(serviceModel.branchId, equals('branch_1794208994_636'));
    });

    test('AccessoriesBusinessDetailsModel correctly parses is_enabled: true and is_configured: false (allow configuration)', () {
      final json = {
        'id': null,
        'provider_id': 32,
        'branch_id': 'branch_1794208994_636',
        'is_enabled': true,
        'is_configured': false,
        'business_name': '',
        'owner_name': '',
        'working_days': 'Mon-Sat',
        'working_hours': '09:00 - 18:00',
        'contact_number': '1234567890',
        'whatsapp_number': '1234567890',
        'email': '',
      };

      final model = AccessoriesBusinessDetailsModel.fromJson(json);
      expect(model.id, isNull);
      expect(model.isEnabled, isTrue);
      expect(model.isConfigured, isFalse);

      final serviceModel = model.toServiceBusinessDetailsModel(
        categoryId: 'accessories',
        categoryTitle: 'Accessories',
      );
      expect(serviceModel.isEnabled, isTrue);
      expect(serviceModel.isConfigured, isFalse);
    });

    test('WorkshopBusinessDetailsModel parses is_enabled: true and is_configured: true with real ID', () {
      final json = {
        'id': 42,
        'provider_id': 32,
        'branch_id': 'branch_1794208994_636',
        'is_enabled': true,
        'is_configured': true,
        'business_name': 'Super Workshop',
        'owner_name': 'Owner Name',
        'service_radius': '25km',
        'working_days': 'Mon-Sat',
        'working_hours': ['09:00 AM - 06:00 PM'],
        'contact_number': '1234567890',
        'whatsapp_number': '1234567890',
        'email': 'test@test.com',
      };

      final model = WorkshopBusinessDetailsModel.fromJson(json);
      expect(model.id, equals(42));
      expect(model.isEnabled, isTrue);
      expect(model.isConfigured, isTrue);

      final serviceModel = model.toServiceBusinessDetailsModel(
        categoryId: 'workshop',
        categoryTitle: 'Workshop',
      );
      expect(serviceModel.id, equals(42));
      expect(serviceModel.isEnabled, isTrue);
      expect(serviceModel.isConfigured, isTrue);
      expect(serviceModel.businessName, equals('Super Workshop'));
    });

    test('OnboardingBusinessDetailModel.resolveBranchBusinessDetail does NOT fallback to primary branch data for secondary branch', () {
      final detailsMap = {
        'workshop': const OnboardingBusinessDetailModel(
          key: 'workshop',
          id: 1,
          branchId: 'branch_1',
          categoryId: 'workshop',
          businessName: 'Primary Branch Workshop',
          ownerName: 'Primary Owner',
          email: 'primary@test.com',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 09:00 PM',
          contactNumber: '1111111111',
          whatsappNumber: '1111111111',
        ),
      };

      // 1. When resolving for primary branch ('branch_1'), returns the primary detail
      final primaryResolved = OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
        businessDetails: detailsMap,
        branchId: 'branch_1',
        categoryId: 'workshop',
      );
      expect(primaryResolved, isNotNull);
      expect(primaryResolved!.businessName, equals('Primary Branch Workshop'));

      // 2. When resolving for secondary branch ('branch_2'), returns null (no fallback to primary)
      final secondaryResolved = OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
        businessDetails: detailsMap,
        branchId: 'branch_2',
        categoryId: 'workshop',
      );
      expect(secondaryResolved, isNull);
    });

    test('BranchModel.fromJson deserializes enabled_service_category_ids from multiple valid server keys', () {
      final b1 = BranchModel.fromJson({
        'id': 'b1',
        'name': 'Branch 1',
        'enabled_service_category_ids': ['workshop', 'fuel'],
      });
      expect(b1.enabledServiceCategoryIds, containsAll(['workshop', 'fuel']));
      expect(b1.isCategoryEnabled('workshop'), isTrue);
      expect(b1.isCategoryEnabled('accessories'), isFalse);

      final b2 = BranchModel.fromJson({
        'id': 'b2',
        'name': 'Branch 2',
        'available_services': ['vehicle_care'],
      });
      expect(b2.enabledServiceCategoryIds, contains('vehicle_care'));
      expect(b2.isCategoryEnabled('vehicle_care'), isTrue);
      expect(b2.isCategoryEnabled('workshop'), isFalse);
    });

    test('TowingBusinessDetailsModel correctly parses backend shaped keys', () {
      final json = {
        'id': 10,
        'provider_id': 32,
        'branch_id': 'branch_1',
        'is_enabled': true,
        'is_configured': true,
        'business_name': 'Fast Towing',
        'commercial_towing_licence': false,
        'fully_insured_transit': true,
        'live_support_24x7': true,
        'no_hidden_charges': false,
        'contact_number': '9999999999',
        'whatsapp_number': '9999999999',
        'working_days': 'Mon-Sun',
      };

      final model = TowingBusinessDetailsModel.fromJson(json);
      expect(model.id, equals(10));
      expect(model.validCommercialTowingLicense, isFalse);
      expect(model.fullyInsuredTransitService, isTrue);
      expect(model.liveSupport24x7, isTrue);
      expect(model.noHiddenChargesGuarantee, isFalse);
    });

    test('VehicleScrapBusinessDetailsModel correctly parses backend shaped keys', () {
      final json = {
        'id': 15,
        'provider_id': 32,
        'branch_id': 'branch_1',
        'is_enabled': true,
        'is_configured': true,
        'business_name': 'Green Scrap',
        'govt_registered_facility': true,
        'licence_verified': false,
        'expert_staff_technicians': true,
        'live_support_24x7': false,
        'no_hidden_charges': true,
        'contact_number': '8888888888',
        'whatsapp_number': '8888888888',
        'working_days': 'Mon-Fri',
      };

      final model = VehicleScrapBusinessDetailsModel.fromJson(json);
      expect(model.id, equals(15));
      expect(model.governmentRegisteredFacility, isTrue);
      expect(model.licenseVerified, isFalse);
      expect(model.expertStaffTechnicians, isTrue);
      expect(model.liveSupport24x7, isFalse);
      expect(model.noHiddenChargesGuarantee, isTrue);
    });

    test('MarketplaceBusinessDetailsModel correctly parses home_delivery_available backend key', () {
      final json = {
        'id': 20,
        'provider_id': 32,
        'branch_id': 'branch_1',
        'is_enabled': true,
        'is_configured': true,
        'home_delivery_available': false,
        'contact_number': '7777777777',
        'whatsapp_number': '7777777777',
        'working_days': 'Mon-Sun',
      };

      final model = MarketplaceBusinessDetailsModel.fromJson(json);
      expect(model.id, equals(20));
      expect(model.vehicleHomeDeliveryAvailable, isFalse);
    });
  });
}

