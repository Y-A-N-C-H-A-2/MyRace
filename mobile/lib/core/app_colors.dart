import 'package:flutter/material.dart';

/// Centralized color tokens from DESIGN_SPEC.md. Never hardcode hex values
/// in widgets — reference these instead.
class AppColors {
  AppColors._();

  static const bg = Color(0xFFFFF7ED);
  static const text = Color(0xFF3B2313);
  static const textMuted = Color(0xFFA2846A);
  static const textMuted2 = Color(0xFFB49A80);
  static const textMuted3 = Color(0xFFC9B49C);
  static const chevronMuted = Color(0xFFC9A97E);

  static const primary = Color(0xFFFF6B35);
  static const primaryGradientStart = Color(0xFFFFB627);
  static const primaryLight = Color(0xFFFFF1E0);
  static const primaryLightText = Color(0xFFE0641F);

  static const purple = Color(0xFF7C3AED);
  static const purpleDark = Color(0xFF5B21B6);
  static const purpleLight = Color(0xFFF1E8FF);
  static const purpleLightText = Color(0xFF6B5590);

  static const success = Color(0xFF2FB78E);
  static const successLight = Color(0xFFEAF7EF);
  static const danger = Color(0xFFE8506B);

  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFF4E7D7);
  static const borderStrong = Color(0xFFFFD9AE);
  static const borderStrongAlt = Color(0xFFFFB627);
  static const rowYouBg = Color(0xFFFFF1E0);

  // Race / category tile colors (from API_CONTRACT.md defaults).
  static const stepsTile = Color(0xFFFFF1E0);
  static const pagesTile = Color(0xFFF1E8FF);
  static const gymTile = Color(0xFFFFF3D6);
  static const mixedTile = Color(0xFFEAF7EF);

  // Connected app tile colors.
  static const appleHealthTile = Color(0xFFFDECEF);
  static const googleFitTile = Color(0xFFEAF3FE);
  static const stravaTile = Color(0xFFFFF1E0);

  /// Soft card shadow: 0 6px 18px rgba(59,35,19,.06)
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: text.withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  /// Lighter card shadow variant used on tighter rows: 0 4px 12-14px rgba(59,35,19,.05)
  static List<BoxShadow> rowShadow = [
    BoxShadow(
      color: text.withValues(alpha: 0.05),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];

  /// Primary button glow: 0 6px 16px rgba(255,107,53,.35)
  static List<BoxShadow> primaryButtonShadow = [
    BoxShadow(
      color: primary.withValues(alpha: 0.35),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  /// Stronger CTA glow used on the big gradient "Create race" button.
  static List<BoxShadow> ctaButtonShadow = [
    BoxShadow(
      color: primary.withValues(alpha: 0.4),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE9D2), Color(0xFFFFDDBB)],
  );

  static const xpGradient = LinearGradient(
    colors: [primaryGradientStart, primary],
  );

  static const ctaGradient = LinearGradient(
    colors: [Color(0xFFFF8A3D), primary],
  );

  static const raceHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A3D), primary, Color(0xFFE8501F)],
    stops: [0.0, 0.55, 1.0],
  );

  static const podiumGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [purple, purpleDark],
    stops: [0.0, 0.7],
  );

  static const logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGradientStart, primary],
  );
}
