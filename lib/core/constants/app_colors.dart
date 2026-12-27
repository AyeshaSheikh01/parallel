import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B0B14);
  static const Color secondaryBackground = Color(0xFF131322);
  static const Color cardBackground = Color(0xFF1A1930);
  static const Color elevatedSurface = Color(0xFF21203B);

  static const Color primaryAccent = Color(0xFF9275FF);
  static const Color secondaryAccent = Color(0xFF6C8CFF);

  static const Color primaryText = Color(0xFFFFFFFF);
  static const Color secondaryText = Color(0xFFA5A3B5);
  static const Color mutedText = Color(0xFF6E6C80);

  static const Color borderSubtle = Color(0xFF2A2945);
  static const Color borderAccent = Color(0x4D9275FF);

  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryAccent, secondaryAccent],
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x229275FF),
      Color(0x146C8CFF),
      Color(0x001A1930),
    ],
  );
}
