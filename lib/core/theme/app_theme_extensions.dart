import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Theme extension providing semantic, surface, border, and status color tokens
/// that adapt cleanly between light and dark themes.
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color surfaceSubtle;
  final Color surfaceElevated;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color brandPrimary;
  final Color brandPrimaryDark;
  final Color primarySoft;
  final Color onPrimarySoft;
  final Color secondarySoft;
  final Color onSecondarySoft;
  final Color success;
  final Color successSoft;
  final Color onSuccessSoft;
  final Color warning;
  final Color warningSoft;
  final Color onWarningSoft;
  final Color error;
  final Color errorSoft;
  final Color onErrorSoft;
  final Color info;
  final Color infoSoft;
  final Color onInfoSoft;
  final Color shadow;

  const AppColorTokens({
    required this.surfaceSubtle,
    required this.surfaceElevated,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brandPrimary,
    required this.brandPrimaryDark,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.secondarySoft,
    required this.onSecondarySoft,
    required this.success,
    required this.successSoft,
    required this.onSuccessSoft,
    required this.warning,
    required this.warningSoft,
    required this.onWarningSoft,
    required this.error,
    required this.errorSoft,
    required this.onErrorSoft,
    required this.info,
    required this.infoSoft,
    required this.onInfoSoft,
    required this.shadow,
  });

  /// Intentional light-mode design tokens.
  static const AppColorTokens light = AppColorTokens(
    surfaceSubtle: AppColors.surfaceSubtleLight,
    surfaceElevated: AppColors.surfaceLight,
    border: AppColors.border,
    divider: AppColors.divider,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    brandPrimary: AppColors.primary,
    brandPrimaryDark: AppColors.primaryDark,
    primarySoft: AppColors.primaryLight,
    onPrimarySoft: AppColors.primaryDark,
    secondarySoft: AppColors.secondaryLight,
    onSecondarySoft: AppColors.secondary,
    success: AppColors.success,
    successSoft: AppColors.successLight,
    onSuccessSoft: AppColors.primaryDark,
    warning: Color(0xFFB45309),
    warningSoft: AppColors.warningLight,
    onWarningSoft: Color(0xFF92400E),
    error: AppColors.error,
    errorSoft: AppColors.errorLight,
    onErrorSoft: AppColors.error,
    info: AppColors.info,
    infoSoft: AppColors.infoLight,
    onInfoSoft: Color(0xFF1D4ED8),
    shadow: Color(0x0D0F172A),
  );

  /// Intentional dark-mode design tokens.
  static const AppColorTokens dark = AppColorTokens(
    surfaceSubtle: AppColors.surfaceSubtleDark,
    surfaceElevated: AppColors.surfaceElevatedDark,
    border: AppColors.borderDark,
    divider: AppColors.dividerDark,
    textPrimary: AppColors.textLight,
    textSecondary: AppColors.textSecondaryDark,
    textMuted: AppColors.textMutedDark,
    brandPrimary: AppColors.primaryDarkSurface,
    brandPrimaryDark: AppColors.primary,
    primarySoft: AppColors.primaryContainerDark,
    onPrimarySoft: Color(0xFF7EEAB8),
    secondarySoft: AppColors.secondaryContainerDark,
    onSecondarySoft: Color(0xFF9CC5FF),
    success: AppColors.successDark,
    successSoft: AppColors.successContainerDark,
    onSuccessSoft: Color(0xFF86EFAC),
    warning: AppColors.warningDark,
    warningSoft: AppColors.warningContainerDark,
    onWarningSoft: Color(0xFFFDE68A),
    error: AppColors.errorDark,
    errorSoft: AppColors.errorContainerDark,
    onErrorSoft: Color(0xFFFCA5A5),
    info: AppColors.infoDark,
    infoSoft: AppColors.infoContainerDark,
    onInfoSoft: Color(0xFF93C5FD),
    shadow: Color(0x40000000),
  );

  @override
  AppColorTokens copyWith({
    Color? surfaceSubtle,
    Color? surfaceElevated,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brandPrimary,
    Color? brandPrimaryDark,
    Color? primarySoft,
    Color? onPrimarySoft,
    Color? secondarySoft,
    Color? onSecondarySoft,
    Color? success,
    Color? successSoft,
    Color? onSuccessSoft,
    Color? warning,
    Color? warningSoft,
    Color? onWarningSoft,
    Color? error,
    Color? errorSoft,
    Color? onErrorSoft,
    Color? info,
    Color? infoSoft,
    Color? onInfoSoft,
    Color? shadow,
  }) {
    return AppColorTokens(
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandPrimaryDark: brandPrimaryDark ?? this.brandPrimaryDark,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimarySoft: onPrimarySoft ?? this.onPrimarySoft,
      secondarySoft: secondarySoft ?? this.secondarySoft,
      onSecondarySoft: onSecondarySoft ?? this.onSecondarySoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      onSuccessSoft: onSuccessSoft ?? this.onSuccessSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      onWarningSoft: onWarningSoft ?? this.onWarningSoft,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      onErrorSoft: onErrorSoft ?? this.onErrorSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      onInfoSoft: onInfoSoft ?? this.onInfoSoft,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandPrimaryDark: Color.lerp(
        brandPrimaryDark,
        other.brandPrimaryDark,
        t,
      )!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      onPrimarySoft: Color.lerp(onPrimarySoft, other.onPrimarySoft, t)!,
      secondarySoft: Color.lerp(secondarySoft, other.secondarySoft, t)!,
      onSecondarySoft: Color.lerp(onSecondarySoft, other.onSecondarySoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      onSuccessSoft: Color.lerp(onSuccessSoft, other.onSuccessSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      onWarningSoft: Color.lerp(onWarningSoft, other.onWarningSoft, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      onErrorSoft: Color.lerp(onErrorSoft, other.onErrorSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      onInfoSoft: Color.lerp(onInfoSoft, other.onInfoSoft, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

/// Convenience accessors on [BuildContext] for theme tokens and styles.
extension AppThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Returns the registered [AppColorTokens], falling back safely if a widget
  /// is rendered inside an unconfigured [MaterialApp] (e.g. isolated tests).
  AppColorTokens get appColors {
    final ext = Theme.of(this).extension<AppColorTokens>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? AppColorTokens.dark
        : AppColorTokens.light;
  }
}
