import 'package:flutter/material.dart';
abstract final class MerchantTheme {
  static const coral = Color(0xFFFF6B4A);
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: coral, brightness: Brightness.light, surface: const Color(0xFFFFFAF6)),
    scaffoldBackgroundColor: const Color(0xFFFFFAF6),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFFFAF6), foregroundColor: Color(0xFF211E1D), elevation: 0),
    cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFF0E9E4)))),
  );
}
