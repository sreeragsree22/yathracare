import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_staff_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/staff_availability_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('1. Staff Availability Model & Serialization Tests', () {
    final sampleResponseJson = {
      "success": true,
      "message": "Staff & availability updated successfully",
      "data": {
        "staff_availability": {
          "workshop": {
            "category_id": "workshop",
            "category_title": "Workshop",
            "primary_role": "Mechanics",
            "secondary_role": "Supervisors",
            "primary_count": 5,
            "secondary_count": 2,
            "is_24x7_available": true,
            "assigned_staff": [
              {
                "id": "st_1",
                "name": "John",
                "role": "Master Mechanic",
                "contact": "9876543210"
              }
            ],
            "branch_staff_allocation": {
              "branch_1792757021_504": 7
            }
          }
        }
      }
    };

    test('StaffAvailabilityResponse.fromJson parses documented response fields safely', () {
      final response = StaffAvailabilityResponse.fromJson(sampleResponseJson);
      expect(response.success, isTrue);
      expect(response.message, 'Staff & availability updated successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.staffAvailability.containsKey('workshop'), isTrue);
      final workshopData = data.staffAvailability['workshop'] as Map<String, dynamic>;
      expect(workshopData['category_id'], 'workshop');
      expect(workshopData['primary_count'], 5);
      expect(workshopData['secondary_count'], 2);
      expect(workshopData['is_24x7_available'], isTrue);
      expect(workshopData['branch_staff_allocation']['branch_1792757021_504'], 7);
    });

    test('StaffAvailabilityRequestModel.toJson produces exact documented JSON structure', () {
      const staffMember = StaffMemberItemModel(
        id: 'st_1',
        name: 'John',
        role: 'Master Mechanic',
        phone: '9876543210',
      );

      const workshopStaff = ServiceStaffModel(
        categoryId: 'workshop',
        categoryTitle: 'Workshop',
        primaryRole: 'Mechanics',
        secondaryRole: 'Supervisors',
        primaryCount: 5,
        secondaryCount: 2,
        is24x7Available: true,
        assignedStaff: [staffMember],
        branchStaffAllocation: {
          'branch_1792757021_504': 7,
        },
      );

      const request = StaffAvailabilityRequestModel(
        staffAvailability: {
          'workshop': workshopStaff,
        },
      );

      final json = request.toJson();

      // Top level verification: Must have staff_availability, and no top-level branch_id
      expect(json.containsKey('staff_availability'), isTrue);
      expect(json.containsKey('branch_id'), isFalse);

      final staffAvailabilityMap = json['staff_availability'] as Map<String, dynamic>;
      expect(staffAvailabilityMap.containsKey('workshop'), isTrue);

      final workshopJson = staffAvailabilityMap['workshop'] as Map<String, dynamic>;

      // Exact field names
      expect(workshopJson['category_id'], 'workshop');
      expect(workshopJson['category_title'], 'Workshop');
      expect(workshopJson['primary_role'], 'Mechanics');
      expect(workshopJson['secondary_role'], 'Supervisors');
      expect(workshopJson['primary_count'], 5);
      expect(workshopJson['secondary_count'], 2);
      expect(workshopJson['is_24x7_available'], isTrue);

      // Strict data types
      expect(workshopJson['category_id'], isA<String>());
      expect(workshopJson['category_title'], isA<String>());
      expect(workshopJson['primary_role'], isA<String>());
      expect(workshopJson['secondary_role'], isA<String>());
      expect(workshopJson['primary_count'], isA<int>());
      expect(workshopJson['secondary_count'], isA<int>());
      expect(workshopJson['is_24x7_available'], isA<bool>());
      expect(workshopJson['assigned_staff'], isA<List>());
      expect(workshopJson['branch_staff_allocation'], isA<Map<String, int>>());

      // assigned_staff mapping: id, name, role, contact
      final assignedList = workshopJson['assigned_staff'] as List;
      expect(assignedList.length, 1);
      final staffJson = assignedList.first as Map<String, dynamic>;
      expect(staffJson['id'], 'st_1');
      expect(staffJson['name'], 'John');
      expect(staffJson['role'], 'Master Mechanic');
      expect(staffJson['contact'], '9876543210');

      // branch_staff_allocation mapping: backend ID -> int
      final allocation = workshopJson['branch_staff_allocation'] as Map<String, int>;
      expect(allocation['branch_1792757021_504'], 7);
    });

    test('StaffAvailabilityRequestModel supports multiple branches and categories', () {
      const workshopStaff = ServiceStaffModel(
        categoryId: 'workshop',
        categoryTitle: 'Workshop',
        primaryRole: 'Mechanics',
        secondaryRole: 'Supervisors',
        primaryCount: 5,
        secondaryCount: 2,
        is24x7Available: true,
        branchStaffAllocation: {
          'branch_1792757021_504': 7,
          'branch_1792757021_999': 4,
        },
      );

      const towingStaff = ServiceStaffModel(
        categoryId: 'towing',
        categoryTitle: 'Towing',
        primaryRole: 'Towing Trucks & Drivers',
        secondaryRole: 'Recovery Operators',
        primaryCount: 3,
        secondaryCount: 1,
        is24x7Available: false,
        branchStaffAllocation: {
          'branch_1792757021_504': 4,
          'branch_1792757021_999': 2,
        },
      );

      const request = StaffAvailabilityRequestModel(
        staffAvailability: {
          'workshop': workshopStaff,
          'towing': towingStaff,
        },
      );

      final json = request.toJson();
      final map = json['staff_availability'] as Map<String, dynamic>;

      expect(map.length, 2);
      expect(map.containsKey('workshop'), isTrue);
      expect(map.containsKey('towing'), isTrue);

      final workshopAllocation = map['workshop']['branch_staff_allocation'] as Map<String, int>;
      expect(workshopAllocation['branch_1792757021_504'], 7);
      expect(workshopAllocation['branch_1792757021_999'], 4);

      final towingAllocation = map['towing']['branch_staff_allocation'] as Map<String, int>;
      expect(towingAllocation['branch_1792757021_504'], 4);
      expect(towingAllocation['branch_1792757021_999'], 2);
    });
  });

  group('2. OnboardingRepository Dio Integration Tests', () {
    test('submitStaffAvailability dispatches POST /onboarding/staff-availability', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      Map<String, dynamic>? capturedPayload;
      String? capturedPath;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            if (options.data is Map<String, dynamic>) {
              capturedPayload = options.data as Map<String, dynamic>;
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Staff & availability updated successfully",
                  "data": {
                    "staff_availability": capturedPayload?['staff_availability'],
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);

      const request = StaffAvailabilityRequestModel(
        staffAvailability: {
          'workshop': ServiceStaffModel(
            categoryId: 'workshop',
            categoryTitle: 'Workshop',
            primaryRole: 'Mechanics',
            secondaryRole: 'Supervisors',
            primaryCount: 5,
            secondaryCount: 2,
            is24x7Available: true,
            branchStaffAllocation: {
              'branch_1792757021_504': 7,
            },
          ),
        },
      );

      final response = await repo.submitStaffAvailability(request);

      expect(response.success, isTrue);
      expect(response.message, 'Staff & availability updated successfully');
      expect(capturedPath, ApiEndpoints.saveStaffAvailability);
      expect(capturedPayload?.containsKey('branch_id'), isFalse);
      expect(capturedPayload?['staff_availability']['workshop']['primary_count'], 5);
      expect(capturedPayload?['staff_availability']['workshop']['branch_staff_allocation']['branch_1792757021_504'], 7);
    });

    test('submitStaffAvailability accepts branch_1 for primary branch allocation', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      Map<String, dynamic>? capturedPayload;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPayload = options.data as Map<String, dynamic>?;
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Staff details saved successfully',
                  'data': {'status': 'UNDER_REVIEW'},
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);

      const request = StaffAvailabilityRequestModel(
        staffAvailability: {
          'workshop': ServiceStaffModel(
            categoryId: 'workshop',
            categoryTitle: 'Workshop',
            primaryRole: 'Mechanics',
            secondaryRole: 'Supervisors',
            branchStaffAllocation: {
              'branch_1': 3,
            },
          ),
        },
      );

      final response = await repo.submitStaffAvailability(request);

      expect(response.success, isTrue);
      expect(capturedPayload?['staff_availability']['workshop']['branch_staff_allocation']['branch_1'], 3);
    });

    test('submitStaffAvailability handles 422 validation errors gracefully', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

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
                    "message": "The given data was invalid.",
                    "errors": {
                      "staff_availability.workshop.primary_count": ["The primary count must be at least 1."],
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);

      const request = StaffAvailabilityRequestModel(
        staffAvailability: {
          'workshop': ServiceStaffModel(
            categoryId: 'workshop',
            categoryTitle: 'Workshop',
            primaryRole: 'Mechanics',
            secondaryRole: 'Supervisors',
            primaryCount: 0,
            branchStaffAllocation: {
              'branch_1792757021_504': 0,
            },
          ),
        },
      );

      final response = await repo.submitStaffAvailability(request);

      expect(response.success, isFalse);
      expect(response.message, contains('The given data was invalid.'));
      expect(response.errors?['staff_availability.workshop.primary_count'], isNotNull);
    });
  });

  group('3. Riverpod State Management & Multi-Branch Integrity Tests', () {
    test('PerServiceStaffNotifier maintains independent branch staff data without overwriting', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(perServiceStaffProvider.notifier);

      // Configure Branch 1
      notifier.updatePrimaryCount('workshop', 5, branchId: 'branch_101');
      notifier.updateSecondaryCount('workshop', 2, branchId: 'branch_101');
      notifier.set24x7Available('workshop', true, branchId: 'branch_101');

      // Configure Branch 2 independently
      notifier.updatePrimaryCount('workshop', 3, branchId: 'branch_102');
      notifier.updateSecondaryCount('workshop', 1, branchId: 'branch_102');
      notifier.set24x7Available('workshop', false, branchId: 'branch_102');

      // Verify Branch 1 data is preserved
      final b1Staff = notifier.getStaff('workshop', 'Workshop', branchId: 'branch_101');
      expect(b1Staff.primaryCount, 5);
      expect(b1Staff.secondaryCount, 2);
      expect(b1Staff.is24x7Available, isTrue);

      // Verify Branch 2 data is independent
      final b2Staff = notifier.getStaff('workshop', 'Workshop', branchId: 'branch_102');
      expect(b2Staff.primaryCount, 3);
      expect(b2Staff.secondaryCount, 1);
      expect(b2Staff.is24x7Available, isFalse);
    });

    test('buildStaffAvailabilityRequest aggregates all branches and services', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(perServiceStaffProvider.notifier);

      final branches = [
        const BranchModel(
          id: 'branch_101',
          name: 'Main Branch (HQ)',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop', 'towing'},
        ),
        const BranchModel(
          id: 'branch_102',
          name: 'North Branch',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ];

      notifier.updatePrimaryCount('workshop', 6, branchId: 'branch_101');
      notifier.updateSecondaryCount('workshop', 2, branchId: 'branch_101');

      notifier.updatePrimaryCount('workshop', 4, branchId: 'branch_102');
      notifier.updateSecondaryCount('workshop', 1, branchId: 'branch_102');

      final request = notifier.buildStaffAvailabilityRequest(
        activeCategories: ['workshop', 'towing'],
        allBranches: branches,
      );

      final json = request.toJson();
      final staffMap = json['staff_availability'] as Map<String, dynamic>;

      expect(staffMap.containsKey('workshop'), isTrue);
      expect(staffMap.containsKey('towing'), isTrue);

      final workshopAllocation = staffMap['workshop']['branch_staff_allocation'] as Map<String, int>;
      expect(workshopAllocation['branch_101'], 8); // 6 + 2
      expect(workshopAllocation['branch_102'], 5); // 4 + 1
    });

    test('StaffAvailabilitySubmissionNotifier prevents concurrent submissions', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            await Future.delayed(const Duration(milliseconds: 100));
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Staff saved successfully",
                  "data": {"staff_availability": {}}
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(OnboardingRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(staffAvailabilitySubmissionProvider.notifier);
      const request = StaffAvailabilityRequestModel(staffAvailability: {});

      final future1 = notifier.submitStaffAvailability(request);
      expect(container.read(staffAvailabilitySubmissionProvider).isLoading, isTrue);

      final future2 = notifier.submitStaffAvailability(request);
      final res2 = await future2;
      expect(res2.success, isFalse);
      expect(res2.message, 'Submission already in progress.');

      final res1 = await future1;
      expect(res1.success, isTrue);
      expect(container.read(staffAvailabilitySubmissionProvider).isLoading, isFalse);
    });
  });

  group('4. StaffAvailabilityScreen Widget Integration Tests', () {
    testWidgets('Single branch displays CONTINUE button and navigates on success', (tester) async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Staff and availability saved successfully",
                  "data": {
                    "staff_availability": options.data?['staff_availability'],
                  }
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(OnboardingRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1792757021_504',
          name: 'Main Branch (HQ)',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.staffAvailability,
            onGenerateRoute: AppRouter.generateRoute,
            routes: {
              AppRouter.staffAvailability: (_) => const StaffAvailabilityScreen(),
              AppRouter.documentVerification: (_) => const Scaffold(
                    body: Text('Document Verification Screen'),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StaffAvailabilityScreen), findsOneWidget);

      // Single branch on single service shows 'CONTINUE'
      final continueBtn = find.text('CONTINUE');
      expect(continueBtn, findsOneWidget);

      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Successfully navigated to Document Verification
      expect(find.text('Document Verification Screen'), findsOneWidget);
    });

    testWidgets('Multiple branches show CONTINUE & NEXT on first branch and switch sequentially', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1792757021_504',
          name: 'Kochi HQ',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'branch_1792757021_999',
          name: 'Kollam Hub',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: StaffAvailabilityScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Both branch names visible as top badges
      expect(find.text('Kochi HQ'), findsWidgets);
      expect(find.text('Kollam Hub'), findsWidgets);

      // First branch shows CONTINUE & NEXT
      final continueAndNextBtn = find.text('CONTINUE & NEXT');
      expect(continueAndNextBtn, findsOneWidget);

      // Tap CONTINUE & NEXT to advance to second branch
      await tester.ensureVisible(continueAndNextBtn);
      await tester.tap(continueAndNextBtn);
      await tester.pumpAndSettle();

      // Second branch now shows CONTINUE (last branch)
      expect(find.text('CONTINUE'), findsOneWidget);

      // Tapping BACK returns to Kochi HQ
      final backBtn = find.text('BACK');
      await tester.ensureVisible(backBtn);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      // Back on Kochi HQ, button reverts to CONTINUE & NEXT
      expect(find.text('CONTINUE & NEXT'), findsOneWidget);
    });
  });
}
