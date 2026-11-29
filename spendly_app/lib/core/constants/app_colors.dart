import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryNavy = Color(0xFF243B53);
  static const Color secondaryBlue = Color(0xFF5B8DEF);
  static const Color accentMint = Color(0xFF65C9A5);

  static const Color background = Color(0xFFF5F7FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE8EEF5);

  static const Color textPrimary = Color(0xFF243B53);
  static const Color textSecondary = Color(0xFF8291A5);

  static const Color danger = Color(0xFFE57373);
  static const Color warning = Color(0xFFF4B860);
  static const Color success = Color(0xFF65C9A5);

  static const Color blueTint = Color(0xFFEEF4FF);
  static const Color mintTint = Color(0xFFEDF9F4);
  static const Color warningTint = Color(0xFFFFF8EB);
  static const Color dangerTint = Color(0xFFFDEDED);
  static const Color navyTint = Color(0xFFEDF1F5);

  static Color fromHex(String hex, {Color fallback = secondaryBlue}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return fallback;
  }
}
