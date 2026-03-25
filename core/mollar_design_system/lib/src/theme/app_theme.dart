import 'package:flutter/material.dart';

import 'package:mollar_design_system/src/theme/app_colors.dart';
import 'package:mollar_design_system/src/theme/app_typography.dart';

/// Centralized theme configuration for the Mollar TPV application.
///
/// Think of this as your Compose `Theme { }` block — it assembles
/// the ColorScheme (app_colors) and TextTheme (app_typography) into
/// the final ThemeData that MaterialApp consumes.
///
/// Accepts an optional [screenWidth] to scale interactive elements
/// for larger TPV displays (tablets, desktops).
abstract final class AppTheme {
  static ThemeData light({double screenWidth = 0}) =>
      _build(AppColors.lightScheme, screenWidth);

  static ThemeData dark({double screenWidth = 0}) =>
      _build(AppColors.darkScheme, screenWidth);

  static ThemeData _build(ColorScheme colorScheme, double screenWidth) {
    final isLarge = screenWidth >= 600;
    final buttonPadding = isLarge
        ? const EdgeInsets.symmetric(horizontal: 24, vertical: 16)
        : const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
    final buttonTextStyle = TextStyle(
      fontSize: isLarge ? 16 : 14,
      fontWeight: FontWeight.w600,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: AppTypography.textTheme,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        filled: true,
        contentPadding: isLarge
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 18)
            : null,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: buttonPadding,
          textStyle: buttonTextStyle,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: buttonPadding,
          textStyle: buttonTextStyle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: buttonPadding,
          textStyle: buttonTextStyle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: buttonPadding,
          textStyle: buttonTextStyle,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(buttonPadding),
          textStyle: WidgetStatePropertyAll(buttonTextStyle),
        ),
      ),
      iconButtonTheme: isLarge
          ? IconButtonThemeData(
              style: IconButton.styleFrom(
                iconSize: 24,
                minimumSize: const Size(48, 48),
              ),
            )
          : null,
    );
  }
}
