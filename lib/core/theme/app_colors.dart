import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0071E3);
  static const Color primaryLight = Color(0xFF4AA3FF);
  static const Color primaryDark = Color(0xFF0058B8);
  static const Color accent = Color(0xFF0071E3);

  static const Color background = Color(0xFF0A0E15);
  static const Color surface = Color(0xFF121824);
  static const Color surfaceElevated = Color(0xFF1A2232);
  static const Color surfaceGlass = Color(0xE6121824);

  static const Color border = Color(0xFF283449);
  static const Color borderLight = Color(0xFF394965);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);

  // Light Mode colors
  static const Color lightBackground = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1F5F9);
  static const Color lightSurfaceGlass = Color(0xFAFFFFFF);

  static const Color lightBorder = Color(0xFFCBD5E1);
  static const Color lightBorderLight = Color(0xFF94A3B8);

  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF334155);
  static const Color lightTextMuted = Color(0xFF475569);

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF0071E3);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0071E3), Color(0xFF0071E3)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF121824), Color(0xFF121824)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightCardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

extension AppThemeContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get themeBackground =>
      isDarkMode ? AppColors.background : AppColors.lightBackground;
  Color get themeSurface =>
      isDarkMode ? AppColors.surface : AppColors.lightSurface;
  Color get themeSurfaceElevated =>
      isDarkMode ? AppColors.surfaceElevated : AppColors.lightSurfaceElevated;
  Color get themeBorder =>
      isDarkMode ? AppColors.border : AppColors.lightBorder;
  Color get themeBorderLight =>
      isDarkMode ? AppColors.borderLight : AppColors.lightBorderLight;
  Color get themeTextPrimary =>
      isDarkMode ? AppColors.textPrimary : AppColors.lightTextPrimary;
  Color get themeTextSecondary =>
      isDarkMode ? AppColors.textSecondary : AppColors.lightTextSecondary;
  Color get themeTextMuted =>
      isDarkMode ? AppColors.textMuted : AppColors.lightTextMuted;
  Color get themePrimaryText =>
      isDarkMode ? AppColors.primaryLight : AppColors.primaryDark;
  Color get themeSuccess =>
      isDarkMode ? const Color(0xFF34D399) : const Color(0xFF047857);
  Color get themeWarning =>
      isDarkMode ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
  Color get themeError =>
      isDarkMode ? const Color(0xFFF87171) : const Color(0xFFB91C1C);
  LinearGradient get themeCardGradient =>
      isDarkMode ? AppColors.cardGradient : AppColors.lightCardGradient;
}
