import 'package:flutter/material.dart';
import 'screens/app_shell.dart';
import 'state/cart_store.dart';
import 'theme/app_theme.dart';

class MealGoApp extends StatelessWidget {
  const MealGoApp({super.key, required this.cartStore});
  final CartStore cartStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MealGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AppShell(cartStore: cartStore),
    );
  }
}
