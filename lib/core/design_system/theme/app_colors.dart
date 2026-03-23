import 'package:flutter/material.dart';

/// Material 3 color scheme derived from the Stitch design tokens.
///
/// Maps directly to the Tailwind config in the Stitch HTML prototype.
/// Primary = forest green, Secondary = warm terracotta.
abstract final class AppColors {
  // ── Core brand colors ──────────────────────────────────────────────
  static const primary = Color(0xFF0F5238);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF2D6A4F);
  static const onPrimaryContainer = Color(0xFFA8E7C5);
  static const primaryFixed = Color(0xFFB1F0CE);
  static const primaryFixedDim = Color(0xFF95D4B3);
  static const onPrimaryFixed = Color(0xFF002114);
  static const onPrimaryFixedVariant = Color(0xFF0E5138);

  static const secondary = Color(0xFF9A442D);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFC9174);
  static const onSecondaryContainer = Color(0xFF742814);
  static const secondaryFixed = Color(0xFFFFDBD2);
  static const secondaryFixedDim = Color(0xFFFFB4A1);
  static const onSecondaryFixed = Color(0xFF3C0800);
  static const onSecondaryFixedVariant = Color(0xFF7C2E19);

  static const tertiary = Color(0xFF20503D);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF396853);
  static const onTertiaryContainer = Color(0xFFB2E5CB);
  static const tertiaryFixed = Color(0xFFBBEED4);
  static const tertiaryFixedDim = Color(0xFF9FD1B8);
  static const onTertiaryFixed = Color(0xFF002115);
  static const onTertiaryFixedVariant = Color(0xFF1F4F3C);

  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // ── Surfaces ───────────────────────────────────────────────────────
  static const surface = Color(0xFFF8F9FA);
  static const onSurface = Color(0xFF191C1D);
  static const surfaceDim = Color(0xFFD9DADB);
  static const surfaceBright = Color(0xFFF8F9FA);
  static const surfaceVariant = Color(0xFFE1E3E4);
  static const onSurfaceVariant = Color(0xFF404943);
  static const surfaceTint = Color(0xFF2C694E);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF3F4F5);
  static const surfaceContainer = Color(0xFFEDEEEF);
  static const surfaceContainerHigh = Color(0xFFE7E8E9);
  static const surfaceContainerHighest = Color(0xFFE1E3E4);

  static const inverseSurface = Color(0xFF2E3132);
  static const onInverseSurface = Color(0xFFF0F1F2);
  static const inversePrimary = Color(0xFF95D4B3);

  // ── Outline ────────────────────────────────────────────────────────
  static const outline = Color(0xFF707973);
  static const outlineVariant = Color(0xFFBFC9C1);

  static const background = Color(0xFFF8F9FA);
  static const onBackground = Color(0xFF191C1D);

  // ── Light ColorScheme ──────────────────────────────────────────────
  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryFixed: primaryFixed,
    primaryFixedDim: primaryFixedDim,
    onPrimaryFixed: onPrimaryFixed,
    onPrimaryFixedVariant: onPrimaryFixedVariant,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    secondaryFixed: secondaryFixed,
    secondaryFixedDim: secondaryFixedDim,
    onSecondaryFixed: onSecondaryFixed,
    onSecondaryFixedVariant: onSecondaryFixedVariant,
    tertiary: tertiary,
    onTertiary: onTertiary,
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer,
    tertiaryFixed: tertiaryFixed,
    tertiaryFixedDim: tertiaryFixedDim,
    onTertiaryFixed: onTertiaryFixed,
    onTertiaryFixedVariant: onTertiaryFixedVariant,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: surface,
    onSurface: onSurface,
    surfaceDim: surfaceDim,
    surfaceBright: surfaceBright,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
    onSurfaceVariant: onSurfaceVariant,
    inverseSurface: inverseSurface,
    onInverseSurface: onInverseSurface,
    inversePrimary: inversePrimary,
    outline: outline,
    outlineVariant: outlineVariant,
    surfaceTint: surfaceTint,
  );
}
