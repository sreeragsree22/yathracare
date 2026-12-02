import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/debug/debug_log_service.dart';
import 'package:yathracare_provider/features/auth/data/auth_repository.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_response_models.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/debug_console_overlay.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';

class MockDebugAuthRepository implements AuthRepository {
  String? returnOtp;
  String returnMessage = 'OTP generated successfully';

  @override
  Future<SendOtpResponse> sendOtp(String phoneNumber) async {
    return SendOtpResponse(
      success: true,
      message: returnMessage,
      otp: returnOtp,
      expiresIn: 300,
    );
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(String phoneNumber, String otp) async {
    return const VerifyOtpResponse(
      success: true,
      message: 'Verified',
      token: 'test_token',
    );
  }

  @override
  Future<ProviderDataModel?> getCurrentProvider() async => null;

  @override
  Future<AuthUserModel?> getCurrentUser() async => null;

  @override
  Future<void> logout() async {}
}

void main() {
  group('DebugLogService & OTP Extraction Tests', () {
    setUp(() {
      DebugLogService.instance.clearLogs();
    });

    test('DebugLogService ingests messages and assigns appropriate levels', () {
      final service = DebugLogService.instance;
      service.log('Normal info message');
      service.log('🌐 [DIO API REQUEST] GET /test');
      service.log('✅ [Status 200]: Success');
      service.log('⚠️ [Warning]: Minor timeout warning');
      service.log('❌ [Error]: Request failed with 500');

      expect(service.logs.length, 5);
      expect(service.logs[0].level, DebugLogLevel.info);
      expect(service.logs[1].level, DebugLogLevel.network);
      expect(service.logs[2].level, DebugLogLevel.success);
      expect(service.logs[3].level, DebugLogLevel.warning);
      expect(service.logs[4].level, DebugLogLevel.error);
    });

    test('DebugLogService automatically extracts OTP from console log text',
        () {
      final service = DebugLogService.instance;
      service.log(
          '📱 [AuthRepository] sendOtp success: true, otp: 849201, message: Sent');
      expect(service.latestOtp, '849201');

      service.log('🌐 Server returned OTP: 123456 for mobile +919876543210');
      expect(service.latestOtp, '123456');
    });

    test(
        'SendOtpResponse parses OTP from root, nested data, and message string',
        () {
      // 1. Root otp
      final resp1 = SendOtpResponse.fromJson({
        'success': true,
        'message': 'Success',
        'otp': '654321',
      });
      expect(resp1.otp, '654321');

      // 2. Nested data.otp
      final resp2 = SendOtpResponse.fromJson({
        'success': true,
        'message': 'Success',
        'data': {'otp': '112233'},
      });
      expect(resp2.otp, '112233');

      // 3. Regex from message
      final resp3 = SendOtpResponse.fromJson({
        'success': true,
        'message': 'Your verification OTP is 998877 valid for 5 mins',
      });
      expect(resp3.otp, '998877');
    });
  });

  group('AuthNotifier Debug OTP State & Auto-Fill', () {
    test(
        'AuthNotifier captures debugOtp on sendOtp and fills OTP on fillDebugOtp',
        () async {
      final mockRepo = MockDebugAuthRepository();
      mockRepo.returnOtp = '777888';

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(authNotifierProvider.notifier);
      notifier.setPhoneNumber('9876543210');

      final success = await notifier.sendOtp();
      expect(success, isTrue);

      final stateAfterSend = container.read(authNotifierProvider);
      expect(stateAfterSend.debugOtp, '777888');
      expect(stateAfterSend.otp, isEmpty);

      // Auto-fill debug OTP
      notifier.fillDebugOtp();
      final stateAfterFill = container.read(authNotifierProvider);
      expect(stateAfterFill.otp, '777888');
    });
  });

  group('Debug UI Widgets Tests', () {
    testWidgets('DebugOtpBanner renders captured OTP and triggers auto-fill',
        (tester) async {
      final mockRepo = MockDebugAuthRepository();
      mockRepo.returnOtp = '456123';

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(authNotifierProvider.notifier);
      notifier.setPhoneNumber('9876543210');
      await notifier.sendOtp();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: DebugOtpBanner(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure banner renders "DEV / DEBUG OTP"
      expect(find.text('DEV / DEBUG OTP'), findsOneWidget);
      // Each digit rendered
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      // Tap Auto-Fill OTP
      final autoFillBtn = find.text('Auto-Fill OTP');
      expect(autoFillBtn, findsOneWidget);
      await tester.tap(autoFillBtn);
      await tester.pumpAndSettle();

      expect(container.read(authNotifierProvider).otp, '456123');
    });

    testWidgets(
        'DebugConsoleSection displays log count and expands in-app console logs',
        (tester) async {
      DebugLogService.instance.clearLogs();
      DebugLogService.instance.log('Test Request to /auth/send-otp');
      DebugLogService.instance.log('OTP: 554433 generated');

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: DebugConsoleSection(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('In-App Debug Logs'), findsOneWidget);

      // Tap header to expand logs
      await tester.tap(find.textContaining('In-App Debug Logs'));
      await tester.pumpAndSettle();

      // Expanded console logs should be visible
      expect(find.byTooltip('Copy all logs'), findsOneWidget);
      expect(find.byTooltip('Clear logs'), findsOneWidget);
      expect(find.text('ALL'), findsOneWidget);
      expect(find.textContaining('Test Request to /auth/send-otp'),
          findsOneWidget);
      expect(find.textContaining('OTP: 554433 generated'), findsOneWidget);
    });

    testWidgets(
        'OtpInputFields updates controllers when value property is updated',
        (tester) async {
      String currentVal = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    OtpInputFields(
                      value: currentVal,
                      onChanged: (v) {},
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          currentVal = '987654';
                        });
                      },
                      child: const Text('Update OTP'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially empty
      expect(find.text('9'), findsNothing);

      // Tap update button
      await tester.tap(find.text('Update OTP'));
      await tester.pumpAndSettle();

      expect(find.text('9'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });
  });
}
