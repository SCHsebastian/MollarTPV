import 'package:flutter/widgets.dart';
import 'package:mollar_l10n/src/l10n/app_localizations.dart';

/// Convenience extension so features can use `context.l10n.key`
/// instead of `AppLocalizations.of(context).key`.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
