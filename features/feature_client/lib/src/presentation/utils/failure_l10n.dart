import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

extension FailureL10n on Failure {
  /// Maps this [Failure] to a user-facing localized string.
  ///
  /// Only handles error codes this feature can produce. Unknown
  /// [ValidationFailure] codes fall back to `code.name` (debug-visible).
  /// Non-validation failures (e.g. [CacheFailure]) return the generic error.
  String toLocalizedMessage(AppLocalizations l10n) {
    if (this is! ValidationFailure) return l10n.errorGeneric;
    final code = (this as ValidationFailure).code;
    if (code is ClientNameValidationError) {
      return switch (code) {
        ClientNameValidationError.empty => l10n.errorClientNameEmpty,
      };
    }
    if (code is EmailValidationError) {
      return switch (code) {
        EmailValidationError.empty => l10n.errorEmailEmpty,
        EmailValidationError.invalidFormat => l10n.errorEmailInvalidFormat,
      };
    }
    if (code is PhoneNumberValidationError) {
      return switch (code) {
        PhoneNumberValidationError.empty => l10n.errorPhoneEmpty,
        PhoneNumberValidationError.invalidFormat =>
          l10n.errorPhoneInvalidFormat,
      };
    }
    if (code is SpanishTaxIdValidationError) {
      return switch (code) {
        SpanishTaxIdValidationError.empty => l10n.errorTaxIdEmpty,
        SpanishTaxIdValidationError.invalidNif => l10n.errorTaxIdInvalidNif,
        SpanishTaxIdValidationError.invalidNie => l10n.errorTaxIdInvalidNie,
        SpanishTaxIdValidationError.invalidCif => l10n.errorTaxIdInvalidCif,
      };
    }
    return code.name;
  }
}
