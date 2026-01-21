import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:terapia_app/core/services/local_storage_service.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';

import 'features/home/screens/home_screen.dart';
import 'features/numerology/screens/numerology_input_screen.dart';
import 'features/numerology/screens/numerology_result_screen.dart';
import 'features/numerology/providers/numerology_provider.dart';
import 'features/grabovoi/screens/grabovoi_categories_screen.dart';
import 'features/grabovoi/screens/grabovoi_input_screen.dart';
import 'features/grabovoi/screens/grabovoi_protocol_screen.dart';
import 'features/grabovoi/providers/grabovoi_provider.dart';
import 'features/runas/providers/runas_provider.dart';
import 'features/runas/screens/runas_input_screen.dart';
import 'features/runas/screens/runas_result_screen.dart';
import 'firebase_options.dart'; // Run flutterfire configure to generate this

import 'features/chat/providers/chat_provider.dart';
import 'features/chat/repositories/chat_repository.dart';
import 'core/services/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await LocalStorageService().init();

  runApp(const TerapiaApp());
}

final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/numerology/input',
      builder: (context, state) => const NumerologyInputScreen(),
    ),
    GoRoute(
      path: '/numerology/result',
      builder: (context, state) => const NumerologyResultScreen(),
    ),
    GoRoute(
      path: '/grabovoi/categories',
      builder: (context, state) => const GrabovoiCategoriesScreen(),
    ),
    GoRoute(
      path: '/grabovoi/input',
      builder: (context, state) {
        final category = state.extra as String? ?? 'general';
        return GrabovoiInputScreen(category: category);
      },
    ),
    GoRoute(
      path: '/grabovoi/result',
      builder: (context, state) => const GrabovoiProtocolScreen(),
    ),
    GoRoute(
      path: '/runas/input',
      builder: (context, state) => const RunasInputScreen(),
    ),
    GoRoute(
      path: '/runas/result',
      builder: (context, state) => const RunasResultScreen(),
    ),
  ],
  redirect: (context, state) {
    // Simple mock auth guard
    // Real impl would check AuthProvider.user
    return null; 
  }
);

class TerapiaApp extends StatelessWidget {
  const TerapiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NumerologyProvider()),
        ChangeNotifierProvider(create: (_) => GrabovoiProvider()),
        ChangeNotifierProvider(create: (_) => RunasProvider()),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(
            ChatRepository(ApiClient()),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'TerapIA',
        theme: _buildTheme(),
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }

  ThemeData _buildTheme() {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.outfitTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}
