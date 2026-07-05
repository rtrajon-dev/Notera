import 'package:flutter/material.dart';

/// Central color palette. Keeping colors in one place (as energiebeemobile
/// does) makes theming and future dark-mode tweaks trivial.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF4C6FFF);
  static const Color primaryDark = Color(0xFF3B57CC);

  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Colors.white;

  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF6B7280);

  static const Color danger = Color(0xFFE5484D);
  static const Color divider = Color(0xFFE5E7EB);
}
