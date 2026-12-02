import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/auth/data/auth_repository.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_response_models.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_state_model.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';

class MockAuthRepository implements AuthRepository {
  bool logoutCalled = false;

  @override
  Future<SendOtpResponse> sendOtp(String phoneNumber) async {
    return const SendOtpResponse(
        success: true, message: 'OTP Sent', otp: '123456');
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(String phoneNumber, String otp) async {
    return VerifyOtpResponse(
      success: true,
      message: 'Verified',
      token: 'jwt_mock_token_123',
      provider:
          ProviderDataModel(id: 42, mobile: phoneNumber, status: 'INCOMPLETE'),
    );
  }

  @override
  Future<ProviderDataModel?> getCurrentProvider() async {
    return AuthSession.instance.provider;
  }

  @override
  Future<AuthUserModel?> getCurrentUser() async {
    return null;
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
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

  group('AuthSession Persistence Tests', () {
    test('init() on empty storage results in unauthenticated state', () async {
      await AuthSession.instance.init();

      expect(AuthSession.instance.isAuthenticated, false);
      expect(AuthSession.instance.token, isNull);
      expect(AuthSession.instance.provider, isNull);
    });

    test(
        'saveAuthData() writes token and provider to storage and preserves across init()',
        () async {
      const provider = ProviderDataModel(
        id: 99,
        mobile: '9876543210',
        status: 'INCOMPLETE',
        businessType: 'mechanic',
      );

      await AuthSession.instance.saveAuthData(
        token: 'test_token_abc',
        tokenType: 'Bearer',
        provider: provider,
      );

      expect(AuthSession.instance.isAuthenticated, true);
      expect(AuthSession.instance.token, 'test_token_abc');
      expect(AuthSession.instance.provider?.id, 99);
      expect(AuthSession.instance.provider?.businessType, 'mechanic');

      // Simulate app restart: re-read from storage
      await AuthSession.instance.init();

      expect(AuthSession.instance.isAuthenticated, true);
      expect(AuthSession.instance.token, 'test_token_abc');
      expect(AuthSession.instance.provider?.id, 99);
      expect(AuthSession.instance.provider?.mobile, '9876543210');
      expect(AuthSession.instance.provider?.businessType, 'mechanic');
    });

    test('clearSession() wipes stored token and provider', () async {
      await AuthSession.instance.saveAuthData(
        token: 'temp_token',
        provider: const ProviderDataModel(id: 1, mobile: '1111111111'),
      );
      expect(AuthSession.instance.isAuthenticated, true);

      await AuthSession.instance.clearSession();

      expect(AuthSession.instance.isAuthenticated, false);
      expect(AuthSession.instance.token, isNull);
      expect(AuthSession.instance.provider, isNull);

      // Re-initialize to confirm storage is empty
      await AuthSession.instance.init();
      expect(AuthSession.instance.isAuthenticated, false);
    });
  });

  group('AppRouter Route Resolution Tests', () {
    test('Unauthenticated user routes to AppRouter.login', () {
      expect(AuthSession.instance.isAuthenticated, false);
      final route = AppRouter.resolveInitialRoute();
      expect(route, AppRouter.login);
    });

    test(
        'Authenticated user with incomplete status routes to business-type by default',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'valid_token',
        provider: const ProviderDataModel(
          id: 10,
          mobile: '9999999999',
          status: 'INCOMPLETE',
        ),
      );

      final route = AppRouter.resolveInitialRoute();
      expect(route, AppRouter.businessType);
    });

    test(
        'Authenticated user with incomplete mechanic routes to mechanic personal info',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'valid_token',
        provider: const ProviderDataModel(
          id: 10,
          mobile: '9999999999',
          status: 'INCOMPLETE',
          businessType: 'mechanic',
        ),
      );

      final route = AppRouter.resolveInitialRoute();
      expect(route, AppRouter.mechanicPersonalInfo);
    });

    test('Authenticated user with active mechanic routes to mechanic dashboard',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'valid_token',
        provider: const ProviderDataModel(
          id: 10,
          mobile: '9999999999',
          status: 'ACTIVE',
          businessType: 'mechanic',
        ),
      );

      final route = AppRouter.resolveInitialRoute();
      expect(route, AppRouter.mechanicDashboard);
    });

    test('Authenticated user with active driver routes to driver dashboard',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'valid_token',
        provider: const ProviderDataModel(
          id: 11,
          mobile: '8888888888',
          status: 'ACTIVE',
          businessType: 'driver',
        ),
      );

      final route = AppRouter.resolveInitialRoute();
      expect(route, AppRouter.driverDashboard);
    });

    test(
        'Authenticated user with verified status and other business type routes to dashboard',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'valid_token',
        provider: const ProviderDataModel(
          id: 12,
          mobile: '7777777777',
          status: 'VERIFIED',
          businessType: 'workshop',
        ),
      );

      final route = AppRouter.resolveInitialRoute();
      expect(route, AppRouter.dashboard);
    });
  });

  group('AuthNotifier State Hydration and Logout Tests', () {
    test('AuthNotifier hydrates initial state from existing AuthSession',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'hydrated_jwt_token',
        provider: const ProviderDataModel(
          id: 55,
          mobile: '9123456780',
          status: 'INCOMPLETE',
          businessType: 'driver',
        ),
      );

      final mockRepo = MockAuthRepository();
      final notifier = AuthNotifier(mockRepo);

      expect(notifier.state.status, AuthStatus.authenticated);
      expect(notifier.state.token, 'hydrated_jwt_token');
      expect(notifier.state.phoneNumber, '9123456780');
      expect(notifier.state.provider?.id, 55);
    });

    test(
        'AuthNotifier logout() clears repository and resets state to unauthenticated',
        () async {
      await AuthSession.instance.saveAuthData(
        token: 'token_to_logout',
        provider: const ProviderDataModel(id: 66, mobile: '9000000000'),
      );

      final mockRepo = MockAuthRepository();
      final notifier = AuthNotifier(mockRepo);
      expect(notifier.state.status, AuthStatus.authenticated);

      await notifier.logout();

      expect(mockRepo.logoutCalled, true);
      expect(notifier.state.status, AuthStatus.initial);
      expect(notifier.state.token, isNull);
      expect(AuthSession.instance.isAuthenticated, false);
      expect(AppRouter.resolveInitialRoute(), AppRouter.login);
    });
  });
}
