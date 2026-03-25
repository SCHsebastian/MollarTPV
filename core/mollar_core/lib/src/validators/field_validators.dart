import 'package:mollar_core/src/value_objects/province.dart';
import 'package:mollar_core/src/value_objects/spanish_tax_id.dart';

/// Validates that [value] is not null or empty after trimming.
String? validateRequired(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return errorMessage;
  return null;
}

/// Validates that [value] does not exceed [max] characters (after trimming).
String? validateMaxLength(
  String? value, {
  required int max,
  required String errorMessage,
}) {
  if (value != null && value.trim().length > max) return errorMessage;
  return null;
}

/// Validates a Spanish NIF/CIF/NIE using full checksum via [SpanishTaxId.parse].
///
/// Returns null for empty input — combine with [validateRequired] for
/// required NIF fields.
String? validateSpanishTaxId(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  return SpanishTaxId.parse(value).fold((_) => errorMessage, (_) => null);
}

/// Validates a Spanish postal code: exactly 5 digits, prefix in 01–52 range.
String? validatePostalCode(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final v = value.trim();
  if (v.length != 5 || int.tryParse(v) == null) return errorMessage;
  final prefix = int.parse(v.substring(0, 2));
  if (prefix < 1 || prefix > 52) return errorMessage;
  return null;
}

/// Cross-validates postal code prefix against province code.
String? validatePostalCodeMatchesProvince(
  String? postalCode,
  Province? province, {
  required String errorMessage,
}) {
  if (postalCode == null ||
      postalCode.trim().length < 2 ||
      province == null) {
    return null;
  }
  final cpPrefix = postalCode.trim().substring(0, 2);
  if (cpPrefix != province.code) return errorMessage;
  return null;
}

/// Validates that [value] parses to a positive number.
///
/// Handles Spanish comma-as-decimal convention.
String? validatePositiveAmount(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final v = value.trim();
  final parsed = double.tryParse(v.replaceAll(',', '.'));
  if (parsed == null || parsed <= 0) return errorMessage;
  return null;
}

/// Validates that [value] has at most [max] decimal places.
String? validateMaxDecimals(
  String? value, {
  required int max,
  required String errorMessage,
}) {
  if (value == null || value.trim().isEmpty) return null;
  final normalized = value.trim().replaceAll(',', '.');
  final dotIndex = normalized.indexOf('.');
  if (dotIndex == -1) return null;
  if (normalized.length - dotIndex - 1 > max) return errorMessage;
  return null;
}
