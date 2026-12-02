import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/providers/theme_provider.dart';
import 'package:yathra_care/core/theme/app_theme.dart';
import 'package:yathra_care/features/auth/presentation/screens/login_screen.dart';
import 'package:yathra_care/features/home/presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await AuthSession.instance.getToken();
  final bool isLoggedIn = token != null && token.isNotEmpty;

  runApp(
    ProviderScope(
      child: YathraCareApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class YathraCareApp extends ConsumerWidget {
  final bool isLoggedIn;
  const YathraCareApp({super.key, this.isLoggedIn = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Yathra Care',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
