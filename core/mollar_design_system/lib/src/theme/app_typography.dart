import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography system derived from the Stitch design tokens.
///
/// - Headlines/Titles: Plus Jakarta Sans
/// - Body/Labels: Manrope
///
/// Uses google_fonts so fonts are fetched automatically at runtime
/// (similar to how Compose downloads from fonts.google.com).
abstract final class AppTypography {
  static TextTheme get textTheme {
    final headline = GoogleFonts.plusJakartaSansTextTheme();
    final body = GoogleFonts.manropeTextTheme();

    return TextTheme(
      // ── Display ──────────────────────────────────────────
      displayLarge: headline.displayLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      displayMedium: headline.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      displaySmall: headline.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),

      // ── Headline ─────────────────────────────────────────
      headlineLarge: headline.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: headline.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: headline.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),

      // ── Title ────────────────────────────────────────────
      titleLarge: headline.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleMedium: headline.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleSmall: headline.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),

      // ── Body ─────────────────────────────────────────────
      bodyLarge: body.bodyLarge?.copyWith(
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontWeight: FontWeight.w400,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontWeight: FontWeight.w400,
      ),

      // ── Label ────────────────────────────────────────────
      labelLarge: body.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontWeight: FontWeight.w500,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
