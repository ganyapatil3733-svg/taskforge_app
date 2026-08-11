import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF8E7CFF);

  // Background
  static const Color background = Color(0xFFF8F9FD);
  static const Color white = Colors.white;
  static const Color black = Color(0xFF1E1E1E);

  // Text
  static const Color textPrimary = Color(0xFF2D3142);
  static const Color textSecondary = Color(0xFF8D99AE);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color danger = Color(0xFFFF5252);

  // Card
  static const Color card = Colors.white;

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF6C63FF),
      Color(0xFF8E7CFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}