# SP1-1 & SP1-2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create the SpanishTaxId value object (validated NIF/NIE/CIF), BusinessConfig and Client entities, and their Drift tables with schema migration v2→v3.

**Architecture:** DDD value object pattern — SpanishTaxId is a sealed class that guarantees validity at construction time. Entities use SpanishTaxId instead of raw String for NIF fields. Drift tables store raw strings; conversion happens in repository mappers (SP1-3/SP1-4).

**Tech Stack:** Dart sealed classes, freezed, fpdart Either, Drift, flutter_test

**Spec:** `docs/superpowers/specs/2026-03-23-sp1-1-sp1-2-nif-validator-entities-design.md`

**Baseline:** 107 passing tests, schema version 2

---

## File Map

| File | Action | Responsibility |
|---|---|---|
| `lib/core/core_domain/value_objects/spanish_tax_id.dart` | Create | Sealed value object: SpanishTaxId with Nif, Nie, Cif subtypes |
| `lib/core/core_data/converters/spanish_tax_id_converter.dart` | Create | Drift TypeConverter for SpanishTaxId ↔ String |
| `lib/core/core_domain/entities/business_config.dart` | Create | Freezed entity with SpanishTaxId nif field |
| `lib/core/core_domain/entities/client.dart` | Create | Freezed entity with SpanishTaxId nif field |
| `lib/features/feature_settings/data/tables/business_config_tables.dart` | Create | Drift table definition for business_configs |
| `lib/features/feature_client/data/tables/client_tables.dart` | Create | Drift table definition for clients |
| `lib/core/core_data/database/app_database.dart` | Modify | Add tables, bump schema v2→v3, version-aware migration |
| `test/core/core_domain/value_objects/spanish_tax_id_test.dart` | Create | Full test suite for SpanishTaxId.parse() |
| `test/core/core_data/converters/spanish_tax_id_converter_test.dart` | Create | TypeConverter round-trip tests |
| `test/features/feature_settings/data/tables/business_config_tables_test.dart` | Create | Raw insert/read test for BusinessConfigs table |
| `test/features/feature_client/data/tables/client_tables_test.dart` | Create | Raw insert/read test for Clients table |

---

## Task 1: SpanishTaxId — NIF validation (TDD)

**Files:**
- Create: `lib/core/core_domain/value_objects/spanish_tax_id.dart`
- Create: `test/core/core_domain/value_objects/spanish_tax_id_test.dart`

We start with NIF only, then add NIE and CIF in subsequent tasks. This keeps each TDD cycle small.

- [ ] **Step 1: Write NIF test cases**

Create `test/core/core_domain/value_objects/spanish_tax_id_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

void main() {
  group('SpanishTaxId.parse — NIF', () {
    test('valid NIF 12345678Z returns Right(Nif)', () {
      final result = SpanishTaxId.parse('12345678Z');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nif>());
          expect(taxId.value, '12345678Z');
        },
      );
    });

    test('valid NIF 00000000T returns Right(Nif)', () {
      final result = SpanishTaxId.parse('00000000T');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nif>()),
      );
    });

    test('valid NIF 99999999R returns Right(Nif)', () {
      final result = SpanishTaxId.parse('99999999R');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nif>()),
      );
    });

    test('NIF with wrong control letter returns Left', () {
      final result = SpanishTaxId.parse('12345678A');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('control letter')),
        (_) => fail('Expected Left'),
      );
    });

    test('NIF too short returns Left', () {
      final result = SpanishTaxId.parse('1234567Z');
      expect(result.isLeft(), isTrue);
    });

    test('NIF too long returns Left', () {
      final result = SpanishTaxId.parse('123456789Z');
      expect(result.isLeft(), isTrue);
    });

    test('empty string returns Left', () {
      final result = SpanishTaxId.parse('');
      expect(result.isLeft(), isTrue);
    });

    test('lowercase NIF is normalized and accepted', () {
      final result = SpanishTaxId.parse('12345678z');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, '12345678Z'),
      );
    });

    test('NIF with surrounding whitespace is trimmed', () {
      final result = SpanishTaxId.parse('  12345678Z  ');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, '12345678Z'),
      );
    });
  });

  group('SpanishTaxId equality', () {
    test('same value string produces equal instances', () {
      final a = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      final b = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('different value strings are not equal', () {
      final a = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      final b = SpanishTaxId.parse('00000000T').getOrElse((_) => throw Error());
      expect(a, isNot(equals(b)));
    });

    test('toString returns normalized value', () {
      final taxId =
          SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      expect(taxId.toString(), '12345678Z');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/core_domain/value_objects/spanish_tax_id_test.dart`
Expected: Compilation error — `spanish_tax_id.dart` doesn't exist yet.

- [ ] **Step 3: Implement SpanishTaxId with NIF validation**

Create `lib/core/core_domain/value_objects/spanish_tax_id.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// A validated Spanish tax identifier (NIF, NIE, or CIF).
///
/// Cannot be instantiated with an invalid value — use [SpanishTaxId.parse]
/// which returns Either<ValidationFailure, SpanishTaxId>.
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

    if (RegExp(r'\d').hasMatch(firstChar)) {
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
      return Left(
        ValidationFailure(
          'Invalid NIF: incorrect control letter '
          '(expected $expectedLetter, got $actualLetter)',
        ),
      );
    }

    return Right(Nif._(input));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpanishTaxId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => value;
}

/// A validated Spanish NIF (Número de Identificación Fiscal).
final class Nif extends SpanishTaxId {
  const Nif._(super.value) : super._();
}

/// A validated Spanish NIE (Número de Identidad de Extranjero).
final class Nie extends SpanishTaxId {
  const Nie._(super.value) : super._();
}

/// A validated Spanish CIF (Certificado de Identificación Fiscal).
final class Cif extends SpanishTaxId {
  const Cif._(super.value) : super._();
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/core_domain/value_objects/spanish_tax_id_test.dart`
Expected: All NIF tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/core_domain/value_objects/spanish_tax_id.dart test/core/core_domain/value_objects/spanish_tax_id_test.dart
git commit -m "feat(core): add SpanishTaxId value object with NIF validation"
```

---

## Task 2: SpanishTaxId — NIE validation (TDD)

**Files:**
- Modify: `lib/core/core_domain/value_objects/spanish_tax_id.dart`
- Modify: `test/core/core_domain/value_objects/spanish_tax_id_test.dart`

- [ ] **Step 1: Add NIE test cases**

Append to `test/core/core_domain/value_objects/spanish_tax_id_test.dart`, inside `main()`:

```dart
  group('SpanishTaxId.parse — NIE', () {
    test('valid NIE X0000000T returns Right(Nie)', () {
      final result = SpanishTaxId.parse('X0000000T');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nie>());
          expect(taxId.value, 'X0000000T');
        },
      );
    });

    test('valid NIE Y1234567X returns Right(Nie)', () {
      // Y → 1, so number = 11234567, 11234567 % 23 = 20 → X
      final result = SpanishTaxId.parse('Y1234567X');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nie>()),
      );
    });

    test('valid NIE Z0000000M returns Right(Nie)', () {
      // Z → 2, number = 20000000, 20000000 % 23 = 5 → M
      final result = SpanishTaxId.parse('Z0000000M');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nie>());
          expect(taxId.value, 'Z0000000M');
        },
      );
    });

    test('NIE with wrong control letter returns Left', () {
      final result = SpanishTaxId.parse('X0000000A');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('control letter')),
        (_) => fail('Expected Left'),
      );
    });

    test('NIE with invalid format returns Left', () {
      final result = SpanishTaxId.parse('X12345Z');
      expect(result.isLeft(), isTrue);
    });

    test('lowercase NIE is normalized', () {
      final result = SpanishTaxId.parse('x0000000t');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, 'X0000000T'),
      );
    });
  });
```

- [ ] **Step 2: Run tests to verify NIE tests fail**

Run: `flutter test test/core/core_domain/value_objects/spanish_tax_id_test.dart`
Expected: NIF tests PASS, NIE tests FAIL (parse returns Left because NIE routing is not implemented yet).

- [ ] **Step 3: Implement NIE validation**

In `lib/core/core_domain/value_objects/spanish_tax_id.dart`, add the NIE regex and parser:

Add class field:
```dart
  static final _nieRegex = RegExp(r'^[XYZ]\d{7}[A-Z]$');
```

Add method:
```dart
  static Either<ValidationFailure, SpanishTaxId> _parseNie(String input) {
    if (!_nieRegex.hasMatch(input)) {
      return const Left(ValidationFailure('Invalid NIE format'));
    }

    // Replace prefix letter with digit: X→0, Y→1, Z→2
    final prefix = switch (input[0]) {
      'X' => '0',
      'Y' => '1',
      'Z' => '2',
      _ => throw StateError('Unreachable: prefix already validated by regex'),
    };
    final numberStr = '$prefix${input.substring(1, 8)}';
    final number = int.parse(numberStr);
    final expectedLetter = _nifLetters[number % 23];
    final actualLetter = input[8];

    if (actualLetter != expectedLetter) {
      return Left(
        ValidationFailure(
          'Invalid NIE: incorrect control letter '
          '(expected $expectedLetter, got $actualLetter)',
        ),
      );
    }

    return Right(Nie._(input));
  }
```

Update `parse()` to route NIE — replace the comment `// NIE and CIF will be added in Tasks 2 and 3.` with:

```dart
    if ('XYZ'.contains(firstChar)) {
      return _parseNie(normalized);
    }

    // CIF will be added in Task 3.
```

- [ ] **Step 4: Run tests to verify all pass**

Run: `flutter test test/core/core_domain/value_objects/spanish_tax_id_test.dart`
Expected: All NIF + NIE tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/core_domain/value_objects/spanish_tax_id.dart test/core/core_domain/value_objects/spanish_tax_id_test.dart
git commit -m "feat(core): add NIE validation to SpanishTaxId"
```

---

## Task 3: SpanishTaxId — CIF validation (TDD)

**Files:**
- Modify: `lib/core/core_domain/value_objects/spanish_tax_id.dart`
- Modify: `test/core/core_domain/value_objects/spanish_tax_id_test.dart`

- [ ] **Step 1: Add CIF test cases**

Append to `test/core/core_domain/value_objects/spanish_tax_id_test.dart`, inside `main()`:

```dart
  group('SpanishTaxId.parse — CIF', () {
    // CIF control algorithm:
    // 1. Take digits at positions 1-7 (0-indexed after prefix letter)
    // 2. Odd positions (1,3,5): multiply by 2, if result >= 10 subtract 9
    // 3. Even positions (2,4,6): take as-is
    // 4. Sum all, control = (10 - lastDigit(sum)) % 10
    // 5. ABEH → numeric control digit, KPQS → letter (JABCDEFGHI), others → either

    test('valid CIF A58818501 (numeric control) returns Right(Cif)', () {
      final result = SpanishTaxId.parse('A58818501');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Cif>());
          expect(taxId.value, 'A58818501');
        },
      );
    });

    test('valid CIF with letter control (K prefix) returns Right(Cif)', () {
      // K requires letter control: JABCDEFGHI[controlDigit]
      // K1234567 → compute control → must be a letter
      // Let's use a known valid: K0000000J (control digit 0 → J)
      // Digits: 0,0,0,0,0,0,0
      // Odd positions (idx 0,2,4): 0*2=0, 0*2=0, 0*2=0 → sum = 0
      // Even positions (idx 1,3,5): 0, 0, 0 → sum = 0
      // Center digit (idx 6): 0
      // Total = 0 + 0 + 0 = 0, control = (10 - 0) % 10 = 0 → letter 'J'
      final result = SpanishTaxId.parse('K0000000J');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Cif>()),
      );
    });

    test('valid CIF with either control (B prefix, numeric) returns Right(Cif)', () {
      // B accepts either numeric or letter control
      final result = SpanishTaxId.parse('B00000000');
      // Digits: 0,0,0,0,0,0,0 → control = 0
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Cif>()),
      );
    });

    test('CIF with wrong control digit returns Left', () {
      final result = SpanishTaxId.parse('A00000009');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('control')),
        (_) => fail('Expected Left'),
      );
    });

    test('CIF with invalid prefix returns Left', () {
      // I is not a valid CIF prefix
      final result = SpanishTaxId.parse('I12345678');
      expect(result.isLeft(), isTrue);
    });

    test('CIF with invalid format returns Left', () {
      final result = SpanishTaxId.parse('A1234');
      expect(result.isLeft(), isTrue);
    });

    test('lowercase CIF is normalized', () {
      final result = SpanishTaxId.parse('a58818501');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, 'A58818501'),
      );
    });
  });

  group('SpanishTaxId.parse — type discrimination', () {
    test('pattern matching on sealed subtypes works', () {
      final nif =
          SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      final nie =
          SpanishTaxId.parse('X0000000T').getOrElse((_) => throw Error());
      final cif =
          SpanishTaxId.parse('A58818501').getOrElse((_) => throw Error());

      final nifType = switch (nif) {
        Nif() => 'nif',
        Nie() => 'nie',
        Cif() => 'cif',
      };
      expect(nifType, 'nif');

      final nieType = switch (nie) {
        Nif() => 'nif',
        Nie() => 'nie',
        Cif() => 'cif',
      };
      expect(nieType, 'nie');

      final cifType = switch (cif) {
        Nif() => 'nif',
        Nie() => 'nie',
        Cif() => 'cif',
      };
      expect(cifType, 'cif');
    });
  });
```

- [ ] **Step 2: Run tests to verify CIF tests fail**

Run: `flutter test test/core/core_domain/value_objects/spanish_tax_id_test.dart`
Expected: NIF + NIE tests PASS, CIF tests FAIL.

- [ ] **Step 3: Implement CIF validation**

In `lib/core/core_domain/value_objects/spanish_tax_id.dart`, add:

Add class fields:
```dart
  static final _cifRegex = RegExp(r'^[ABCDEFGHJKLMNPQRSUVW]\d{7}[0-9A-J]$');
  static const _cifControlLetters = 'JABCDEFGHI';
  static const _cifLetterOnlyPrefixes = 'KPQS';
  static const _cifNumericOnlyPrefixes = 'ABEH';
```

Add method:
```dart
  static Either<ValidationFailure, SpanishTaxId> _parseCif(String input) {
    if (!_cifRegex.hasMatch(input)) {
      return const Left(ValidationFailure('Invalid CIF format'));
    }

    final digits = input.substring(1, 8);
    var sumOdd = 0;
    var sumEven = 0;

    for (var i = 0; i < 7; i++) {
      final digit = int.parse(digits[i]);
      if (i.isEven) {
        // Odd positions (1-indexed: 1,3,5,7 → 0-indexed: 0,2,4,6)
        final doubled = digit * 2;
        sumOdd += doubled >= 10 ? doubled - 9 : doubled;
      } else {
        // Even positions (1-indexed: 2,4,6 → 0-indexed: 1,3,5)
        sumEven += digit;
      }
    }

    final total = sumOdd + sumEven;
    final controlDigit = (10 - (total % 10)) % 10;
    final controlChar = input[8];
    final prefix = input[0];

    final validNumeric = controlChar == controlDigit.toString();
    final validLetter = controlChar == _cifControlLetters[controlDigit];

    if (_cifNumericOnlyPrefixes.contains(prefix)) {
      if (!validNumeric) {
        return Left(
          ValidationFailure(
            'Invalid CIF: incorrect control digit '
            '(expected $controlDigit, got $controlChar)',
          ),
        );
      }
    } else if (_cifLetterOnlyPrefixes.contains(prefix)) {
      if (!validLetter) {
        return Left(
          ValidationFailure(
            'Invalid CIF: incorrect control letter '
            '(expected ${_cifControlLetters[controlDigit]}, got $controlChar)',
          ),
        );
      }
    } else {
      if (!validNumeric && !validLetter) {
        return Left(
          ValidationFailure(
            'Invalid CIF: incorrect control character '
            '(expected $controlDigit or ${_cifControlLetters[controlDigit]}, got $controlChar)',
          ),
        );
      }
    }

    return Right(Cif._(input));
  }
```

Update `parse()` — replace `// CIF will be added in Task 3.` with:

```dart
    if (RegExp(r'[A-W]').hasMatch(firstChar) &&
        !'IOXYZ'.contains(firstChar)) {
      return _parseCif(normalized);
    }
```

- [ ] **Step 4: Run tests to verify all pass**

Run: `flutter test test/core/core_domain/value_objects/spanish_tax_id_test.dart`
Expected: All NIF + NIE + CIF + type discrimination tests PASS.

- [ ] **Step 5: Run full test suite to verify no regressions**

Run: `flutter test`
Expected: 107+ tests pass.

- [ ] **Step 6: Commit**

```bash
git add lib/core/core_domain/value_objects/spanish_tax_id.dart test/core/core_domain/value_objects/spanish_tax_id_test.dart
git commit -m "feat(core): add CIF validation to SpanishTaxId, complete SP1-1"
```

---

## Task 4: SpanishTaxId TypeConverter

**Files:**
- Create: `lib/core/core_data/converters/spanish_tax_id_converter.dart`
- Create: `test/core/core_data/converters/spanish_tax_id_converter_test.dart`

- [ ] **Step 1: Write converter test**

Create `test/core/core_data/converters/spanish_tax_id_converter_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/converters/spanish_tax_id_converter.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

void main() {
  const converter = SpanishTaxIdConverter();

  group('SpanishTaxIdConverter', () {
    test('toSql returns the raw value string', () {
      final taxId =
          SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      expect(converter.toSql(taxId), '12345678Z');
    });

    test('fromSql returns correct SpanishTaxId subtype', () {
      final result = converter.fromSql('12345678Z');
      expect(result, isA<Nif>());
      expect(result.value, '12345678Z');
    });

    test('fromSql with NIE returns Nie', () {
      final result = converter.fromSql('X0000000T');
      expect(result, isA<Nie>());
    });

    test('fromSql with CIF returns Cif', () {
      final result = converter.fromSql('A58818501');
      expect(result, isA<Cif>());
    });

    test('fromSql throws StateError for invalid value', () {
      expect(
        () => converter.fromSql('INVALID'),
        throwsA(isA<StateError>()),
      );
    });

    test('round-trip: toSql then fromSql preserves value', () {
      final original =
          SpanishTaxId.parse('X0000000T').getOrElse((_) => throw Error());
      final sql = converter.toSql(original);
      final restored = converter.fromSql(sql);
      expect(restored, equals(original));
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/core_data/converters/spanish_tax_id_converter_test.dart`
Expected: Compilation error — converter file doesn't exist.

- [ ] **Step 3: Implement the converter**

Create `lib/core/core_data/converters/spanish_tax_id_converter.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

/// Converts [SpanishTaxId] to/from [String] for Drift persistence.
///
/// Used by repository mappers, not applied directly on table columns.
/// The [fromSql] method throws on invalid data because DB values were
/// validated before insert — a corrupt value is a programming error.
class SpanishTaxIdConverter extends TypeConverter<SpanishTaxId, String> {
  const SpanishTaxIdConverter();

  @override
  SpanishTaxId fromSql(String fromDb) {
    return SpanishTaxId.parse(fromDb).getOrElse(
      (f) => throw StateError('Invalid tax ID in database: $fromDb'),
    );
  }

  @override
  String toSql(SpanishTaxId value) => value.value;
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/core_data/converters/spanish_tax_id_converter_test.dart`
Expected: All converter tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/core_data/converters/spanish_tax_id_converter.dart test/core/core_data/converters/spanish_tax_id_converter_test.dart
git commit -m "feat(core): add SpanishTaxIdConverter for Drift persistence"
```

---

## Task 5: BusinessConfig & Client entities

**Files:**
- Create: `lib/core/core_domain/entities/business_config.dart`
- Create: `lib/core/core_domain/entities/client.dart`

These are freezed entities — they need code generation after creation.

- [ ] **Step 1: Create BusinessConfig entity**

Create `lib/core/core_domain/entities/business_config.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

part 'business_config.freezed.dart';

/// Singleton business configuration for the Mollar TPV installation.
///
/// Stores the emitter's tax identity and device-specific settings
/// required for Verifactu compliance. Only one instance exists per device.
/// The [nif] field is a validated [SpanishTaxId] value object.
@freezed
abstract class BusinessConfig with _$BusinessConfig {
  const factory BusinessConfig({
    required SpanishTaxId nif,
    required String nombreRazon,
    String? nombreComercial,
    required String street,
    required String postalCode,
    required String city,
    required String province,
    @Default('ES') String countryCode,
    required String invoiceSeriesPrefix,
    required String installationNumber,
    required String softwareId,
    required String softwareVersion,
    @Default('Mollar TPV') String softwareName,
  }) = _BusinessConfig;
}
```

- [ ] **Step 2: Create Client entity**

Create `lib/core/core_domain/entities/client.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

part 'client.freezed.dart';

/// A client in the local directory, used for F1 (factura completa) invoices.
///
/// The [nif] field is a validated [SpanishTaxId] value object — the client
/// cannot exist with an invalid tax ID.
@freezed
abstract class Client with _$Client {
  const factory Client({
    required String id,
    required SpanishTaxId nif,
    required String name,
    String? street,
    String? postalCode,
    String? city,
    String? province,
  }) = _Client;
}
```

- [ ] **Step 3: Run freezed code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: Generates `business_config.freezed.dart` and `client.freezed.dart` without errors.

- [ ] **Step 4: Verify compilation**

Run: `flutter analyze`
Expected: No analysis errors related to new entities.

- [ ] **Step 5: Commit**

```bash
git add lib/core/core_domain/entities/business_config.dart lib/core/core_domain/entities/business_config.freezed.dart lib/core/core_domain/entities/client.dart lib/core/core_domain/entities/client.freezed.dart
git commit -m "feat(core): add BusinessConfig and Client freezed entities"
```

---

## Task 6: Drift tables + migration

**Files:**
- Create: `lib/features/feature_settings/data/tables/business_config_tables.dart`
- Create: `lib/features/feature_client/data/tables/client_tables.dart`
- Modify: `lib/core/core_data/database/app_database.dart`

- [ ] **Step 1: Create BusinessConfigs Drift table**

Create `lib/features/feature_settings/data/tables/business_config_tables.dart`:

```dart
import 'package:drift/drift.dart';

/// Drift table for persisting the singleton business configuration.
///
/// The [id] column is always '1' — singleton enforced via fixed primary key.
/// Save operations use upsert to insert or replace the single row.
@DataClassName('BusinessConfigRecord')
class BusinessConfigs extends Table {
  TextColumn get id => text()();
  TextColumn get nif => text()();
  TextColumn get nombreRazon => text()();
  TextColumn get nombreComercial => text().nullable()();
  TextColumn get street => text()();
  TextColumn get postalCode => text()();
  TextColumn get city => text()();
  TextColumn get province => text()();
  TextColumn get countryCode => text().withDefault(const Constant('ES'))();
  TextColumn get invoiceSeriesPrefix => text()();
  TextColumn get installationNumber => text()();
  TextColumn get softwareId => text()();
  TextColumn get softwareVersion => text()();
  TextColumn get softwareName =>
      text().withDefault(const Constant('Mollar TPV'))();

  @override
  Set<Column> get primaryKey => {id};
}
```

- [ ] **Step 2: Create Clients Drift table**

Create `lib/features/feature_client/data/tables/client_tables.dart`:

```dart
import 'package:drift/drift.dart';

/// Drift table for persisting client records.
///
/// Clients are used for F1 (factura completa) invoices that require
/// recipient identification. The [nif] stores the raw validated string.
@DataClassName('ClientRecord')
class Clients extends Table {
  TextColumn get id => text()();
  TextColumn get nif => text()();
  TextColumn get name => text()();
  TextColumn get street => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get province => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
```

- [ ] **Step 3: Update AppDatabase — add tables, bump schema, version-aware migration**

Modify `lib/core/core_data/database/app_database.dart`:

Replace the `@DriftDatabase` annotation:
```dart
@DriftDatabase(tables: [
  Invoices,
  InvoiceLineItems,
  Categories,
  Products,
  BusinessConfigs,
  Clients,
])
```

Add imports:
```dart
import 'package:mollar_tpv/features/feature_client/data/tables/client_tables.dart';
import 'package:mollar_tpv/features/feature_settings/data/tables/business_config_tables.dart';
```

Update schema version:
```dart
  @override
  int get schemaVersion => 3;
```

Replace migration strategy:
```dart
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            // Destructive migration during early development — no production users.
            await migrator.deleteTable('invoice_line_items');
            await migrator.deleteTable('invoices');
            await migrator.createAll();
          } else if (from < 3) {
            await migrator.createTable(businessConfigs);
            await migrator.createTable(clients);
          }
        },
      );
```

- [ ] **Step 4: Regenerate Drift code**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: Generates updated `app_database.g.dart` with new table accessors.

- [ ] **Step 5: Verify compilation**

Run: `flutter analyze`
Expected: No analysis errors.

- [ ] **Step 6: Commit**

```bash
git add lib/features/feature_settings/data/tables/business_config_tables.dart lib/features/feature_client/data/tables/client_tables.dart lib/core/core_data/database/app_database.dart lib/core/core_data/database/app_database.g.dart
git commit -m "feat(db): add BusinessConfigs and Clients tables, migrate v2→v3"
```

---

## Task 7: Drift table integration tests

**Files:**
- Create: `test/features/feature_settings/data/tables/business_config_tables_test.dart`
- Create: `test/features/feature_client/data/tables/client_tables_test.dart`

- [ ] **Step 1: Write BusinessConfigs table test**

Create `test/features/feature_settings/data/tables/business_config_tables_test.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('BusinessConfigs table', () {
    test('can insert and read a business config record', () async {
      await db.into(db.businessConfigs).insert(
            BusinessConfigsCompanion.insert(
              id: '1',
              nif: '12345678Z',
              nombreRazon: 'Peluquería María',
              street: 'Calle Mayor 1',
              postalCode: '28001',
              city: 'Madrid',
              province: 'Madrid',
              invoiceSeriesPrefix: 'A',
              installationNumber: 'INST-001',
              softwareId: 'MOLLAR-001',
              softwareVersion: '1.0.0',
            ),
          );

      final records = await db.select(db.businessConfigs).get();
      expect(records.length, 1);

      final record = records.first;
      expect(record.id, '1');
      expect(record.nif, '12345678Z');
      expect(record.nombreRazon, 'Peluquería María');
      expect(record.countryCode, 'ES');
      expect(record.softwareName, 'Mollar TPV');
      expect(record.invoiceSeriesPrefix, 'A');
    });

    test('nullable nombreComercial can be set', () async {
      await db.into(db.businessConfigs).insert(
            BusinessConfigsCompanion.insert(
              id: '1',
              nif: '12345678Z',
              nombreRazon: 'María García SL',
              nombreComercial: const Value('Peluquería María'),
              street: 'Calle Mayor 1',
              postalCode: '28001',
              city: 'Madrid',
              province: 'Madrid',
              invoiceSeriesPrefix: 'A',
              installationNumber: 'INST-001',
              softwareId: 'MOLLAR-001',
              softwareVersion: '1.0.0',
            ),
          );

      final record =
          await db.select(db.businessConfigs).getSingle();
      expect(record.nombreComercial, 'Peluquería María');
    });

    test('upsert with same id replaces existing record', () async {
      final insert = BusinessConfigsCompanion.insert(
        id: '1',
        nif: '12345678Z',
        nombreRazon: 'Original Name',
        street: 'Calle Mayor 1',
        postalCode: '28001',
        city: 'Madrid',
        province: 'Madrid',
        invoiceSeriesPrefix: 'A',
        installationNumber: 'INST-001',
        softwareId: 'MOLLAR-001',
        softwareVersion: '1.0.0',
      );

      await db.into(db.businessConfigs).insert(insert);
      await db.into(db.businessConfigs).insert(
            insert.copyWith(nombreRazon: const Value('Updated Name')),
            mode: InsertMode.insertOrReplace,
          );

      final records = await db.select(db.businessConfigs).get();
      expect(records.length, 1);
      expect(records.first.nombreRazon, 'Updated Name');
    });
  });
}
```

- [ ] **Step 2: Write Clients table test**

Create `test/features/feature_client/data/tables/client_tables_test.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Clients table', () {
    test('can insert and read a client record', () async {
      await db.into(db.clients).insert(
            ClientsCompanion.insert(
              id: 'client-1',
              nif: '12345678Z',
              name: 'Juan Pérez',
            ),
          );

      final records = await db.select(db.clients).get();
      expect(records.length, 1);

      final record = records.first;
      expect(record.id, 'client-1');
      expect(record.nif, '12345678Z');
      expect(record.name, 'Juan Pérez');
      expect(record.street, isNull);
      expect(record.postalCode, isNull);
      expect(record.city, isNull);
      expect(record.province, isNull);
    });

    test('nullable address fields can be set', () async {
      await db.into(db.clients).insert(
            ClientsCompanion.insert(
              id: 'client-1',
              nif: '12345678Z',
              name: 'Juan Pérez',
              street: const Value('Calle Sol 5'),
              postalCode: const Value('08001'),
              city: const Value('Barcelona'),
              province: const Value('Barcelona'),
            ),
          );

      final record = await db.select(db.clients).getSingle();
      expect(record.street, 'Calle Sol 5');
      expect(record.postalCode, '08001');
      expect(record.city, 'Barcelona');
      expect(record.province, 'Barcelona');
    });

    test('can insert multiple clients', () async {
      await db.into(db.clients).insert(
            ClientsCompanion.insert(
              id: 'client-1',
              nif: '12345678Z',
              name: 'Juan Pérez',
            ),
          );
      await db.into(db.clients).insert(
            ClientsCompanion.insert(
              id: 'client-2',
              nif: '00000000T',
              name: 'Ana López',
            ),
          );

      final records = await db.select(db.clients).get();
      expect(records.length, 2);
    });

    test('delete removes client by id', () async {
      await db.into(db.clients).insert(
            ClientsCompanion.insert(
              id: 'client-1',
              nif: '12345678Z',
              name: 'Juan Pérez',
            ),
          );

      await (db.delete(db.clients)
            ..where((t) => t.id.equals('client-1')))
          .go();

      final records = await db.select(db.clients).get();
      expect(records, isEmpty);
    });
  });
}
```

- [ ] **Step 3: Run table tests**

Run: `flutter test test/features/feature_settings/data/tables/ test/features/feature_client/data/tables/`
Expected: All table tests PASS.

- [ ] **Step 4: Run full test suite for regressions**

Run: `flutter test`
Expected: 107 original tests + all new tests PASS.

- [ ] **Step 5: Commit**

```bash
git add test/features/feature_settings/data/tables/business_config_tables_test.dart test/features/feature_client/data/tables/client_tables_test.dart
git commit -m "test(db): add integration tests for BusinessConfigs and Clients tables, complete SP1-2"
```

---

## Done Checklist

After all tasks complete, verify:
- [ ] `flutter test` — all tests pass (107 original + ~30 new)
- [ ] `flutter analyze` — no errors
- [ ] `SpanishTaxId.parse()` handles NIF, NIE, CIF with correct control digit validation
- [ ] `BusinessConfig` and `Client` entities compile with `SpanishTaxId nif` field
- [ ] Drift schema v3 with `business_configs` and `clients` tables
- [ ] Migration v2→v3 is additive (no destructive changes)
- [ ] 7 commits with clear messages tracking incremental progress
