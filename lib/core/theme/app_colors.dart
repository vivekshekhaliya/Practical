import 'package:flutter/material.dart';

/// Centralized color constants used throughout the app.
/// Avoids hardcoding hex values in individual screens.
class AppColors {
  AppColors._();

  // ── Primary palette ──────────────────────────────────────────
  static const Color primary = Color(0xFF1DA15B);
  static const Color primaryDark = Color(0xFF5A55CA);
  static const Color primaryLight = Color(0xFF8B83FF);

  // ── Gradient ─────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Semantic ─────────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color error = Color(0xFFEF5350);
  static const Color info = Color(0xFF42A5F5);

  // ── Neutrals ─────────────────────────────────────────────────
  static const Color surface = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E2C);
  static const Color cardDark = Color(0xFF2A2A3C);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color divider = Color(0xFFE5E7EB);
}
