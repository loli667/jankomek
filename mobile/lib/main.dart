import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/mood_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/self_check_provider.dart';
import 'screens/home/main_shell.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/mood/mood_screen.dart';
import 'screens/therapy/therapy_screen.dart';
import 'screens/crisis/crisis_screen.dart';
import 'screens/library/library_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/personalize_screen.dart';
import 'screens/onboarding/splash_screen.dart';

void main() {
  runApp(const JanKomekApp());
}

class JanKomekApp extends StatelessWidget {
  const JanKomekApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MoodProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => SelfCheckProvider()),
      ],
      child: MaterialApp(
        title: 'JanKomek',
        theme: buildAppTheme(),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const RootRouter(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/personalize': (context) => const PersonalizeScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/chat': (context) => const ChatScreen(),
          '/mood': (context) => const MoodScreen(),
          '/therapy': (context) => const TherapyScreen(),
          '/crisis': (context) => const CrisisScreen(),
          '/library': (context) => const LibraryScreen(),
        },
      ),
    );
  }
}

class RootRouter extends StatelessWidget {
  const RootRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.initialized) {
      return const SplashScreen();
    }
    if (auth.needsOnboarding) {
      return const PersonalizeScreen();
    }
    if (auth.isAuthenticated) {
      return const MainShell();
    }
    return const LoginScreen();
  }
}
