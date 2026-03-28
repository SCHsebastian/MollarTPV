# Validation Error Enums Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace hardcoded locale strings inside `ValidationFailure` with per-VO error enums, enabling UI to map errors to localized strings via `context.l10n`.

**Architecture:** `ValidationFailure` gets a `final Enum code` field (message becomes `code.name`). Each VO defines its own error enum at the top of its file. `feature_client` gets a `FailureL10n` extension on `Failure` in its presentation layer. UI pages call `failure.toLocalizedMessage(context.l10n)` instead of `state.message`.

**Tech Stack:** Dart sealed classes, Freezed (code-gen), flutter_bloc, mollar_l10n (AppLocalizations), mocktail, fpdart Either.

**Phase scope of this plan:**
- **Tasks 1–9 (this branch `refactor/client-ubiquitous-lang`):** all Phase 1 work
- **Phase 2 (`refactor/catalog-value-objects`):** add `ProductNameValidationError`; update Money l10n keys; update `feature_catalog` state/bloc/extension
- **Phase 3 (`refactor/invoice-value-objects`):** create `InvoiceSeries` VO + `InvoiceSeriesValidationError`; update `feature_invoice`
- **Phase 4 (`refactor/settings-value-objects`):** add `FailureL10n` extension to `feature_settings` (reuses Phase 1 + Phase 3 enums, no new keys)

---

## File Structure

### Modified (Phase 1 — this branch)

| File | Change |
|---|---|
| `core/mollar_core/lib/src/failures/failure.dart` | `ValidationFailure` gets `Enum code`, drops `String message` param |
| `core/mollar_core/lib/src/value_objects/spanish_tax_id.dart` | Add `SpanishTaxIdValidationError` enum; replace all `ValidationFailure('string')` calls |
| `core/mollar_core/lib/src/value_objects/money.dart` | Add `MoneyValidationError` enum; replace single string call with `.negative` |
| `core/mollar_core/test/value_objects/spanish_tax_id_test.dart` | Replace `f.message` assertions with enum code checks |
| `core/mollar_core/test/value_objects/money_test.dart` | Replace `f.message` assertion with enum code check |
| `core/mollar_client_domain/lib/src/value_objects/client_name.dart` | Add `ClientNameValidationError`; replace string call |
| `core/mollar_client_domain/lib/src/value_objects/email.dart` | Add `EmailValidationError`; replace two string calls |
| `core/mollar_client_domain/lib/src/value_objects/phone_number.dart` | Add `PhoneNumberValidationError`; replace two string calls |
| `core/mollar_client_domain/test/value_objects/client_name_test.dart` | Add enum code assertion |
| `core/mollar_client_domain/test/value_objects/email_test.dart` | Add enum code assertions |
| `core/mollar_client_domain/test/value_objects/phone_number_test.dart` | Add enum code assertions |
| `features/feature_client/lib/src/presentation/bloc/client_state.dart` | `ClientError.message: String` → `ClientError.failure: Failure` |
| `features/feature_client/lib/src/presentation/bloc/client_bloc.dart` | `emit(ClientError(message: f.message))` → `emit(ClientError(failure: f))` (7 sites) |
| `features/feature_client/lib/src/presentation/pages/client_list_page.dart` | Use `FailureL10n` extension in error branch |
| `features/feature_client/lib/src/presentation/pages/client_picker_page.dart` | Use `FailureL10n` extension in error branch |
| `features/feature_client/test/presentation/bloc/client_bloc_test.dart` | Replace `ClientError(message: 'db error')` with `ClientError(failure: const CacheFailure('db error'))` |
| `core/mollar_l10n/l10n/strings.csv` | Add 10 Phase 1 error l10n keys |

### Created (Phase 1 — this branch)

| File | Purpose |
|---|---|
| `features/feature_client/lib/src/presentation/utils/failure_l10n.dart` | `FailureL10n` extension mapping `Failure` → localized string |
| `features/feature_client/test/presentation/utils/failure_l10n_test.dart` | Unit tests for the extension (11 cases) |

---

## Task 1: Update `mollar_core` tests to expect enum codes (red state)

**Files:**
- Modify: `core/mollar_core/test/value_objects/spanish_tax_id_test.dart`
- Modify: `core/mollar_core/test/value_objects/money_test.dart`

The existing tests assert `f.message.contains('...')`. After the change, `f.message` returns `code.name` (e.g., `'invalidNif'`), so those assertions will break. Update them now so we know what green looks like.

- [ ] **Step 1: Replace `f.message` assertions in `spanish_tax_id_test.dart` with enum code checks**

There are 4 tests that check `f.message`. Replace each:

```dart
// "NIF with wrong control letter" test (was: f.message contains 'control letter')
(f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidNif),

// "NIE with wrong control letter" test (was: f.message contains 'control letter')
(f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidNie),

// "CIF with wrong control character" test (was: f.message contains 'incorrect control character')
(f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidCif),

// "CIF with invalid format" test (was: f.message contains 'CIF format')
(f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidCif),
```

- [ ] **Step 2: Replace `f.message` assertion in `money_test.dart`**

```dart
// "returns Left for negative amount" test (was: f.message contains 'negative')
(f) => expect((f as ValidationFailure).code, MoneyValidationError.negative),
```

- [ ] **Step 3: Run tests → compile error (this IS the red state)**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/core/mollar_core && /Users/sebastiancardonahenao/development/flutter/bin/flutter test
```

Expected: compile error — `SpanishTaxIdValidationError` and `MoneyValidationError` not found; `ValidationFailure.code` not found. This is correct — the tests are red.

---

## Task 2: Change `ValidationFailure` + add enums to `mollar_core` VOs

**Files:**
- Modify: `core/mollar_core/lib/src/failures/failure.dart`
- Modify: `core/mollar_core/lib/src/value_objects/spanish_tax_id.dart`
- Modify: `core/mollar_core/lib/src/value_objects/money.dart`

This is the breaking change. All three files must be updated together — changing `failure.dart` alone makes `spanish_tax_id.dart` and `money.dart` fail to compile.

- [ ] **Step 1: Replace `ValidationFailure` in `failure.dart`**

Replace the `ValidationFailure` class (leave `Failure`, `ServerFailure`, `CacheFailure` unchanged):

```dart
/// A failure caused by invalid input or business rule violations.
///
/// [code] is a per-VO enum value that identifies the exact error.
/// [message] (from [Failure]) resolves to `code.name` for debug logging.
final class ValidationFailure extends Failure {
  const ValidationFailure(this.code) : super(code.name);
  final Enum code;
}
```

- [ ] **Step 2: Replace all `ValidationFailure('string')` calls in `spanish_tax_id.dart`**

Add the enum at the top (after imports), then replace every `ValidationFailure('...')` call.

Full replacement for `spanish_tax_id.dart`:

```dart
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
```

- [ ] **Step 3: Add `MoneyValidationError` and update `money.dart`**

Full replacement for `money.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:mollar_core/src/failures/failure.dart';

/// Validation errors for [Money].
///
/// [negative]: amount < 0.
/// [invalidFormat]: non-numeric string input (used in Phase 2 when
/// `Money.parse(String)` is added for text field input).
enum MoneyValidationError { negative, invalidFormat }

@immutable
final class Money {
  const Money._(this.value);

  final double value;

  static const Money zero = Money._(0.0);

  static Either<ValidationFailure, Money> create(double amount) {
    if (amount < 0) {
      return const Left(ValidationFailure(MoneyValidationError.negative));
    }
    return Right(Money._(amount));
  }

  static Money fromTrusted(double amount) {
    return create(amount).getOrElse((f) => throw StateError(f.message));
  }

  Money operator +(Money other) => Money._(value + other.value);
  Money operator -(Money other) => Money._(value - other.value);
  bool operator >=(Money other) => value >= other.value;

  String toFixedString() => value.toStringAsFixed(2);

  @override
  String toString() => '${toFixedString()} EUR';

  @override
  bool operator ==(Object other) => other is Money && value == other.value;

  @override
  int get hashCode => value.hashCode;
}
```

- [ ] **Step 4: Run `mollar_core` tests → green**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/core/mollar_core && /Users/sebastiancardonahenao/development/flutter/bin/flutter test
```

Expected: All tests pass.

- [ ] **Step 5: Commit `mollar_core` changes**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && git add core/mollar_core/lib/src/failures/failure.dart core/mollar_core/lib/src/value_objects/spanish_tax_id.dart core/mollar_core/lib/src/value_objects/money.dart core/mollar_core/test/value_objects/spanish_tax_id_test.dart core/mollar_core/test/value_objects/money_test.dart && git commit -m "refactor(core): ValidationFailure uses Enum code; add SpanishTaxIdValidationError + MoneyValidationError"
```

---

## Task 3: Add enums to `mollar_client_domain` VOs

**Files:**
- Modify: `core/mollar_client_domain/lib/src/value_objects/client_name.dart`
- Modify: `core/mollar_client_domain/lib/src/value_objects/email.dart`
- Modify: `core/mollar_client_domain/lib/src/value_objects/phone_number.dart`
- Modify: `core/mollar_client_domain/test/value_objects/client_name_test.dart`
- Modify: `core/mollar_client_domain/test/value_objects/email_test.dart`
- Modify: `core/mollar_client_domain/test/value_objects/phone_number_test.dart`

After Task 2, `mollar_core`'s `ValidationFailure` now takes `Enum code`. The client domain VOs still call `ValidationFailure('string')` — they won't compile. Update all three VOs and their tests together.

- [ ] **Step 1: Add enum code assertion to `client_name_test.dart`**

Add a new test after the existing 'rejects empty string' test:

```dart
test('rejects empty string with ClientNameValidationError.empty', () {
  ClientName.create('').fold(
    (f) {
      expect(f, isA<ValidationFailure>());
      expect((f as ValidationFailure).code, ClientNameValidationError.empty);
    },
    (_) => fail('Expected Left'),
  );
});
```

- [ ] **Step 2: Add enum code assertions to `email_test.dart`**

Add two new tests after the existing 'rejects empty string' test:

```dart
test('rejects empty string with EmailValidationError.empty', () {
  Email.create('').fold(
    (f) => expect((f as ValidationFailure).code, EmailValidationError.empty),
    (_) => fail('Expected Left'),
  );
});

test('rejects invalid format with EmailValidationError.invalidFormat', () {
  Email.create('juangmail.com').fold(
    (f) => expect(
      (f as ValidationFailure).code,
      EmailValidationError.invalidFormat,
    ),
    (_) => fail('Expected Left'),
  );
});
```

- [ ] **Step 3: Add enum code assertions to `phone_number_test.dart`**

Add two new tests after the existing 'rejects empty string' test:

```dart
test('rejects empty string with PhoneNumberValidationError.empty', () {
  PhoneNumber.create('').fold(
    (f) => expect(
      (f as ValidationFailure).code,
      PhoneNumberValidationError.empty,
    ),
    (_) => fail('Expected Left'),
  );
});

test('rejects invalid format with PhoneNumberValidationError.invalidFormat', () {
  PhoneNumber.create('12345').fold(
    (f) => expect(
      (f as ValidationFailure).code,
      PhoneNumberValidationError.invalidFormat,
    ),
    (_) => fail('Expected Left'),
  );
});
```

- [ ] **Step 4: Update `client_name.dart`**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'client_name.freezed.dart';

enum ClientNameValidationError { empty }

/// Nombre del cliente — non-empty, trimmed.
@freezed
abstract class ClientName with _$ClientName {
  /// Private constructor — forces use of [create] factory.
  const factory ClientName._(String value) = _ClientName;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, ClientName> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(ClientNameValidationError.empty));
    }
    return Right(ClientName._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static ClientName fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

- [ ] **Step 5: Update `email.dart`**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'email.freezed.dart';

enum EmailValidationError { empty, invalidFormat }

/// Correo electrónico — validated, trimmed, lowercased.
@freezed
abstract class Email with _$Email {
  /// Private constructor — forces use of [create] factory.
  const factory Email._(String value) = _Email;

  /// Smart constructor: validates email format, trims, and lowercases.
  static Either<ValidationFailure, Email> create(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(EmailValidationError.empty));
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return const Left(ValidationFailure(EmailValidationError.invalidFormat));
    }
    return Right(Email._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  static Email fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  static final _emailRegex = RegExp(r'^[\w.\-]+@[\w.\-]+\.\w+$');
}
```

- [ ] **Step 6: Update `phone_number.dart`**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'phone_number.freezed.dart';

enum PhoneNumberValidationError { empty, invalidFormat }

/// Teléfono — validated Spanish phone number, trimmed.
@freezed
abstract class PhoneNumber with _$PhoneNumber {
  /// Private constructor — forces use of [create] factory.
  const factory PhoneNumber._(String value) = _PhoneNumber;

  /// Smart constructor: validates Spanish phone format after stripping spaces.
  static Either<ValidationFailure, PhoneNumber> create(String raw) {
    final trimmed = raw.trim().replaceAll(' ', '');
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(PhoneNumberValidationError.empty));
    }
    if (!_spanishPhoneRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure(PhoneNumberValidationError.invalidFormat),
      );
    }
    return Right(PhoneNumber._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  static PhoneNumber fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  // Spanish phone: optional +34 prefix, then 9 digits starting with 6, 7, 8,
  // or 9.
  static final _spanishPhoneRegex = RegExp(r'^(?:\+34)?[6-9]\d{8}$');
}
```

- [ ] **Step 7: Run `mollar_client_domain` tests → green**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/core/mollar_client_domain && /Users/sebastiancardonahenao/development/flutter/bin/flutter test
```

Expected: All tests pass (VO tests + entity tests + event tests).

- [ ] **Step 8: Commit `mollar_client_domain` changes**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && git add core/mollar_client_domain/lib/src/value_objects/ core/mollar_client_domain/test/value_objects/ && git commit -m "refactor(client-domain): add ClientNameValidationError, EmailValidationError, PhoneNumberValidationError"
```

---

## Task 4: Change `ClientState.error` to hold `Failure` + update `ClientBloc`

**Files:**
- Modify: `features/feature_client/lib/src/presentation/bloc/client_state.dart`
- Modify: `features/feature_client/lib/src/presentation/bloc/client_bloc.dart`

- [ ] **Step 1: Change `client_state.dart`**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

part 'client_state.freezed.dart';

@freezed
sealed class ClientState with _$ClientState {
  const factory ClientState.initial() = ClientInitial;
  const factory ClientState.loading() = ClientLoading;
  const factory ClientState.success({
    required List<Client> clients,
  }) = ClientSuccess;
  const factory ClientState.error({
    required Failure failure,
  }) = ClientError;
}
```

Note: `import 'package:mollar_core/mollar_core.dart'` is new — `Failure` lives there.

- [ ] **Step 2: Regenerate Freezed for `feature_client`**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client && /Users/sebastiancardonahenao/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
```

Expected: `client_state.freezed.dart` regenerated with `failure: Failure` field on `ClientError`. Build completes successfully.

- [ ] **Step 3: Update all `emit(ClientError(...))` calls in `client_bloc.dart`**

Replace every occurrence of:
```dart
(f) => emit(ClientError(message: f.message))
(f) async => emit(ClientError(message: f.message))
```

With:
```dart
(f) => emit(ClientError(failure: f))
(f) async => emit(ClientError(failure: f))
```

There are 7 occurrences total (one per `fold` call in `_onLoad`, `_onSearch`, `_onCreate` ×2, `_onUpdate` ×2, `_onDelete` ×2). After the change, no `message` field references should remain.

Verify with:
```bash
grep -n "message" /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client/lib/src/presentation/bloc/client_bloc.dart
```

Expected: no output.

---

## Task 5: Update `client_bloc_test.dart`

**Files:**
- Modify: `features/feature_client/test/presentation/bloc/client_bloc_test.dart`

After Task 4, the test file won't compile because it references `ClientError(message: 'db error')`.

- [ ] **Step 1: Replace both `ClientError(message: ...)` assertions**

Find and replace these two occurrences (they appear in the load-failure and create-failure tests):

```dart
// Was:
const ClientError(message: 'db error'),
// Becomes:
ClientError(failure: const CacheFailure('db error')),
```

Both changes are identical. After replacement, the test file should have no `ClientError(message:` references.

Verify:
```bash
grep -n "ClientError(message" /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client/test/presentation/bloc/client_bloc_test.dart
```

Expected: no output.

- [ ] **Step 2: Run BLoC tests → green**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client && /Users/sebastiancardonahenao/development/flutter/bin/flutter test test/presentation/bloc/
```

Expected: All BLoC tests pass.

Note: `client_list_page.dart` and `client_picker_page.dart` still reference `ClientError(:final message)` — they won't compile yet. That is fixed in Task 8.

- [ ] **Step 3: Commit state + bloc changes**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && git add features/feature_client/lib/src/presentation/bloc/ features/feature_client/test/presentation/bloc/ && git commit -m "refactor(client): ClientState.error holds Failure; BLoC emits failure directly"
```

---

## Task 6: Add Phase 1 l10n keys

**Files:**
- Modify: `core/mollar_l10n/l10n/strings.csv`

- [ ] **Step 1: Append Phase 1 error keys to the end of `strings.csv`**

Add after the last line of the file:

```csv
errorGeneric,Error inesperado,Unexpected error,Error inesperat
errorClientNameEmpty,El nombre es obligatorio,Name is required,El nom és obligatori
errorEmailEmpty,El correo es obligatorio,Email is required,El correu és obligatori
errorEmailInvalidFormat,Formato de correo no válido,Invalid email format,Format de correu no vàlid
errorPhoneEmpty,El teléfono es obligatorio,Phone is required,El telèfon és obligatori
errorPhoneInvalidFormat,Teléfono español no válido,Invalid Spanish phone,Telèfon espanyol no vàlid
errorTaxIdEmpty,El NIF/CIF/NIE es obligatorio,Tax ID is required,El NIF/CIF/NIE és obligatori
errorTaxIdInvalidNif,NIF no válido,Invalid NIF,NIF no vàlid
errorTaxIdInvalidNie,NIE no válido,Invalid NIE,NIE no vàlid
errorTaxIdInvalidCif,CIF no válido,Invalid CIF,CIF no vàlid
```

Phase 2–4 keys (`errorProductNameEmpty`, `errorMoneyNegative`, `errorMoneyInvalidFormat`, `errorInvoiceSeriesEmpty`, `errorInvoiceSeriesInvalid`) are added in their respective branches.

- [ ] **Step 2: Run l10n generation**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && dart pub global run melos run l10n
```

Expected: ARB files updated; `AppLocalizations` regenerated with new getter methods.

- [ ] **Step 3: Verify new keys appear in generated code**

```bash
grep -c "errorGeneric\|errorClientName\|errorEmail\|errorPhone\|errorTaxId" /Users/sebastiancardonahenao/Projects/MollarTPV/core/mollar_l10n/lib/src/l10n/app_localizations.dart
```

Expected: count ≥ 10 (one line per key per generated getter).

- [ ] **Step 4: Commit l10n changes**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && git add core/mollar_l10n/ && git commit -m "feat(l10n): add Phase 1 validation error keys (client + taxId)"
```

---

## Task 7: Create `FailureL10n` extension + tests

**Files:**
- Create: `features/feature_client/test/presentation/utils/failure_l10n_test.dart`
- Create: `features/feature_client/lib/src/presentation/utils/failure_l10n.dart`

- [ ] **Step 1: Write the failing test**

Create `features/feature_client/test/presentation/utils/failure_l10n_test.dart`:

```dart
import 'package:feature_client/src/presentation/utils/failure_l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

class MockL10n extends Mock implements AppLocalizations {}

void main() {
  late MockL10n l10n;

  setUp(() {
    l10n = MockL10n();
    when(() => l10n.errorGeneric).thenReturn('Unexpected error');
    when(() => l10n.errorClientNameEmpty).thenReturn('Name is required');
    when(() => l10n.errorEmailEmpty).thenReturn('Email is required');
    when(() => l10n.errorEmailInvalidFormat).thenReturn('Invalid email format');
    when(() => l10n.errorPhoneEmpty).thenReturn('Phone is required');
    when(() => l10n.errorPhoneInvalidFormat).thenReturn('Invalid Spanish phone');
    when(() => l10n.errorTaxIdEmpty).thenReturn('Tax ID is required');
    when(() => l10n.errorTaxIdInvalidNif).thenReturn('Invalid NIF');
    when(() => l10n.errorTaxIdInvalidNie).thenReturn('Invalid NIE');
    when(() => l10n.errorTaxIdInvalidCif).thenReturn('Invalid CIF');
  });

  group('FailureL10n.toLocalizedMessage', () {
    test('non-ValidationFailure returns errorGeneric', () {
      expect(
        const CacheFailure('db error').toLocalizedMessage(l10n),
        'Unexpected error',
      );
    });

    test('ClientNameValidationError.empty → errorClientNameEmpty', () {
      expect(
        const ValidationFailure(ClientNameValidationError.empty)
            .toLocalizedMessage(l10n),
        'Name is required',
      );
    });

    test('EmailValidationError.empty → errorEmailEmpty', () {
      expect(
        const ValidationFailure(EmailValidationError.empty)
            .toLocalizedMessage(l10n),
        'Email is required',
      );
    });

    test('EmailValidationError.invalidFormat → errorEmailInvalidFormat', () {
      expect(
        const ValidationFailure(EmailValidationError.invalidFormat)
            .toLocalizedMessage(l10n),
        'Invalid email format',
      );
    });

    test('PhoneNumberValidationError.empty → errorPhoneEmpty', () {
      expect(
        const ValidationFailure(PhoneNumberValidationError.empty)
            .toLocalizedMessage(l10n),
        'Phone is required',
      );
    });

    test(
        'PhoneNumberValidationError.invalidFormat → errorPhoneInvalidFormat',
        () {
      expect(
        const ValidationFailure(PhoneNumberValidationError.invalidFormat)
            .toLocalizedMessage(l10n),
        'Invalid Spanish phone',
      );
    });

    test('SpanishTaxIdValidationError.empty → errorTaxIdEmpty', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.empty)
            .toLocalizedMessage(l10n),
        'Tax ID is required',
      );
    });

    test('SpanishTaxIdValidationError.invalidNif → errorTaxIdInvalidNif', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.invalidNif)
            .toLocalizedMessage(l10n),
        'Invalid NIF',
      );
    });

    test('SpanishTaxIdValidationError.invalidNie → errorTaxIdInvalidNie', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.invalidNie)
            .toLocalizedMessage(l10n),
        'Invalid NIE',
      );
    });

    test('SpanishTaxIdValidationError.invalidCif → errorTaxIdInvalidCif', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.invalidCif)
            .toLocalizedMessage(l10n),
        'Invalid CIF',
      );
    });

    test('unknown code (no mapping in this feature) falls back to code.name',
        () {
      // MoneyValidationError is defined in mollar_core but has no entry in
      // feature_client's extension — it falls through to `return code.name`.
      expect(
        const ValidationFailure(MoneyValidationError.negative)
            .toLocalizedMessage(l10n),
        'negative',
      );
    });
  });
}
```

- [ ] **Step 2: Run test → compile error (expected — file doesn't exist yet)**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client && /Users/sebastiancardonahenao/development/flutter/bin/flutter test test/presentation/utils/failure_l10n_test.dart
```

Expected: compile error — `failure_l10n.dart` target import not found.

- [ ] **Step 3: Create `failure_l10n.dart`**

Create `features/feature_client/lib/src/presentation/utils/failure_l10n.dart`:

```dart
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

extension FailureL10n on Failure {
  /// Maps this [Failure] to a user-facing localized string.
  ///
  /// Only handles error codes this feature can produce. Unknown
  /// [ValidationFailure] codes fall back to `code.name` (debug-visible).
  /// Non-validation failures (e.g. [CacheFailure]) return [errorGeneric].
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
```

- [ ] **Step 4: Run FailureL10n tests → green**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client && /Users/sebastiancardonahenao/development/flutter/bin/flutter test test/presentation/utils/failure_l10n_test.dart
```

Expected: All 11 tests pass.

---

## Task 8: Update UI pages to use `FailureL10n` extension

**Files:**
- Modify: `features/feature_client/lib/src/presentation/pages/client_list_page.dart`
- Modify: `features/feature_client/lib/src/presentation/pages/client_picker_page.dart`

Both pages have:
```dart
ClientError(:final message) => Center(child: Text(message)),
```
This won't compile after Task 4 (no `message` field). Update both.

- [ ] **Step 1: Update `client_list_page.dart`**

1. Add import (after existing imports, alphabetically by package name):
```dart
import 'package:feature_client/src/presentation/utils/failure_l10n.dart';
```

2. Replace the error branch in the `BlocBuilder`:
```dart
// Was:
ClientError(:final message) => Center(
    child: Text(message),
  ),
// Becomes:
ClientError(:final failure) => Center(
    child: Text(failure.toLocalizedMessage(context.l10n)),
  ),
```

- [ ] **Step 2: Update `client_picker_page.dart`**

1. Add import:
```dart
import 'package:feature_client/src/presentation/utils/failure_l10n.dart';
```

2. Replace the error branch:
```dart
// Was:
ClientError(:final message) => Center(
    child: Text(message),
  ),
// Becomes:
ClientError(:final failure) => Center(
    child: Text(failure.toLocalizedMessage(context.l10n)),
  ),
```

- [ ] **Step 3: Run full `feature_client` tests + analyze → clean**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV/features/feature_client && /Users/sebastiancardonahenao/development/flutter/bin/flutter test && /Users/sebastiancardonahenao/development/flutter/bin/flutter analyze
```

Expected: All tests pass; analyze reports no issues.

- [ ] **Step 4: Commit presentation layer changes**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && git add features/feature_client/lib/src/presentation/utils/ features/feature_client/lib/src/presentation/pages/ features/feature_client/test/presentation/utils/ && git commit -m "feat(client): FailureL10n extension; UI maps Failure to localized string"
```

---

## Task 9: Full test suite green

- [ ] **Step 1: Run all workspace tests**

```bash
cd /Users/sebastiancardonahenao/Projects/MollarTPV && dart pub global run melos run test
```

Expected: All packages pass. Zero compile errors. Zero test failures.

- [ ] **Step 2: Fix any stragglers**

Common failure types and how to diagnose:

| Symptom | Fix |
|---|---|
| `ClientError(message: ...)` compile error | Check all test files for this pattern; replace with `failure: const XxxFailure(...)` |
| `f.message contains '...'` assertion fails | The message is now `code.name`; assert on the enum code instead |
| `ValidationFailure('string')` compile error | Missed a VO file; replace with `ValidationFailure(XxxError.value)` |
| Missing import `failure_l10n.dart` | Add import to the page file |

- [ ] **Step 3: Verify no string-based ValidationFailure calls remain anywhere**

```bash
grep -r "ValidationFailure('" /Users/sebastiancardonahenao/Projects/MollarTPV/core /Users/sebastiancardonahenao/Projects/MollarTPV/features --include="*.dart"
```

Expected: no output.

---

## Future Phases (reference only — not in this branch)

### Phase 2 (`refactor/catalog-value-objects`)

- Add `ProductNameValidationError { empty }` to `core/mollar_catalog_domain/lib/src/value_objects/product_name.dart`
- Add `Money.parse(String)` method using `MoneyValidationError.invalidFormat` for text field input
- Add Phase 2 l10n keys to `strings.csv`: `errorProductNameEmpty`, `errorMoneyNegative`, `errorMoneyInvalidFormat`
- Create `features/feature_catalog/lib/src/presentation/utils/failure_l10n.dart` (handles `ProductNameValidationError` + `MoneyValidationError`)
- Update `CatalogState.error` from `message: String` → `failure: Failure`

### Phase 3 (`refactor/invoice-value-objects`)

- Create `core/mollar_core/lib/src/value_objects/invoice_series.dart` with `InvoiceSeriesValidationError { empty, notAlphanumeric }`
- Add Phase 3 l10n keys: `errorInvoiceSeriesEmpty`, `errorInvoiceSeriesInvalid`
- Create `features/feature_invoice/lib/src/presentation/utils/failure_l10n.dart` (handles `InvoiceSeriesValidationError` + `MoneyValidationError`)
- Update `InvoiceState.error` from `message: String` → `failure: Failure`

### Phase 4 (`refactor/settings-value-objects`)

- Create `features/feature_settings/lib/src/presentation/utils/failure_l10n.dart` (handles `SpanishTaxIdValidationError` + `InvoiceSeriesValidationError` — no new enums or l10n keys)
- Update `SettingsState.error` from `message: String` → `failure: Failure`
