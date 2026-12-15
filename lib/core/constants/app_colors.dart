import 'package:flutter/material.dart';

/// Centralized color palette for the Vehicle Pooling App.
///
/// Defines brand greens, neutral light/dark surfaces, accessible text inks,
/// and semantic status colors. Widgets should prefer `Theme.of(context)` or
/// `context.appColors` (via [AppColorTokens]) over direct light-only constants.
class AppColors {
  AppColors._();

  // Primary brand colors (Modern eco-mobility green)
  static const Color primary = Color(0xFF16A36A);
  static const Color primaryDark = Color(0xFF0F8052);
  static const Color primaryLight = Color(0xFFE6F6EF);
  static const Color primaryDarkSurface = Color(0xFF24C281);
  static const Color primaryContainerDark = Color(0xFF15382B);

  // Secondary accent colors (Mobility blue & warm highlight)
  static const Color secondary = Color(0xFF2563EB);
  static const Color secondaryLight = Color(0xFFEAF2FD);
  static const Color secondaryDarkSurface = Color(0xFF60A5FA);
  static const Color secondaryContainerDark = Color(0xFF1A2D45);
  static const Color accent = Color(0xFFF59E0B);

  // Neutral background & surface colors
  static const Color backgroundLight = Color(0xFFF7F8FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFF0F2F5);

  static const Color backgroundDark = Color(0xFF15191E);
  static const Color surfaceDark = Color(0xFF20262D);
  static const Color surfaceElevatedDark = Color(0xFF283039);
  static const Color surfaceSubtleDark = Color(0xFF1B2027);

  // Text colors
  static const Color textPrimary = Color(0xFF15191E);
  static const Color textSecondary = Color(0xFF57606A);
  static const Color textMuted = Color(0xFF8C959F);

  static const Color textLight = Color(0xFFF1F4F8);
  static const Color textSecondaryDark = Color(0xFFA0AAB5);
  static const Color textMutedDark = Color(0xFF76818D);

  // Status & semantic colors
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFE6F6EF);
  static const Color successDark = Color(0xFF22C55E);
  static const Color successContainerDark = Color(0xFF15382B);

  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningContainerDark = Color(0xFF3A2B12);

  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorContainerDark = Color(0xFF3D1C20);

  static const Color info = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFFDBEAFE);
  static const Color infoDark = Color(0xFF60A5FA);
  static const Color infoContainerDark = Color(0xFF182C47);

  // Borders and dividers
  static const Color border = Color(0xFFE2E6EC);
  static const Color divider = Color(0xFFECEFF3);
  static const Color borderDark = Color(0xFF323B46);
  static const Color dividerDark = Color(0xFF2A323C);
}
