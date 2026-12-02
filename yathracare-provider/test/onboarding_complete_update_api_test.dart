import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_staff_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/update_onboarding_request_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  const sampleBackendResponseJson = {
    "success": true,
    "message": "Onboarding details updated successfully",
    "data": {
      "provider": {
        "id": 30,
        "business_name": "Speedy Motors Kochi Ltd",
        "owner_name": "John Doe",
        "email": "john@speedymotors.com",
        "status": "UNDER_REVIEW",
        "working_days": "Mon-Sun",
        "working_hours": "09:00 AM - 06:00 PM",
        "contact_number": "7559811652",
        "whatsapp_number": "7559811652",
      },
      "business_types": ["workshop", "towing"],
      "branches": [
        {
          "id": "branch_1792757021_504",
          "name": "Speedy Motors Main HQ",
          "address": "123 MG Road, Ernakulam, Kerala",
          "contact_number": "7559811652",
          "whatsapp_number": "7559811652",
          "working_days": "Mon-Sun",
          "working_hours": "09:00 AM - 06:00 PM",
          "is_primary": true,
          "enabled_service_category_ids": ["workshop", "towing"],
          "status": "ACTIVE"
        }
      ],
      "business_details": {
        "workshop": {
          "business_name": "Speedy Motors Kochi Ltd",
          "owner_name": "John Doe",
          "address": "123 MG Road, Ernakulam, Kerala"
        }
      },
      "services": [
        {"id": "w_engine", "title": "Engine Repair", "category_id": "workshop"}
      ],
      "main_photos": {},
      "work_photos": {},
      "staff_details": {
        "workshop": {
          "category_id": "workshop",
          "primary_role": "Mechanics",
          "secondary_role": "Supervisors",
          "primary_count": 6,
          "secondary_count": 3,
          "is_24x7_available": true
        }
      },
      "documents": []
    }
  };

  group('UpdateOnboardingRequestModel - Serialization Tests', () {
    test('serializes full request payload matching documented JSON structure', () {
      const request = UpdateOnboardingRequestModel(
        businessName: "Speedy Motors Kochi Ltd",
        ownerName: "John Doe",
        email: "john@speedymotors.com",
        businessTypes: ["workshop", "towing"],
        businessDetails: {
          "workshop": {
            "business_name": "Speedy Motors Kochi Ltd",
            "owner_name": "John Doe",
            "address": "123 MG Road, Ernakulam, Kerala"
          }
        },
        selectedServices: [
          {"id": 1, "category_id": "workshop"},
          {"id": "w_engine", "title": "Engine Repair", "category_id": "workshop"}
        ],
        staffDetails: {
          "workshop": {
            "category_id": "workshop",
            "primary_role": "Mechanics",
            "secondary_role": "Supervisors",
            "primary_count": 6,
            "secondary_count": 3,
            "is_24x7_available": true
          }
        },
      );

      final json = request.toJson();

      expect(json['business_name'], equals('Speedy Motors Kochi Ltd'));
      expect(json['owner_name'], equals('John Doe'));
      expect(json['email'], equals('john@speedymotors.com'));
      expect(json['business_types'], equals(['workshop', 'towing']));
      expect(json['business_details']['workshop']['business_name'],
          equals('Speedy Motors Kochi Ltd'));
      expect(json['selected_services'].length, equals(2));
      expect(json['selected_services'][0]['id'], equals(1));
      expect(json['selected_services'][1]['title'], equals('Engine Repair'));
      expect(json['staff_details']['workshop']['primary_role'], equals('Mechanics'));
      expect(json['staff_details']['workshop']['primary_count'], equals(6));
      expect(json['staff_details']['workshop']['is_24x7_available'], isTrue);
    });

    test('supports partial updates omitting null/unspecified fields for PATCH', () {
      const partialRequest = UpdateOnboardingRequestModel(
        businessName: "Updated Business Name",
        selectedServices: [
          {"id": "w_ac", "title": "AC Repair", "category_id": "workshop"}
        ],
      );

      final json = partialRequest.toJson();

      expect(json['business_name'], equals('Updated Business Name'));
      expect(json['selected_services'].length, equals(1));
      // Unspecified fields should NOT be included in the JSON map
      expect(json.containsKey('owner_name'), isFalse);
      expect(json.containsKey('email'), isFalse);
      expect(json.containsKey('business_types'), isFalse);
      expect(json.containsKey('business_details'), isFalse);
      expect(json.containsKey('staff_details'), isFalse);
    });

    test('fromCurrentState converts Riverpod state models into valid request payload', () {
      const shared = BusinessDetailsModel(
        businessName: 'My Auto Care',
        ownerName: 'Alice Smith',
        address: 'MG Road, Kochi',
        email: 'alice@autocare.com',
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        workingDays: 'Mon-Sat',
        workingHours: '08:00 AM - 08:00 PM',
      );

      final perServiceDetails = {
        'workshop': const ServiceBusinessDetailsModel(
          categoryId: 'workshop',
          categoryTitle: 'Workshop',
          businessName: 'My Auto Care Workshop',
        ),
      };

      const selectedServices = [
        ServiceCatalogItemModel(
          id: 'w_oil',
          title: 'Oil Change',
          categoryId: 'workshop',
        ),
      ];

      const perServiceStaff = {
        'workshop': ServiceStaffModel(
          categoryId: 'workshop',
          categoryTitle: 'Workshop',
          primaryRole: 'Technicians',
          secondaryRole: 'Managers',
          primaryCount: 4,
          secondaryCount: 1,
          is24x7Available: false,
        ),
      };

      final request = UpdateOnboardingRequestModel.fromCurrentState(
        sharedDetails: shared,
        businessTypes: const ['workshop'],
        perServiceDetails: perServiceDetails,
        selectedServices: selectedServices,
        perServiceStaff: perServiceStaff,
      );

      final json = request.toJson();
      expect(json['business_name'], equals('My Auto Care'));
      expect(json['owner_name'], equals('Alice Smith'));
      expect(json['email'], equals('alice@autocare.com'));
      expect(json['business_types'], equals(['workshop']));
      expect(json['business_details']['workshop']['business_name'],
          equals('My Auto Care Workshop'));
      expect(json['selected_services'][0]['title'], equals('Oil Change'));
      expect(json['staff_details']['workshop']['primary_role'], equals('Technicians'));
      expect(json['staff_details']['workshop']['primary_count'], equals(4));
    });
  });

  group('OnboardingCompleteDetailsResponse - Parsing Tests', () {
    test('parses 200 OK response with provider, branches, services and staff', () {
      final response =
          OnboardingCompleteDetailsResponse.fromJson(sampleBackendResponseJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Onboarding details updated successfully'));
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.provider?.id, equals(30));
      expect(data.provider?.businessName, equals('Speedy Motors Kochi Ltd'));
      expect(data.provider?.status, equals('UNDER_REVIEW'));
      expect(data.businessTypes, equals(['workshop', 'towing']));
      expect(data.branches.length, equals(1));
      expect(data.branches.first.id, equals('branch_1792757021_504'));
      expect(data.branches.first.isPrimary, isTrue);
      expect(data.services.length, equals(1));
      expect(data.services.first['title'], equals('Engine Repair'));
    });

    test('parses error response with validation error details', () {
      final errorJson = {
        "success": false,
        "message": "Validation failed",
        "errors": {
          "email": ["The email has already been taken."],
          "business_name": ["The business name field is required."]
        }
      };

      final response = OnboardingCompleteDetailsResponse.fromJson(errorJson);

      expect(response.success, isFalse);
      expect(response.message, equals('Validation failed'));
      expect(response.data, isNull);
      expect(response.errors, isNotNull);
      expect(response.errors!['email'], contains('The email has already been taken.'));
      expect(response.errors!['business_name'],
          contains('The business name field is required.'));
    });
  });

  group('OnboardingRepositoryImpl.updateOnboardingComplete - HTTP Integration', () {
    test('sends PUT to /onboarding/complete with Content-Type application/json', () async {
      final dio = Dio();
      String? recordedMethod;
      String? recordedPath;
      dynamic recordedData;
      String? recordedContentType;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            recordedMethod = options.method;
            recordedPath = options.path;
            recordedData = options.data;
            recordedContentType = options.contentType;

            if (options.method == 'PUT' &&
                options.path == ApiEndpoints.completeOnboarding) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: sampleBackendResponseJson,
                ),
              );
            }
            return handler.reject(
              DioException(requestOptions: options, response: Response(
                requestOptions: options,
                statusCode: 404,
              )),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      const request = UpdateOnboardingRequestModel(
        businessName: 'Speedy Motors Kochi Ltd',
        ownerName: 'John Doe',
      );

      final response = await repo.updateOnboardingComplete(request, method: 'PUT');

      expect(recordedMethod, equals('PUT'));
      expect(recordedPath, equals('/onboarding/complete'));
      expect(recordedContentType, equals('application/json'));
      expect(recordedData['business_name'], equals('Speedy Motors Kochi Ltd'));
      expect(response.success, isTrue);
      expect(response.data?.provider?.id, equals(30));
    });

    test('sends PATCH to /onboarding/complete when method is PATCH', () async {
      final dio = Dio();
      String? recordedMethod;
      String? recordedPath;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            recordedMethod = options.method;
            recordedPath = options.path;

            if (options.method == 'PATCH' &&
                options.path == ApiEndpoints.completeOnboarding) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: sampleBackendResponseJson,
                ),
              );
            }
            return handler.reject(
              DioException(requestOptions: options),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      const request = UpdateOnboardingRequestModel(
        businessName: 'Speedy Motors Kochi Ltd',
      );

      final response = await repo.updateOnboardingComplete(request, method: 'PATCH');

      expect(recordedMethod, equals('PATCH'));
      expect(recordedPath, equals('/onboarding/complete'));
      expect(response.success, isTrue);
    });

    test('handles 422 DioException validation failure gracefully', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    'message': 'The given data was invalid.',
                    'errors': {
                      'email': ['Invalid email format']
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      const request = UpdateOnboardingRequestModel(email: 'bad-email');

      final response = await repo.updateOnboardingComplete(request);

      expect(response.success, isFalse);
      expect(response.message, equals('The given data was invalid.'));
      expect(response.errors?['email'], contains('Invalid email format'));
    });
  });

  group('OnboardingUpdateNotifier - State Management & Refresh', () {
    test('updates state to data and synchronizes provider & branches on success', () async {
      final container = ProviderContainer();

      final mockRepo = _MockOnboardingRepo(
        onUpdate: (req, method) async =>
            OnboardingCompleteDetailsResponse.fromJson(sampleBackendResponseJson),
      );

      final notifier = container.read(onboardingUpdateProvider.notifier);
      final response = await notifier.updateOnboardingComplete(
        request: const UpdateOnboardingRequestModel(
          businessName: 'Speedy Motors Kochi Ltd',
        ),
        repository: mockRepo,
      );

      expect(response.success, isTrue);

      // Verify sharedBusinessDetailsProvider was updated
      final shared = container.read(sharedBusinessDetailsProvider);
      expect(shared.businessName, equals('Speedy Motors Kochi Ltd'));
      expect(shared.ownerName, equals('John Doe'));

      // Verify branchesProvider was synchronized preserving backend IDs
      final branches = container.read(branchesProvider);
      expect(branches.any((b) => b.id == 'branch_1792757021_504'), isTrue);

      // Verify selectedBusinessTypesProvider was updated
      final businessTypes = container.read(selectedBusinessTypesProvider);
      expect(businessTypes, contains('workshop'));
      expect(businessTypes, contains('towing'));
    });

    test('prevents duplicate submissions when update is already in progress', () async {
      final container = ProviderContainer();

      // Mock repo with delayed response
      final mockRepo = _MockOnboardingRepo(
        onUpdate: (req, method) async {
          await Future.delayed(const Duration(milliseconds: 50));
          return OnboardingCompleteDetailsResponse.fromJson(sampleBackendResponseJson);
        },
      );

      final notifier = container.read(onboardingUpdateProvider.notifier);

      // Launch first update
      final future1 = notifier.updateOnboardingComplete(
        request: const UpdateOnboardingRequestModel(businessName: 'Test 1'),
        repository: mockRepo,
      );

      // Attempt second update concurrently
      final response2 = await notifier.updateOnboardingComplete(
        request: const UpdateOnboardingRequestModel(businessName: 'Test 2'),
        repository: mockRepo,
      );

      expect(response2.success, isFalse);
      expect(response2.message, equals('An update is already in progress.'));

      final response1 = await future1;
      expect(response1.success, isTrue);
    });
  });
}

class _MockOnboardingRepo implements OnboardingRepository {
  _MockOnboardingRepo({this.onUpdate});

  final Future<OnboardingCompleteDetailsResponse> Function(
      UpdateOnboardingRequestModel request, String method)? onUpdate;

  @override
  Future<OnboardingCompleteDetailsResponse> updateOnboardingComplete(
    UpdateOnboardingRequestModel request, {
    String method = 'PUT',
  }) async {
    if (onUpdate != null) return onUpdate!(request, method);
    return const OnboardingCompleteDetailsResponse(
      success: true,
      message: 'Onboarding details updated successfully',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
