import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography system derived from the Stitch design tokens.
///
/// - Headlines/Titles: Plus Jakarta Sans
/// - Body/Labels: Manrope
///
/// Fonts are bundled in `app/assets/fonts/` so the package resolves them
/// locally; runtime fetching stays disabled (see [configureOfflineFonts])
/// because the POS must operate without internet.
abstract final class AppTypography {
  /// Disables `google_fonts` runtime HTTP fetching. The bundled TTFs in
  /// `app/assets/fonts/` are picked up automatically; missing weights fall
  /// back to the platform default rather than blocking on the network.
  ///
  /// Call once at startup (before [textTheme] is read).
  static void configureOfflineFonts() {
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  static TextTheme get textTheme {
    // Use GoogleFonts.xxxTextTheme() with no base to avoid baking in
    // light-mode text colors. By leaving color null, Material 3 will
    // automatically tint every style with colorScheme.onSurface /
    // onSurfaceVariant so it adapts to both light and dark themes.
    final headlineStyle = GoogleFonts.plusJakartaSans();
    final bodyStyle = GoogleFonts.manrope();

    return TextTheme(
      // ── Display ──────────────────────────────────────────
      displayLarge: headlineStyle.copyWith(
        fontSize: 57,
        fontWeight: FontWeight.w800,
      ),
      displayMedium: headlineStyle.copyWith(
        fontSize: 45,
        fontWeight: FontWeight.w700,
      ),
      displaySmall: headlineStyle.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
      ),

      // ── Headline ─────────────────────────────────────────
      headlineLarge: headlineStyle.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: headlineStyle.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: headlineStyle.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),

      // ── Title ────────────────────────────────────────────
      titleLarge: headlineStyle.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: headlineStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: headlineStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),

      // ── Body ─────────────────────────────────────────────
      bodyLarge: bodyStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: bodyStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: bodyStyle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),

      // ── Label ────────────────────────────────────────────
      labelLarge: bodyStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: bodyStyle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: bodyStyle.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
