import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Onboarding Complete GET API Response Parsing', () {
    test('Correctly parses backend response with composite keys, int contacts, and list hours', () {
      final sampleJson = {
        "success": true,
        "message": "Onboarding details retrieved successfully",
        "data": {
          "provider": {
            "id": 30,
            "user_id": 50,
            "business_name": "Antigravity Express Workshop - Aluva",
            "business_types": ["ambulance", "workshop"],
            "owner_name": "Rajesh Kumar",
            "email": "aluva.workshop@antigravitycare.com",
            "service_area": "15km",
            "working_days": "Mon-Sun",
            "working_hours": ["09:00 AM - 09:00 PM"],
            "contact_numbers": 9447123456,
            "whatsapp_numbers": 9447123456,
            "is_24x7_available": false,
            "status": "UNDER_REVIEW",
            "rejection_reason": null,
            "created_at": "2026-10-23T04:31:18.000000Z",
            "updated_at": "2026-11-02T10:04:51.000000Z",
            "main_photos": ["https://example.com/main.jpg"],
            "work_photos": ["https://example.com/work.jpg"],
            "staff_availability": {
              "workshop": {
                "category_id": "workshop",
                "category_title": "Workshop",
                "primary_role": "Mechanics / Technicians",
                "secondary_role": "Service Advisors / Supervisors",
                "primary_count": 4,
                "secondary_count": 2,
                "is_24x7_available": true,
                "branch_staff_allocation": {
                  "branch_1792730136_616": 3,
                  "branch_1792732033_391": 3
                },
                "assigned_staff": [
                  {
                    "id": "stf_101",
                    "name": "Rahul Verma",
                    "role": "Senior Technician",
                    "phone": "9847123456",
                    "is_available": true,
                    "location_id": "branch_1792730136_616",
                    "location_name": "Main Branch"
                  }
                ]
              }
            },
            "documents": [
              {
                "id": 4,
                "provider_id": 30,
                "branch_id": null,
                "document_type": "aadhar",
                "title": "Aadhar Card",
                "file_path": "provider_documents/doc1.pdf",
                "original_filename": "aadhar.pdf",
                "status": "PENDING"
              },
              {
                "id": 5,
                "provider_id": 30,
                "branch_id": "branch_1792730136_616",
                "document_type": "workshop_license",
                "title": "Trade License",
                "file_path": "branch_documents/doc2.pdf",
                "original_filename": "license.pdf",
                "status": "VERIFIED"
              }
            ]
          },
          "business_types": ["workshop", "ambulance"],
          "branches": [
            {
              "id": "branch_1792730136_616",
              "provider_id": 30,
              "name": "Aluva Highway Sub-Branch",
              "address": "NH-544 Bypass Road, Near Metro Terminal, Aluva",
              "landmark": "Adjacent to IOCL Fuel Station",
              "latitude": 10.10842,
              "longitude": 76.35621,
              "contact_number": "9447123456",
              "whatsapp_number": "9447123456",
              "working_days": "Mon-Sun",
              "working_hours": "09:00 AM - 09:00 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["workshop", "ambulance"],
              "status": "ACTIVE"
            }
          ],
          "business_details": {
            "workshop": {
              "id": 4,
              "provider_id": 30,
              "branch_id": "branch_1792730136_616",
              "business_name": "Antigravity Express Workshop - Aluva",
              "owner_name": "Rajesh Kumar",
              "email": "aluva.workshop@antigravitycare.com",
              "working_days": "Mon-Sun",
              "working_hours": ["08:00 AM - 10:00 PM"],
              "contact_numbers": 9447123456,
              "whatsapp_numbers": 9447123456,
              "is_24x7_available": false,
              "category_id": "workshop",
              "contact_number": "9447123456",
              "whatsapp_number": "9447123456",
              "customers_served": 4500,
              "service_data": {
                "service_radius": "20 km",
                "vehicles_supported": ["Two Wheeler", "Four Wheeler"],
                "brands_supported": ["Maruti Suzuki", "Hyundai"],
                "payment_methods": ["Cash", "UPI"],
                "about": "Premier express repair center"
              }
            },
            "branch_1792744686_333:workshop": {
              "id": 5,
              "provider_id": 30,
              "branch_id": "branch_1792744686_333",
              "business_name": "ABC Motors Branch 2",
              "owner_name": "John Davis",
              "email": "example123@gmail.com",
              "working_days": "Mon-Sat",
              "working_hours": ["09:00 AM", "06:00 PM"],
              "contact_numbers": ["7559811652"],
              "whatsapp_numbers": ["7559811652"],
              "category_id": "workshop",
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "service_data": {
                "vehicles_supported": ["Three Wheeler / Auto"],
                "brands_supported": ["Bajaj"]
              }
            }
          }
        }
      };

      final response = OnboardingCompleteDetailsResponse.fromJson(sampleJson);

      expect(response.success, isTrue);
      expect(response.message, 'Onboarding details retrieved successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.provider?.id, 30);
      expect(data.provider?.businessName, 'Antigravity Express Workshop - Aluva');
      expect(data.provider?.ownerName, 'Rajesh Kumar');
      expect(data.provider?.contactNumber, '9447123456');
      expect(data.provider?.status, 'UNDER_REVIEW');

      // Branches verification
      expect(data.branches.length, 1);
      final br = data.branches.first;
      expect(br.id, 'branch_1792730136_616');
      expect(br.isPrimary, isTrue);
      expect(br.enabledServiceCategoryIds, contains('workshop'));
      expect(br.enabledServiceCategoryIds, contains('ambulance'));

      // Business details verification (both primary category & composite key)
      expect(data.businessDetails.containsKey('workshop'), isTrue);
      expect(data.businessDetails.containsKey('branch_1792744686_333:workshop'), isTrue);

      final workshopDetail = data.businessDetails['workshop']!;
      expect(workshopDetail.businessName, 'Antigravity Express Workshop - Aluva');
      expect(workshopDetail.workingHours, '08:00 AM - 10:00 PM');
      expect(workshopDetail.contactNumber, '9447123456');
      expect(workshopDetail.customersServed, 4500);
      expect(workshopDetail.serviceData['vehicles_supported'], contains('Two Wheeler'));

      final compositeDetail = data.businessDetails['branch_1792744686_333:workshop']!;
      expect(compositeDetail.businessName, 'ABC Motors Branch 2');
      expect(compositeDetail.workingHours, '09:00 AM - 06:00 PM');
      expect(compositeDetail.branchId, 'branch_1792744686_333');
      expect(compositeDetail.contactNumber, '7559811652');

      // Staff availability verification
      expect(data.staffAvailability.containsKey('workshop'), isTrue);
      final staff = data.staffAvailability['workshop']!;
      expect(staff.primaryCount, 4);
      expect(staff.secondaryCount, 2);
      expect(staff.branchStaffAllocation['branch_1792730136_616'], 3);

      // Documents verification
      expect(data.documents.length, 2);
      final hqDoc = data.documents.firstWhere((d) => d.branchId == null);
      expect(hqDoc.title, 'Aadhar Card');
      expect(hqDoc.status, 'PENDING');

      final branchDoc = data.documents.firstWhere((d) => d.branchId == 'branch_1792730136_616');
      expect(branchDoc.title, 'Trade License');
      expect(branchDoc.status, 'VERIFIED');
    });

    test('OnboardingDataParsers handles all working_hours variations', () {
      expect(OnboardingDataParsers.parseWorkingHours("09:00 AM - 08:00 PM"), "09:00 AM - 08:00 PM");
      expect(OnboardingDataParsers.parseWorkingHours(["08:00 AM - 10:00 PM"]), "08:00 AM - 10:00 PM");
      expect(OnboardingDataParsers.parseWorkingHours(["09:00 AM", "09:00 PM"]), "09:00 AM - 09:00 PM");
      expect(OnboardingDataParsers.parseWorkingHours({"open": "09:00 AM", "close": "06:00 PM"}), "09:00 AM - 06:00 PM");
      expect(OnboardingDataParsers.parseWorkingHours(null, fallback: "10:00 AM - 07:00 PM"), "10:00 AM - 07:00 PM");
    });

    test('OnboardingDataParsers handles all contact number variations', () {
      expect(OnboardingDataParsers.parseContactNumber(9447123456), "9447123456");
      expect(OnboardingDataParsers.parseContactNumber(["7559811652"]), "7559811652");
      expect(OnboardingDataParsers.parseContactNumber("9876543210"), "9876543210");
      expect(OnboardingDataParsers.parseContactNumber(null, convenienceString: "9447123456"), "9447123456");
    });
  });

  group('OnboardingRepository GET completeOnboarding with Dio Interceptor', () {
    test('getOnboardingComplete successfully dispatches GET and parses response', () async {
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path.contains('/onboarding/complete') && options.method == 'GET') {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Onboarding details retrieved successfully',
                  'data': {
                    'provider': {
                      'id': 30,
                      'business_name': 'Speedy Express Workshop',
                      'owner_name': 'Rajesh Kumar',
                      'status': 'UNDER_REVIEW',
                    },
                    'business_types': ['workshop'],
                    'branches': [
                      {
                        'id': 'branch_server_101',
                        'name': 'Kochi Main Branch',
                        'address': 'MG Road, Kochi',
                        'contact_number': '9447123456',
                        'whatsapp_number': '9447123456',
                        'working_days': 'Mon-Sun',
                        'working_hours': '09:00 AM - 09:00 PM',
                        'is_primary': true,
                        'enabled_service_category_ids': ['workshop'],
                      }
                    ],
                    'business_details': {
                      'workshop': {
                        'id': 1,
                        'business_name': 'Speedy Express Workshop',
                        'owner_name': 'Rajesh Kumar',
                        'contact_numbers': 9447123456,
                        'whatsapp_numbers': 9447123456,
                        'working_days': 'Mon-Sun',
                        'working_hours': '09:00 AM - 09:00 PM',
                        'category_id': 'workshop',
                      }
                    }
                  }
                },
              ),
            );
          }
          return handler.next(options);
        },
      ));

      final repo = OnboardingRepositoryImpl(dio: dio);
      final response = await repo.getOnboardingComplete();

      expect(response.success, isTrue);
      expect(response.data?.provider?.businessName, 'Speedy Express Workshop');
      expect(response.data?.branches.first.id, 'branch_server_101');
      expect(response.data?.businessDetails['workshop']?.businessName, 'Speedy Express Workshop');
    });

    test('getOnboardingComplete handles server 500 error gracefully', () async {
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path.contains('/onboarding/complete') && options.method == 'GET') {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 500,
                  data: {'message': 'Internal Server Error'},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          }
          return handler.next(options);
        },
      ));

      final repo = OnboardingRepositoryImpl(dio: dio);
      final response = await repo.getOnboardingComplete();

      expect(response.success, isFalse);
      expect(response.message, contains('Internal Server Error'));
    });
  });

  group('ProviderProfileScreen Review Integration', () {
    testWidgets('Displays fetched server branches, provider details and enabled services', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async {
            return const OnboardingCompleteDetailsResponse(
              success: true,
              message: 'Onboarding details retrieved successfully',
              data: OnboardingCompleteData(
                provider: OnboardingProviderModel(
                  id: 30,
                  businessName: 'Express Diagnostics Kochi',
                  ownerName: 'Sunil Kumar',
                  email: 'sunil@expressdiagnostics.com',
                  status: 'UNDER_REVIEW',
                  workingDays: 'Mon-Sun',
                  workingHours: '09:00 AM - 08:00 PM',
                  contactNumber: '9447123456',
                  whatsappNumber: '9447123456',
                ),
                businessTypes: ['workshop'],
                branches: [
                  BranchModel(
                    id: 'branch_server_999',
                    name: 'Aluva Main Hub',
                    address: 'Near Metro Terminal, Aluva',
                    contactNumber: '9447123456',
                    whatsappNumber: '9447123456',
                    workingDays: 'Mon-Sun',
                    workingHours: '09:00 AM - 08:00 PM',
                    isPrimary: true,
                    enabledServiceCategoryIds: {'workshop'},
                  )
                ],
                businessDetails: {
                  'workshop': OnboardingBusinessDetailModel(
                    key: 'workshop',
                    categoryId: 'workshop',
                    businessName: 'Express Diagnostics Kochi',
                    ownerName: 'Sunil Kumar',
                    email: 'sunil@expressdiagnostics.com',
                    workingDays: 'Mon-Sun',
                    workingHours: '09:00 AM - 08:00 PM',
                    contactNumber: '9447123456',
                    whatsappNumber: '9447123456',
                    customersServed: 500,
                  )
                },
                staffAvailability: {
                  'workshop': OnboardingStaffAvailabilityModel(
                    categoryId: 'workshop',
                    categoryTitle: 'Workshop',
                    primaryRole: 'Master Mechanics',
                    secondaryRole: 'Floor Supervisors',
                    primaryCount: 5,
                    secondaryCount: 2,
                    is24x7Available: true,
                    branchStaffAllocation: {
                      'branch_server_999': 5,
                    },
                  )
                },
                documents: [
                  OnboardingDocumentModel(
                    id: 1,
                    documentType: 'trade_license',
                    title: 'Government Trade License',
                    filePath: 'docs/trade_license.pdf',
                    branchId: 'branch_server_999',
                    status: 'VERIFIED',
                  )
                ],
              ),
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: ServiceIdentifiers.workshop,
              showSubmitForApproval: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check Provider Business Details rendered
      expect(find.text('Sunil Kumar'), findsWidgets);
      expect(find.text('Express Diagnostics Kochi'), findsWidgets);
      expect(find.text('sunil@expressdiagnostics.com'), findsWidgets);

      // Check Server Branch rendered
      expect(find.text('Aluva Main Hub'), findsWidgets);
      expect(find.textContaining('Near Metro Terminal, Aluva'), findsWidgets);

      // Check Staff Availability with Branch Allocation
      expect(find.text('Master Mechanics'), findsOneWidget);
      expect(find.text('5'), findsWidgets);
      expect(find.textContaining('staff'), findsWidgets);
      expect(find.textContaining('24/7 availability:'), findsWidgets);

      // Check Document Verification with branch association
      expect(find.text('Government Trade License'), findsOneWidget);
      expect(find.text('VERIFIED'), findsWidgets);

      // Check Submit for Approval button is present
      expect(find.text('Submit for Approval'), findsOneWidget);
    });

    testWidgets('Displays error state with retry button when GET fails', (tester) async {
      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async {
            throw Exception('Connection timed out. Please retry.');
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: ServiceIdentifiers.workshop,
              showSubmitForApproval: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Failed to load onboarding details'), findsOneWidget);
      expect(find.textContaining('Connection timed out'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Retry'), findsOneWidget);
    });
  });
}
