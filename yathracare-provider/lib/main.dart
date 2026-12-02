import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/theme/app_theme.dart';

class AppHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) {
        return host.contains('relaxplzz.com') ||
            host == 'localhost' ||
            host == '10.0.2.2' ||
            host == '127.0.0.1';
      };
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = AppHttpOverrides();
  await AuthSession.instance.init();

  runApp(
    const ProviderScope(
      child: YathraCareProviderApp(),
    ),
  );
}

class YathraCareProviderApp extends StatelessWidget {
  const YathraCareProviderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppRouter.navigatorKey,
      title: 'Yatra Care Service Provider',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppRouter.resolveInitialRoute(),
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
