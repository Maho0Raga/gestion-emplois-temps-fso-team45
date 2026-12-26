import 'package:flutter/material.dart';

class AppTheme {
  // Couleur proche de l'identité de l'Université Mohammed Premier.
  static const Color umpMaroon = Color(0xFFA45D45);

  static ThemeData get lightTheme {
    final base = ColorScheme.fromSeed(
      seedColor: umpMaroon,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: base.copyWith(primary: umpMaroon),
      scaffoldBackgroundColor: const Color(0xFFF8F5F3),
      appBarTheme: AppBarTheme(
        backgroundColor: base.surface,
        foregroundColor: const Color(0xFF2F2523),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: umpMaroon, foregroundColor: Colors.white),
      ),
    );
  }
}
