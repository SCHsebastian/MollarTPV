import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:mollar_core/src/failures/failure.dart';

/// Validation errors for [InvoiceSeries].
///
/// [empty]: series string is blank.
/// [invalidCharacters]: contains non-alphanumeric characters.
enum InvoiceSeriesValidationError { empty, invalidCharacters }

/// Serie de facturación — the alphanumeric prefix used in invoice numbering
/// (e.g., "A", "AF2", "RA").
///
/// Validated: non-empty, uppercase, alphanumeric only.
/// Normalized: trimmed and uppercased on creation.
@immutable
final class InvoiceSeries {
  const InvoiceSeries._(this.value);

  final String value;

  static final _alphanumericRegex = RegExp(r'^[A-Z0-9]+$');

  /// Smart constructor: validates non-empty, alphanumeric, normalizes to
  /// uppercase.
  static Either<ValidationFailure, InvoiceSeries> create(String raw) {
    final trimmed = raw.trim().toUpperCase();
    if (trimmed.isEmpty) {
      return const Left(
        ValidationFailure(InvoiceSeriesValidationError.empty),
      );
    }
    if (!_alphanumericRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure(InvoiceSeriesValidationError.invalidCharacters),
      );
    }
    return Right(InvoiceSeries._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static InvoiceSeries fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) =>
      other is InvoiceSeries && value == other.value;

  @override
  int get hashCode => value.hashCode;
}
