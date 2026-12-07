import 'package:flutter/material.dart';

/// REVOI Admin Dashboard Color Tokens — Single Source of Truth (Light & Dark).
/// Aligned with the REVOI mobile app palette: Deep Crimson × Rich Blue-Black.
class AppColors {
  AppColors._();

  // ── Brand / Accent ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFC0132A);
  static const Color primaryLight = Color(0xFFE11D48);
  static const Color primaryDark = Color(0xFF880D1E);
  static const Color secondary = Color(0xFF2563EB);

  // ── Semantic Status ───────────────────────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // ── Common ────────────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
  static const Color star = Color(0xFFF59E0B);

  // ── Light Mode Tokens ─────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSidebar = Color(0xFF111318);
  static const Color lightTextPrimary = Color(0xFF111318);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextDisabled = Color(0xFF94A3B8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightDivider = Color(0xFFE2E8F0);
  static const Color lightShadow = Color(0x140F172A);

  // ── Dark Mode Tokens ──────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0B0E14);
  static const Color darkSurface = Color(0xFF121620);
  static const Color darkCard = Color(0xFF171C28);
  static const Color darkSidebar = Color(0xFF0F131C);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextDisabled = Color(0xFF475569);
  static const Color darkBorder = Color(0xFF242B3D);
  static const Color darkDivider = Color(0xFF1F2636);
  static const Color darkShadow = Color(0x40000000);

  // ── Chart Series Palette ──────────────────────────────────────────────────
  static const List<Color> chartPalette = [
    primaryLight,
    secondary,
    success,
    warning,
    info,
  ];
}

/// Theme-aware color palette accessed via `context.colors`.
class AppColorPalette extends ThemeExtension<AppColorPalette> {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color card;
  final Color sidebar;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color border;
  final Color divider;
  final Color shadow;

  const AppColorPalette({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.card,
    required this.sidebar,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.divider,
    required this.shadow,
  });

  static const AppColorPalette light = AppColorPalette(
    primary: AppColors.primary,
    primaryLight: AppColors.primaryLight,
    primaryDark: AppColors.primaryDark,
    secondary: AppColors.secondary,
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    card: AppColors.lightCard,
    sidebar: AppColors.lightSidebar,
    success: AppColors.success,
    warning: AppColors.warning,
    error: AppColors.error,
    info: AppColors.info,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textDisabled: AppColors.lightTextDisabled,
    border: AppColors.lightBorder,
    divider: AppColors.lightDivider,
    shadow: AppColors.lightShadow,
  );

  static const AppColorPalette dark = AppColorPalette(
    primary: AppColors.primaryLight,
    primaryLight: AppColors.primaryLight,
    primaryDark: AppColors.primary,
    secondary: AppColors.secondary,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    card: AppColors.darkCard,
    sidebar: AppColors.darkSidebar,
    success: AppColors.success,
    warning: AppColors.warning,
    error: AppColors.error,
    info: AppColors.info,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textDisabled: AppColors.darkTextDisabled,
    border: AppColors.darkBorder,
    divider: AppColors.darkDivider,
    shadow: AppColors.darkShadow,
  );

  @override
  AppColorPalette copyWith({
    Color? primary,
    Color? primaryLight,
    Color? primaryDark,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? card,
    Color? sidebar,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? divider,
    Color? shadow,
  }) {
    return AppColorPalette(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      sidebar: sidebar ?? this.sidebar,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColorPalette lerp(ThemeExtension<AppColorPalette>? other, double t) {
    if (other is! AppColorPalette) return this;
    return AppColorPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColorPalette get colors =>
      Theme.of(this).extension<AppColorPalette>() ?? AppColorPalette.dark;
}
