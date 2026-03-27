import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:mollar_core/src/failures/failure.dart';

enum SpanishTaxIdValidationError { empty, invalidNif, invalidNie, invalidCif }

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
  static final _cifRegex =
      RegExp(r'^[ABCDEFGHJKLMNPQRSUVW]\d{7}[0-9A-J]$');
  static const _nifLetters = 'TRWAGMYFPDXBNJZSQVHLCKE';
  static const _cifLetters = 'JABCDEFGHI';

  /// Validates and creates the appropriate subtype.
  static Either<ValidationFailure, SpanishTaxId> parse(String input) {
    final normalized = input.trim().toUpperCase();

    if (normalized.isEmpty) {
      return const Left(ValidationFailure(SpanishTaxIdValidationError.empty));
    }

    final firstChar = normalized[0];

    if (int.tryParse(firstChar) != null) {
      return _parseNif(normalized);
    }

    if ('XYZ'.contains(firstChar)) {
      return _parseNie(normalized);
    }

    const cifPrefixes = 'ABCDEFGHJKLMNPQRSUVW';
    if (cifPrefixes.contains(firstChar)) {
      return _parseCif(normalized);
    }

    // Input starts with a character that is not a digit, X/Y/Z, or known CIF
    // prefix — cannot be any valid Spanish tax ID type.
    return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidNif));
  }

  static Either<ValidationFailure, SpanishTaxId> _parseCif(String input) {
    if (!_cifRegex.hasMatch(input)) {
      return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidCif));
    }

    final body = input.substring(1, 8);
    var sumOdd = 0;
    var sumEven = 0;

    for (var i = 0; i < 7; i++) {
      final digit = int.parse(body[i]);
      if ((i + 1).isOdd) {
        var doubled = digit * 2;
        if (doubled >= 10) doubled -= 9;
        sumOdd += doubled;
      } else {
        sumEven += digit;
      }
    }

    final total = sumOdd + sumEven;
    final controlDigit = (10 - (total % 10)) % 10;
    final prefix = input[0];
    final controlChar = input[8];

    if ('KPQS'.contains(prefix)) {
      if (controlChar != _cifLetters[controlDigit]) {
        return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidCif));
      }
    } else if ('ABEH'.contains(prefix)) {
      if (controlChar != controlDigit.toString()) {
        return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidCif));
      }
    } else {
      final expectedLetter = _cifLetters[controlDigit];
      final expectedDigit = controlDigit.toString();
      if (controlChar != expectedLetter && controlChar != expectedDigit) {
        return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidCif));
      }
    }

    return Right(Cif._(input));
  }

  static Either<ValidationFailure, SpanishTaxId> _parseNie(String input) {
    if (!_nieRegex.hasMatch(input)) {
      return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidNie));
    }

    final String prefix;
    switch (input[0]) {
      case 'X':
        prefix = '0';
      case 'Y':
        prefix = '1';
      case 'Z':
        prefix = '2';
      default:
        return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidNie));
    }
    final numberStr = '$prefix${input.substring(1, 8)}';
    final number = int.parse(numberStr);
    final expectedLetter = _nifLetters[number % 23];
    final actualLetter = input[8];

    if (actualLetter != expectedLetter) {
      return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidNie));
    }

    return Right(Nie._(input));
  }

  static Either<ValidationFailure, SpanishTaxId> _parseNif(String input) {
    if (!_nifRegex.hasMatch(input)) {
      return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidNif));
    }

    final number = int.parse(input.substring(0, 8));
    final expectedLetter = _nifLetters[number % 23];
    final actualLetter = input[8];

    if (actualLetter != expectedLetter) {
      return const Left(ValidationFailure(SpanishTaxIdValidationError.invalidNif));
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
