import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

/// Reusable preview annotation that generates light + dark variants
/// using the app's real [AppTheme].
///
/// Usage — just annotate a top-level function:
/// ```dart
/// @AppPreview()
/// Widget myWidgetPreview() => const MyWidget();
/// ```
///
/// Think of it like a custom `@CombinedPreviews` in Compose — one
/// annotation, multiple preview configurations.
final class AppPreview extends MultiPreview {
  const AppPreview();

  @override
  List<Preview> get previews => const [
        Preview(
          group: 'Theme',
          name: 'Light',
          brightness: Brightness.light,
          theme: _themeBuilder,
        ),
        Preview(
          group: 'Theme',
          name: 'Dark',
          brightness: Brightness.dark,
          theme: _themeBuilder,
        ),
      ];

  static PreviewThemeData _themeBuilder() {
    return PreviewThemeData(
      materialLight: AppTheme.light,
      materialDark: AppTheme.dark,
    );
  }
}
