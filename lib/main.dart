import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'home.dart';
import 'login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusSecondHandApp());
}

/// Emerald green + slate gray campus theme.
class AppColors {
  static const emerald = Color(0xFF10B981);
  static const emeraldDark = Color(0xFF047857);
  static const slate = Color(0xFF334155);
  static const slateLight = Color(0xFF64748B);
  static const background = Color(0xFFF1F5F9);
}

class CampusSecondHandApp extends StatelessWidget {
  const CampusSecondHandApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.emerald,
      secondary: const Color(0xFF0EA5A4),
      surface: Colors.white,
      onPrimary: Colors.white,
      onSurface: AppColors.slate,
    );

    return FutureBuilder<AppState>(
      future: AppState.load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: CircularProgressIndicator(
                  color: colorScheme.primary,
                ),
              ),
            ),
          );
        }
        final state = snapshot.data!;
        return ChangeNotifierProvider<AppState>.value(
          value: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Campus Second Hand',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: colorScheme,
              scaffoldBackgroundColor: AppColors.background,
              textTheme: ThemeData.light().textTheme.apply(
                    bodyColor: AppColors.slate,
                    displayColor: AppColors.slate,
                  ),
              appBarTheme: const AppBarTheme(
                elevation: 0,
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                centerTitle: false,
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                color: Colors.white.withValues(alpha: 0.92),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.emerald, width: 2),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            home: const AuthGate(),
          ),
        );
      },
    );
  }
}

/// Routes between login, welcome, and home based on session + welcome flag.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (!state.isLoggedIn) {
          return const LoginScreen();
        }
        final email = state.currentUserEmail!;
        if (!state.hasSeenWelcome(email)) {
          return WelcomeGuideScreen(email: email);
        }
        return const HomeScreen();
      },
    );
  }
}
