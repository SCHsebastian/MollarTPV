# Validation Error Enums — Design Spec

**Date:** 2026-03-27
**Branch:** `refactor/client-ubiquitous-lang` (final Client context branch)
**Status:** Approved, ready for implementation

---

## Problem

`ValidationFailure` currently holds a raw `String message`. This means:

1. Domain objects hardcode locale strings (e.g. Spanish in client VOs, English in `SpanishTaxId`) — wrong layer.
2. The UI has no machine-readable error code to map to a localized string.
3. Adding a new locale requires editing every value object.

---

## Goal

Every `ValidationFailure` carries an `Enum code` that identifies the exact error. The UI widget maps the enum to a localized string via `context.l10n`. Domain objects are locale-agnostic.

---

## Design

### 1. `ValidationFailure` (in `mollar_core`)

Replace `String message` parameter with `Enum code`. Satisfy the base class `Failure(message)` by passing `code.name` — preserves debug/log output.

```dart
// core/mollar_core/lib/src/failures/failure.dart
final class ValidationFailure extends Failure {
  const ValidationFailure(this.code) : super(code.name);
  final Enum code;
}
```

`ServerFailure` and `CacheFailure` are **not changed** — they continue using `String message`.

`fromTrusted()` in every VO throws `StateError(f.message)` which resolves to `StateError(f.code.name)` — no change needed at call sites.

---

### 2. Per-VO error enums

One enum per value object, defined at the top of the VO's own file. Enum vocabulary lives next to the logic that produces it.

**`core/mollar_client_domain`:**

```dart
// client_name.dart
enum ClientNameValidationError { empty }

// email.dart
enum EmailValidationError { empty, invalidFormat }

// phone_number.dart
enum PhoneNumberValidationError { empty, invalidFormat }
```

**`core/mollar_core`:**

```dart
// spanish_tax_id.dart
enum SpanishTaxIdValidationError { empty, invalidNif, invalidNie, invalidCif }
```

Updated `create()` pattern (Email as example):

```dart
static Either<ValidationFailure, Email> create(String raw) {
  final trimmed = raw.trim().toLowerCase();
  if (trimmed.isEmpty)
    return const Left(ValidationFailure(EmailValidationError.empty));
  if (!_emailRegex.hasMatch(trimmed))
    return const Left(ValidationFailure(EmailValidationError.invalidFormat));
  return Right(Email._(trimmed));
}
```

**Out of scope:** `Money` and `Province` — no UI forms yet. Add enums when forms are built (YAGNI).

---

### 3. State change (`feature_client`)

`ClientError` carries the whole `Failure` instead of a pre-formatted string:

```dart
// client_state.dart (freezed)
const factory ClientState.error({required Failure failure}) = ClientError;
```

`ClientBloc` passes the failure through:

```dart
// before
(f) => emit(ClientError(message: f.message))

// after
(f) => emit(ClientError(failure: f))
```

No business logic changes. The compiler flags every consumer of the old `message` field.

---

### 4. UI mapping — `FailureL10n` extension

A single extension method in `feature_client`'s presentation layer maps any `Failure` to a localized string.

**File:** `features/feature_client/lib/src/presentation/utils/failure_l10n.dart`

```dart
extension FailureL10n on Failure {
  String toLocalizedMessage(AppLocalizations l10n) {
    if (this is! ValidationFailure) return l10n.errorGeneric;
    final code = (this as ValidationFailure).code;

    if (code is ClientNameValidationError) return switch (code) {
      ClientNameValidationError.empty => l10n.errorClientNameEmpty,
    };
    if (code is EmailValidationError) return switch (code) {
      EmailValidationError.empty         => l10n.errorEmailEmpty,
      EmailValidationError.invalidFormat => l10n.errorEmailInvalidFormat,
    };
    if (code is PhoneNumberValidationError) return switch (code) {
      PhoneNumberValidationError.empty         => l10n.errorPhoneEmpty,
      PhoneNumberValidationError.invalidFormat => l10n.errorPhoneInvalidFormat,
    };
    if (code is SpanishTaxIdValidationError) return switch (code) {
      SpanishTaxIdValidationError.empty      => l10n.errorTaxIdEmpty,
      SpanishTaxIdValidationError.invalidNif => l10n.errorTaxIdInvalidNif,
      SpanishTaxIdValidationError.invalidNie => l10n.errorTaxIdInvalidNie,
      SpanishTaxIdValidationError.invalidCif => l10n.errorTaxIdInvalidCif,
    };

    return code.name; // safe fallback for unregistered enums
  }
}
```

Widget usage:

```dart
if (state is ClientError)
  Text(state.failure.toLocalizedMessage(context.l10n))
```

---

### 5. New l10n keys (`mollar_l10n/l10n/strings.csv`)

| key | es | en | ca |
|---|---|---|---|
| `errorGeneric` | Error inesperado | Unexpected error | Error inesperat |
| `errorClientNameEmpty` | El nombre es obligatorio | Name is required | El nom és obligatori |
| `errorEmailEmpty` | El correo es obligatorio | Email is required | El correu és obligatori |
| `errorEmailInvalidFormat` | Formato de correo no válido | Invalid email format | Format de correu no vàlid |
| `errorPhoneEmpty` | El teléfono es obligatorio | Phone is required | El telèfon és obligatori |
| `errorPhoneInvalidFormat` | Teléfono español no válido | Invalid Spanish phone | Telèfon espanyol no vàlid |
| `errorTaxIdEmpty` | El NIF/CIF/NIE es obligatorio | Tax ID is required | El NIF/CIF/NIE és obligatori |
| `errorTaxIdInvalidNif` | NIF no válido | Invalid NIF | NIF no vàlid |
| `errorTaxIdInvalidNie` | NIE no válido | Invalid NIE | NIE no vàlid |
| `errorTaxIdInvalidCif` | CIF no válido | Invalid CIF | CIF no vàlid |

---

## Affected Files

| File | Change |
|---|---|
| `core/mollar_core/lib/src/failures/failure.dart` | `ValidationFailure`: `String` → `Enum code` |
| `core/mollar_core/lib/src/value_objects/spanish_tax_id.dart` | Add `SpanishTaxIdValidationError` enum, update `parse()` |
| `core/mollar_client_domain/lib/src/value_objects/client_name.dart` | Add `ClientNameValidationError`, update `create()` |
| `core/mollar_client_domain/lib/src/value_objects/email.dart` | Add `EmailValidationError`, update `create()` |
| `core/mollar_client_domain/lib/src/value_objects/phone_number.dart` | Add `PhoneNumberValidationError`, update `create()` |
| `features/feature_client/lib/src/presentation/utils/failure_l10n.dart` | Create `FailureL10n` extension |
| `features/feature_client/lib/src/presentation/bloc/client_state.dart` | `ClientError`: `message: String` → `failure: Failure` |
| `features/feature_client/lib/src/presentation/bloc/client_bloc.dart` | Emit `failure` not `message` |
| `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart` | Use `.toLocalizedMessage()` |
| `core/mollar_l10n/l10n/strings.csv` | Add 10 new error keys (ES/EN/CA) |
| All VO tests + BLoC/use case tests | Update `ValidationFailure(...)` calls to use enums |

## Not in Scope

- `Money`, `Province` VOs — add enums when UI forms are built
- Other feature BLoC states (`feature_catalog`, `feature_invoice`) — each feature applies this pattern when its forms are built
- `SpanishTaxId` test for specific NIF/NIE/CIF letter validation errors — existing tests cover format; enum granularity is additive

---

## Testing

- **VO tests:** Assert `failure.code == EmailValidationError.invalidFormat` instead of string content checks
- **BLoC tests:** Assert `ClientError` state holds the correct `Failure` type; use `isA<ValidationFailure>()` + `.code` checks
- **`FailureL10n` extension:** Pure unit test — mock `AppLocalizations`, assert correct key called per enum value
