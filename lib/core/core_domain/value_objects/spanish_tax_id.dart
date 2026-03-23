import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// A validated Spanish tax identifier (NIF, NIE, or CIF).
///
/// Cannot be instantiated with an invalid value — use [SpanishTaxId.parse]
/// which returns `Either<ValidationFailure, SpanishTaxId>`.
@immutable
sealed class SpanishTaxId {
  const SpanishTaxId._(this.value);

  /// The normalized (uppercase, trimmed) tax ID string.
  final String value;

  static final _nifRegex = RegExp(r'^\d{8}[A-Z]$');

  static const _nifLetters = 'TRWAGMYFPDXBNJZSQVHLCKE';

  /// Validates and creates the appropriate subtype.
  static Either<ValidationFailure, SpanishTaxId> parse(String input) {
    final normalized = input.trim().toUpperCase();

    if (normalized.isEmpty) {
      return const Left(ValidationFailure('Tax ID cannot be empty'));
    }

    final firstChar = normalized[0];

    if (int.tryParse(firstChar) != null) {
      return _parseNif(normalized);
    }

    // NIE and CIF will be added in Tasks 2 and 3.

    return const Left(ValidationFailure('Invalid tax ID format'));
  }

  static Either<ValidationFailure, SpanishTaxId> _parseNif(String input) {
    if (!_nifRegex.hasMatch(input)) {
      return const Left(ValidationFailure('Invalid NIF format'));
    }

    final number = int.parse(input.substring(0, 8));
    final expectedLetter = _nifLetters[number % 23];
    final actualLetter = input[8];

    if (actualLetter != expectedLetter) {
      return const Left(
        ValidationFailure('Invalid NIF: incorrect control letter'),
      );
    }

    return Right(Nif._(input));
  }

  @override
  String toString() => value;
}

/// A validated Spanish NIF (Número de Identificación Fiscal).
final class Nif extends SpanishTaxId {
  const Nif._(super.value) : super._();

  @override
  bool operator ==(Object other) => other is Nif && value == other.value;

  @override
  int get hashCode => Object.hash(Nif, value);
}

/// A validated Spanish NIE (Número de Identidad de Extranjero).
final class Nie extends SpanishTaxId {
  const Nie._(super.value) : super._();

  @override
  bool operator ==(Object other) => other is Nie && value == other.value;

  @override
  int get hashCode => Object.hash(Nie, value);
}

/// A validated Spanish CIF (Certificado de Identificación Fiscal).
final class Cif extends SpanishTaxId {
  const Cif._(super.value) : super._();

  @override
  bool operator ==(Object other) => other is Cif && value == other.value;

  @override
  int get hashCode => Object.hash(Cif, value);
}
