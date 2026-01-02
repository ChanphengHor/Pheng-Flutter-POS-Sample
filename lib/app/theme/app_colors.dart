import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF092A46);
  static const Color overlay = Color(0x80000000);
  static const Color backgroundColor = Color(0xFFECEFF5);
  static const Color colorF9F9F9 = Color(0xFFF9F9F9);
  static const Color colorE5E3E3 = Color(0xFFE5E3E3);
  static const Color colorFFFFFF = Color(0xFFFFFFFF);
  static const Color colorCACACA = Color(0xFFCACACA);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6200EE), Color(0xFF03DAC6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}