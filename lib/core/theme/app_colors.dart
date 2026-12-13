import 'package:flutter/material.dart';

/// DigiCalc brand and semantic color tokens.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF4338CA);
  static const Color primarySoft = Color(0xFFE0E7FF);
  static const Color accent = Color(0xFF38BDF8);
  static const Color accentDark = Color(0xFF0284C7);

  // Light surfaces
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Dark surfaces
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF111827);
  static const Color surfaceVariantDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);

  // Text
  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Category accents for analytics & study
  static const Color categorySocial = Color(0xFFEC4899);
  static const Color categoryProductivity = Color(0xFF6366F1);
  static const Color categoryEducation = Color(0xFF10B981);
  static const Color categoryEntertainment = Color(0xFFF59E0B);
  static const Color categoryGaming = Color(0xFF8B5CF6);
}
