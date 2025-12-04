import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryRed = Color(0xFFB2453E);
  static const Color warmYellow = Color(0xFFF7D97B);
  static const Color lightBackground = Color(0xFFFFFBF2);
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }
}