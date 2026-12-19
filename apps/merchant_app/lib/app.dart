import 'package:flutter/material.dart';
import 'screens/merchant_auth_gate.dart';
import 'theme/merchant_theme.dart';
class MealGoMerchantApp extends StatelessWidget {
  const MealGoMerchantApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'MealGo Merchant', debugShowCheckedModeBanner: false,
    theme: MerchantTheme.light, home: const MerchantAuthGate(),
  );
}
