import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/auth/data/auth_repository.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_response_models.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';
import 'package:yathracare_provider/features/auth/presentation/screens/login_screen.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';

class FakeAuthRepository implements AuthRepository {
  bool sendOtpSuccess = true;
  String sendOtpMessage = 'OTP generated successfully';
  bool verifyOtpSuccess = true;
  String verifyOtpMessage = 'OTP verified successfully';
  String? lastSentPhone;
  String? lastVerifiedPhone;
  String? lastVerifiedOtp;

  @override
  Future<SendOtpResponse> sendOtp(String phoneNumber) async {
    lastSentPhone = phoneNumber;
    return SendOtpResponse(
      success: sendOtpSuccess,
      message: sendOtpMessage,
      expiresIn: 300,
    );
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(String phoneNumber, String otp) async {
    lastVerifiedPhone = phoneNumber;
    lastVerifiedOtp = otp;
    if (verifyOtpSuccess) {
      await AuthSession.instance.saveAuthData(
        token: 'test_token_123',
        tokenType: 'Bearer',
        provider:
            ProviderDataModel(id: 1, mobile: phoneNumber, status: 'INCOMPLETE'),
      );
      return VerifyOtpResponse(
        success: true,
        message: verifyOtpMessage,
        token: 'test_token_123',
        tokenType: 'Bearer',
        provider:
            ProviderDataModel(id: 1, mobile: phoneNumber, status: 'INCOMPLETE'),
      );
    } else {
      return VerifyOtpResponse(
        success: false,
        message: verifyOtpMessage,
      );
    }
  }

  @override
  Future<ProviderDataModel?> getCurrentProvider() async =>
      AuthSession.instance.provider;

  @override
  Future<AuthUserModel?> getCurrentUser() async => null;

  @override
  Future<void> logout() async {
    await AuthSession.instance.clearSession();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final Map<String, String> mockSecureStorage = {};

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (MethodCall methodCall) async {
        final Map<dynamic, dynamic>? args =
            methodCall.arguments as Map<dynamic, dynamic>?;
        final String? key = args?['key'] as String?;

        switch (methodCall.method) {
          case 'read':
            return mockSecureStorage[key];
          case 'write':
            final String? value = args?['value'] as String?;
            if (key != null && value != null) {
              mockSecureStorage[key] = value;
            }
            return null;
          case 'delete':
            if (key != null) {
              mockSecureStorage.remove(key);
            }
            return null;
          case 'deleteAll':
            mockSecureStorage.clear();
            return null;
          default:
            return null;
        }
      },
    );
  });

  setUp(() async {
    mockSecureStorage.clear();
    await AuthSession.instance.clearSession();
  });

  Widget createWidgetUnderTest(FakeAuthRepository repo) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        routes: {
          AppRouter.login: (_) => const LoginScreen(),
          AppRouter.businessType: (_) =>
              const Scaffold(body: Text('Business Type Onboarding Screen')),
        },
        home: const LoginScreen(),
      ),
    );
  }

  testWidgets('Social login section is completely removed from LoginScreen',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    expect(find.text('or login with'), findsNothing);
    expect(find.text('Google'), findsNothing);
    expect(find.text('Gmail'), findsNothing);
  });

  testWidgets(
      'Initial state displays mobile field and SEND OTP button, OTP input is hidden',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('SEND OTP'), findsOneWidget);
    expect(find.byType(OtpInputFields), findsNothing);
    expect(find.text('Enter the OTP'), findsNothing);
  });

  testWidgets(
      'Validation error prevents OTP reveal when mobile number is invalid',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Tap SEND OTP with empty field
    await tester.tap(find.text('SEND OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your mobile number'), findsOneWidget);
    expect(find.byType(OtpInputFields), findsNothing);
  });

  testWidgets(
      'Successful Send OTP displays OTP input on the same screen and changes button to VERIFY OTP',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Enter 10-digit mobile number
    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.pumpAndSettle();

    // Tap SEND OTP
    await tester.tap(find.text('SEND OTP'));
    await tester.pumpAndSettle();

    // Verify OTP repo method was invoked with correct phone number
    expect(repo.lastSentPhone, '9876543210');

    // OTP section is now visible on the SAME screen
    expect(find.byType(OtpInputFields), findsOneWidget);
    expect(find.text('Enter the OTP'), findsOneWidget);
    expect(find.text('VERIFY OTP'), findsOneWidget);
    expect(find.text('Resend OTP'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);

    // Mobile number remains visible and prefilled
    expect(find.text('9876543210'), findsOneWidget);
  });

  testWidgets(
      'Tapping Change resets back to mobile input and hides OTP section',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Enter mobile and send OTP
    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.pumpAndSettle();
    await tester.tap(find.text('SEND OTP'));
    await tester.pumpAndSettle();

    expect(find.byType(OtpInputFields), findsOneWidget);

    // Tap Change
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    // OTP section is hidden and button reverts to SEND OTP
    expect(find.byType(OtpInputFields), findsNothing);
    expect(find.text('SEND OTP'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });

  testWidgets('Failed OTP verification shows error and does not navigate',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    repo.verifyOtpSuccess = false;
    repo.verifyOtpMessage = 'Invalid OTP entered. Please try again.';

    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Send OTP
    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.pumpAndSettle();
    await tester.tap(find.text('SEND OTP'));
    await tester.pumpAndSettle();

    // Clear SnackBar if any by pumping time
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Enter 6 digit OTP
    final otpFinder = find.descendant(
      of: find.byType(OtpInputFields),
      matching: find.byType(TextField),
    );
    for (int i = 0; i < 6; i++) {
      await tester.enterText(otpFinder.at(i), '${i + 1}');
    }
    await tester.pumpAndSettle();

    // Tap VERIFY OTP
    await tester.tap(find.text('VERIFY OTP'));
    await tester.pumpAndSettle();

    expect(repo.lastVerifiedOtp, '123456');
    expect(find.text('Invalid OTP entered. Please try again.'), findsOneWidget);
    // User is still on LoginScreen
    expect(find.text('VERIFY OTP'), findsOneWidget);
    expect(AuthSession.instance.isAuthenticated, false);
  });

  testWidgets(
      'Successful OTP verification persists token and navigates to onboarding screen',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakeAuthRepository();
    repo.verifyOtpSuccess = true;

    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Send OTP
    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.pumpAndSettle();
    await tester.tap(find.text('SEND OTP'));
    await tester.pumpAndSettle();

    // Clear SnackBar if any
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Enter 6 digit OTP
    final otpFinder = find.descendant(
      of: find.byType(OtpInputFields),
      matching: find.byType(TextField),
    );
    for (int i = 0; i < 6; i++) {
      await tester.enterText(otpFinder.at(i), '${i + 1}');
    }
    await tester.pumpAndSettle();

    // Tap VERIFY OTP
    await tester.tap(find.text('VERIFY OTP'));
    await tester.pumpAndSettle();

    // Verify authentication was saved
    expect(AuthSession.instance.isAuthenticated, true);
    expect(AuthSession.instance.token, 'test_token_123');
    // Navigated away from LoginScreen to BusinessTypeScreen
    expect(find.text('Business Type Onboarding Screen'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });
}
