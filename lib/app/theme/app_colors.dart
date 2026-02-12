import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF1C4D8D);
  static const Color primaryDark = Color(0xFF0F2854);
  static const Color color6AAFEB = Color(0xFFBDE8F5);
  static const Color overlay = Color(0x80000000);
  static const Color backgroundColor = Color(0xFFECEFF5);
  static const Color colorF9F9F9 = Color(0xFFF9F9F9);
  static const Color colorE5E3E3 = Color(0xFFE5E3E3);
  static const Color colorFFFFFF = Color(0xFFFFFFFF);
  static const Color colorCACACA = Color(0xFFCACACA);
  static final Color colorPrimary90 = primary.withValues(alpha: 0.9);
  static const Color colorF6F7F9 = Color(0xFFF6F7F9);
  static const Color colorF6F7F990 = Color(0xE6F6F7F9);
  static const Color colorTextBlack = Color(0xFF333333);
  static const Color colorAdmin = Color(0xFF2E8C01);
  static const Color colorStaff = Color(0xFFBC7300);
  static const Color colorCashier = Color(0xFF4988C4);
  static const Color colorOrange= Color(0xFFFF9C03);
  static const Color colorDarkOrange= Color(0xFFA66500);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6200EE), Color(0xFF03DAC6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}