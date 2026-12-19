import 'package:flutter/material.dart';
import 'screens/rider_auth_gate.dart';

class MealGoRiderApp extends StatelessWidget {
  const MealGoRiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    const coral = Color(0xFFE85D4A);
    return MaterialApp(
      title: 'MealGo Rider',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF9F1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: coral,
          primary: coral,
          surface: const Color(0xFFFFF9F1),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFF9F1),
          foregroundColor: Color(0xFF191919),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: const RiderAuthGate(),
    );
  }
}
