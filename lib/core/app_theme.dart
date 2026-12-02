import 'package:flutter/material.dart';

/// Paleta inspirada em lojas de jogos (Steam / Epic Games).
class AppColors {
  static const Color bg = Color(0xFF0B0E13);
  static const Color surface = Color(0xFF12161D);
  static const Color card = Color(0xFF1A1F28);
  static const Color cardHover = Color(0xFF222A37);
  static const Color border = Color(0xFF2A3240);
  static const Color accent = Color(0xFF1A9FFF);
  static const Color accentDark = Color(0xFF0B5FAE);
  static const Color play = Color(0xFF6AA121);
  static const Color gold = Color(0xFFFFC94D);
  static const Color danger = Color(0xFFE5484D);
  static const Color textPrimary = Color(0xFFF2F5F9);
  static const Color textSecondary = Color(0xFF9AA6B8);
}

class AppTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.accent,
      onPrimary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: AppColors.border,
    );
  }
}
