import 'package:flutter/material.dart';

/// Material 3 color scheme derived from the Stitch "Palm & Pomegranate"
/// design system tokens (FIDELITY variant, primary seed #2D6A4F).
///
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

  // ── Dark brand colors ─────────────────────────────────────────────
  static const darkPrimary = Color(0xFF95D4B3);
  static const darkOnPrimary = Color(0xFF003824);
  static const darkPrimaryContainer = Color(0xFF2D6A4F);
  static const darkOnPrimaryContainer = Color(0xFFA8E7C5);
  static const darkPrimaryFixed = Color(0xFFB1F0CE);
  static const darkPrimaryFixedDim = Color(0xFF95D4B3);
  static const darkOnPrimaryFixed = Color(0xFF002114);
  static const darkOnPrimaryFixedVariant = Color(0xFF0E5138);

  static const darkSecondary = Color(0xFFFFB4A1);
  static const darkOnSecondary = Color(0xFF5D1805);
  static const darkSecondaryContainer = Color(0xFF7F301B);
  static const darkOnSecondaryContainer = Color(0xFFFFA087);
  static const darkSecondaryFixed = Color(0xFFFFDBD2);
  static const darkSecondaryFixedDim = Color(0xFFFFB4A1);
  static const darkOnSecondaryFixed = Color(0xFF3C0800);
  static const darkOnSecondaryFixedVariant = Color(0xFF7C2E19);

  static const darkTertiary = Color(0xFF9FD1B8);
  static const darkOnTertiary = Color(0xFF023826);
  static const darkTertiaryContainer = Color(0xFF396853);
  static const darkOnTertiaryContainer = Color(0xFFB2E5CB);
  static const darkTertiaryFixed = Color(0xFFBBEED4);
  static const darkTertiaryFixedDim = Color(0xFF9FD1B8);
  static const darkOnTertiaryFixed = Color(0xFF002115);
  static const darkOnTertiaryFixedVariant = Color(0xFF1F4F3C);

  static const darkError = Color(0xFFFFB4AB);
  static const darkOnError = Color(0xFF690005);
  static const darkErrorContainer = Color(0xFF93000A);
  static const darkOnErrorContainer = Color(0xFFFFDAD6);

  static const darkSurface = Color(0xFF121416);
  static const darkOnSurface = Color(0xFFE2E2E5);
  static const darkSurfaceDim = Color(0xFF121416);
  static const darkSurfaceBright = Color(0xFF37393B);
  static const darkSurfaceVariant = Color(0xFF333537);
  static const darkOnSurfaceVariant = Color(0xFFBFC9C1);
  static const darkSurfaceTint = Color(0xFF95D4B3);
  static const darkSurfaceContainerLowest = Color(0xFF0C0E10);
  static const darkSurfaceContainerLow = Color(0xFF1A1C1E);
  static const darkSurfaceContainer = Color(0xFF1E2022);
  static const darkSurfaceContainerHigh = Color(0xFF282A2C);
  static const darkSurfaceContainerHighest = Color(0xFF333537);

  static const darkInverseSurface = Color(0xFFE2E2E5);
  static const darkOnInverseSurface = Color(0xFF2F3133);
  static const darkInversePrimary = Color(0xFF2C694E);

  static const darkOutline = Color(0xFF8A938C);
  static const darkOutlineVariant = Color(0xFF404943);

  static const darkBackground = Color(0xFF121416);
  static const darkOnBackground = Color(0xFFE2E2E5);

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

  // ── Dark ColorScheme ───────────────────────────────────────────────
  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    primaryContainer: darkPrimaryContainer,
    onPrimaryContainer: darkOnPrimaryContainer,
    primaryFixed: darkPrimaryFixed,
    primaryFixedDim: darkPrimaryFixedDim,
    onPrimaryFixed: darkOnPrimaryFixed,
    onPrimaryFixedVariant: darkOnPrimaryFixedVariant,
    secondary: darkSecondary,
    onSecondary: darkOnSecondary,
    secondaryContainer: darkSecondaryContainer,
    onSecondaryContainer: darkOnSecondaryContainer,
    secondaryFixed: darkSecondaryFixed,
    secondaryFixedDim: darkSecondaryFixedDim,
    onSecondaryFixed: darkOnSecondaryFixed,
    onSecondaryFixedVariant: darkOnSecondaryFixedVariant,
    tertiary: darkTertiary,
    onTertiary: darkOnTertiary,
    tertiaryContainer: darkTertiaryContainer,
    onTertiaryContainer: darkOnTertiaryContainer,
    tertiaryFixed: darkTertiaryFixed,
    tertiaryFixedDim: darkTertiaryFixedDim,
    onTertiaryFixed: darkOnTertiaryFixed,
    onTertiaryFixedVariant: darkOnTertiaryFixedVariant,
    error: darkError,
    onError: darkOnError,
    errorContainer: darkErrorContainer,
    onErrorContainer: darkOnErrorContainer,
    surface: darkSurface,
    onSurface: darkOnSurface,
    surfaceDim: darkSurfaceDim,
    surfaceBright: darkSurfaceBright,
    surfaceContainerLowest: darkSurfaceContainerLowest,
    surfaceContainerLow: darkSurfaceContainerLow,
    surfaceContainer: darkSurfaceContainer,
    surfaceContainerHigh: darkSurfaceContainerHigh,
    surfaceContainerHighest: darkSurfaceContainerHighest,
    onSurfaceVariant: darkOnSurfaceVariant,
    inverseSurface: darkInverseSurface,
    onInverseSurface: darkOnInverseSurface,
    inversePrimary: darkInversePrimary,
    outline: darkOutline,
    outlineVariant: darkOutlineVariant,
    surfaceTint: darkSurfaceTint,
  );
}
