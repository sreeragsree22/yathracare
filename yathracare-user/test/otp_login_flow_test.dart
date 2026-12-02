import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/auth/data/auth_repository.dart';
import 'package:yathra_care/features/auth/data/models/auth_models.dart';
import 'package:yathra_care/features/auth/data/models/auth_state.dart';
import 'package:yathra_care/features/auth/presentation/screens/login_screen.dart';
import 'package:yathra_care/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';
import 'package:yathra_care/features/home/presentation/screens/home_screen.dart';

class MockAuthRepository extends AuthRepository {
  bool sendOtpCalled = false;
  bool verifyOtpCalled = false;
  String? lastMobile;
  String? lastOtp;

  @override
  Future<SendOtpResponse> sendOtp(String mobile) async {
    sendOtpCalled = true;
    lastMobile = mobile;
    return const SendOtpResponse(
      success: true,
      message: 'OTP generated successfully',
      mobile: '9876543210',
      expiresIn: 300,
      otp: '510471',
    );
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(String mobile, String otp) async {
    verifyOtpCalled = true;
    lastMobile = mobile;
    lastOtp = otp;
    return const VerifyOtpResponse(
      success: true,
      message: 'OTP verified successfully',
      token: '15|test_token',
      tokenType: 'Bearer',
      user: AuthUserInfo(
        id: 33,
        mobile: '9876543210',
        status: 'INCOMPLETE',
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OTP Login Flow & State Tests', () {
    test('AuthNotifier sendOtp and verifyOtp state progression', () async {
      final mockRepo = MockAuthRepository();
      final notifier = AuthNotifier(mockRepo);

      expect(notifier.state.step, AuthStep.phoneInput);
      expect(notifier.state.mobile, '');

      // Set mobile number
      notifier.setMobile('9876543210');
      expect(notifier.state.mobile, '9876543210');

      // Send OTP
      await notifier.sendOtp();
      expect(mockRepo.sendOtpCalled, true);
      expect(mockRepo.lastMobile, '9876543210');
      expect(notifier.state.step, AuthStep.otpVerification);
      expect(notifier.state.isOtpSent, true);
      expect(notifier.state.otpCode, '510471'); // Prefilled with returned OTP
      expect(notifier.state.expiresIn, 300);

      // Verify OTP
      final success = await notifier.verifyOtp();
      expect(success, true);
      expect(mockRepo.verifyOtpCalled, true);
      expect(mockRepo.lastOtp, '510471');
      expect(notifier.state.step, AuthStep.userDetails);

      // Complete User Details (or Skip)
      notifier.completeUserDetails();
      expect(notifier.state.step, AuthStep.authenticated);
    });

    testWidgets('LoginScreen shows mobile input, sends OTP, shows prefilled editable OTP on same page, and verifies', (tester) async {
      final mockRepo = MockAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: const MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      // 1. Initial State: Mobile input is visible, OTP is NOT visible
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Enter your Mobile Number'), findsOneWidget);
      expect(find.byType(OtpInputFields), findsNothing);
      expect(find.text('SUBMIT'), findsOneWidget);

      // Verify Register option is removed
      expect(find.textContaining('Register'), findsNothing);
      expect(find.textContaining("Don't have an account?"), findsNothing);

      // 2. Enter Mobile Number
      final phoneField = find.byType(TextField).first;
      await tester.enterText(phoneField, '9876543210');
      await tester.pump();

      // 3. Click SUBMIT (to send OTP)
      await tester.tap(find.text('SUBMIT'));
      await tester.pump(); // Start request
      await tester.pump(const Duration(milliseconds: 50)); // Finish async

      // 4. Verify OTP section appears on the SAME screen
      expect(find.byType(OtpInputFields), findsOneWidget);
      expect(find.text('Enter the OTP'), findsOneWidget);
      expect(find.textContaining('Expires in'), findsOneWidget);
      expect(find.text('Change Number'), findsOneWidget);
      expect(find.text('Resend OTP'), findsOneWidget);

      // 5. Verify prefilled OTP: 510471 is set in the 6 digit boxes
      expect(find.text('5'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2)); // '1' appears twice in '510471'
      expect(find.text('0'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);

      // 6. Scroll into view and click SUBMIT (now action is verify OTP)
      await tester.ensureVisible(find.text('SUBMIT'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('SUBMIT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));

      // 7. Verifies user details section appears after OTP verification
      expect(find.text('What should we call you?'), findsOneWidget);
      expect(find.text('Skip for now'), findsOneWidget);

      // 8. Tap 'Skip for now' or submit to navigate to HomeScreen
      await tester.tap(find.text('Skip for now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // 9. Navigates directly to HomeScreen
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });
  });
}
