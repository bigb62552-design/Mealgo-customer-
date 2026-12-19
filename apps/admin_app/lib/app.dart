import 'package:flutter/material.dart';
import 'screens/admin_auth_gate.dart';

class MealGoAdminApp extends StatelessWidget {
  const MealGoAdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MealGo Admin',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE85D4A)),
      scaffoldBackgroundColor: const Color(0xFFFFF9F1),
    ),
    home: const AdminAuthGate(),
  );
}
