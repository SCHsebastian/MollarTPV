import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:mollar_core/mollar_core.dart';

/// Validation errors for [InvoiceHash].
///
/// [empty]: hash string is blank.
/// [invalidLength]: not exactly 64 characters.
/// [invalidFormat]: contains non-hex characters.
enum InvoiceHashValidationError { empty, invalidLength, invalidFormat }

/// Huella SHA-256 — a 64-character lowercase hex string representing
/// a SHA-256 hash in the Verifactu chain.
///
/// Validated: non-empty, exactly 64 characters, lowercase hexadecimal only.
/// Normalized: trimmed and lowercased on creation.
@immutable
final class InvoiceHash {
  const InvoiceHash._(this.value);

  final String value;

  static final _hexRegex = RegExp(r'^[a-f0-9]{64}$');

  /// Smart constructor: validates the hash is a proper SHA-256 hex string.
  static Either<ValidationFailure, InvoiceHash> create(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const Left(
        ValidationFailure(InvoiceHashValidationError.empty),
      );
    }
    if (trimmed.length != 64) {
      return const Left(
        ValidationFailure(InvoiceHashValidationError.invalidLength),
      );
    }
    if (!_hexRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure(InvoiceHashValidationError.invalidFormat),
      );
    }
    return Right(InvoiceHash._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB
  /// or wrapping output from the hash service).
  /// Throws if invalid — use only when data is already validated.
  static InvoiceHash fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  @override
  bool operator ==(Object other) =>
      other is InvoiceHash && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
