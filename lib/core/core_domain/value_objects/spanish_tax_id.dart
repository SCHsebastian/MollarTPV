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

  static final _nieRegex = RegExp(r'^[XYZ]\d{7}[A-Z]$');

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

    if ('XYZ'.contains(firstChar)) {
      return _parseNie(normalized);
    }

    // CIF will be added in Task 3.

    return const Left(ValidationFailure('Invalid tax ID format'));
  }

  static Either<ValidationFailure, SpanishTaxId> _parseNie(String input) {
    if (!_nieRegex.hasMatch(input)) {
      return const Left(ValidationFailure('Invalid NIE format'));
    }

    // Replace prefix letter with digit: X→0, Y→1, Z→2
    final String prefix;
    switch (input[0]) {
      case 'X':
        prefix = '0';
      case 'Y':
        prefix = '1';
      case 'Z':
        prefix = '2';
      default:
        return const Left(ValidationFailure('Invalid NIE prefix'));
    }
    final numberStr = '$prefix${input.substring(1, 8)}';
    final number = int.parse(numberStr);
    final expectedLetter = _nifLetters[number % 23];
    final actualLetter = input[8];

    if (actualLetter != expectedLetter) {
      return const Left(
        ValidationFailure('Invalid NIE: incorrect control letter'),
      );
    }

    return Right(Nie._(input));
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
