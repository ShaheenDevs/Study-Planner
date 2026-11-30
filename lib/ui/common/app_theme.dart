import 'package:flutter/material.dart';

import 'app_colors.dart';

class StudyPlannerTheme {
  StudyPlannerTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: kcPrimary,
      brightness: Brightness.light,
      surface: kcSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: kcBackground,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: kcInk,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineMedium: TextStyle(
          color: kcInk,
          fontSize: 23,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(
          color: kcInk,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: kcInk, fontSize: 15),
        bodyMedium: TextStyle(color: kcMuted, fontSize: 13),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: kcInk,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
