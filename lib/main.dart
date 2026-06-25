import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/bar_brain_provider.dart';
import 'screens/main_screen.dart';
import 'screens/onboarding_screen.dart';

void main() {
  runApp(const BarBrainApp());
}

class BarBrainApp extends StatelessWidget {
  const BarBrainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BarBrainProvider(),
      child: MaterialApp(
        title: 'BarBrain',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0A0A0B),
          colorScheme: const ColorScheme.dark(
            surface: Color(0xFF141416),
            primary: Color(0xFFC9A84C),
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: Color(0xFF141416),
          ),
        ),
        home: const _AppEntryPoint(),
      ),
    );
  }
}

class _AppEntryPoint extends StatelessWidget {
  const _AppEntryPoint();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: SharedPreferences.getInstance()
          .then((p) => p.getBool('bb_onboarded') ?? false),
      builder: (_, snap) {
        if (!snap.hasData) {
          // Matches app background — invisible while loading
          return const Scaffold(
            backgroundColor: Color(0xFF0A0A0B),
          );
        }
        return snap.data! ? const MainScreen() : const OnboardingScreen();
      },
    );
  }
}
