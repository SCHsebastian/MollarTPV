# Validation Error Enums — Design Spec

**Date:** 2026-03-27
**Scope:** Phases 1–5 (all DDD refactor contexts)
**Status:** Approved, ready for implementation

---

## Problem

`ValidationFailure` currently holds a raw `String message`. This means:

1. Domain objects hardcode locale strings — wrong layer.
2. The UI has no machine-readable error code to map to a localized string.
3. Adding a new locale requires editing every value object.

---

## Goal

Every `ValidationFailure` carries an `Enum code` identifying the exact error. UI widgets map the enum to a localized string via `context.l10n`. Domain objects are locale-agnostic.

---

## Core Change (applies to ALL phases)

### `ValidationFailure` — `mollar_core`

```dart
// core/mollar_core/lib/src/failures/failure.dart
final class ValidationFailure extends Failure {
  const ValidationFailure(this.code) : super(code.name);
  final Enum code;
}
```

`ServerFailure` and `CacheFailure` are **not changed** — they continue using `String message`.

`fromTrusted()` in every VO: `throw StateError(f.message)` resolves to `throw StateError(f.code.name)` — no change needed at call sites.

---

## Per-Phase Enum Inventory

### Phase 1 — Client Context

**Package:** `mollar_client_domain`

```dart
// client_name.dart
enum ClientNameValidationError { empty }

// email.dart
enum EmailValidationError { empty, invalidFormat }

// phone_number.dart
enum PhoneNumberValidationError { empty, invalidFormat }
```

**Package:** `mollar_core`

```dart
// spanish_tax_id.dart
enum SpanishTaxIdValidationError { empty, invalidNif, invalidNie, invalidCif }
```

---

### Phase 2 — Catalog Context

**Package:** `mollar_catalog_domain`

```dart
// product_name.dart
enum ProductNameValidationError { empty }
```

**Package:** `mollar_core` (Money is a shared core VO used by Catalog, Invoice, POS)

```dart
// money.dart
enum MoneyValidationError { negative, invalidFormat }
```

`invalidFormat` covers non-numeric string input when constructing `Money` from a text field.
`negative` covers amounts < 0.

`Category.name` stays `String` (KISS decision from Phase 2 plan) — no VO, no enum.

---

### Phase 3 — Invoice Context

**Package:** `mollar_core` (`InvoiceSeries` lives in `mollar_core` — shared by Invoice + Settings)

```dart
// invoice_series.dart
enum InvoiceSeriesValidationError { empty, notAlphanumeric }
```

`notAlphanumeric` covers series prefixes with spaces or special characters.

No additional VOs introduced in Phase 3 beyond `InvoiceSeries` — all monetary migrations use `Money` (Phase 2 enum covers it).

---

### Phase 4 — Settings Context

No new VOs. `BusinessConfig` uses:
- `SpanishTaxId` → `SpanishTaxIdValidationError` (Phase 1)
- `InvoiceSeries` → `InvoiceSeriesValidationError` (Phase 3)

No new enums needed.

---

### Phase 5 — App Event Bus

No value objects, no validation errors. Pure infrastructure — not in scope.

---

## Complete Enum Inventory

| Enum | Values | Package | Phase |
|---|---|---|---|
| `SpanishTaxIdValidationError` | `empty, invalidNif, invalidNie, invalidCif` | `mollar_core` | 1 |
| `MoneyValidationError` | `negative, invalidFormat` | `mollar_core` | 2 |
| `InvoiceSeriesValidationError` | `empty, notAlphanumeric` | `mollar_core` | 3 |
| `ClientNameValidationError` | `empty` | `mollar_client_domain` | 1 |
| `EmailValidationError` | `empty, invalidFormat` | `mollar_client_domain` | 1 |
| `PhoneNumberValidationError` | `empty, invalidFormat` | `mollar_client_domain` | 1 |
| `ProductNameValidationError` | `empty` | `mollar_catalog_domain` | 2 |

---

## State Changes Per Feature

Each feature's `XxxError` state transitions from `message: String` to `failure: Failure`:

```dart
// pattern — applied in feature_client (Phase 1), feature_catalog (Phase 2),
// feature_invoice (Phase 3), feature_settings (Phase 4)
const factory XxxState.error({required Failure failure}) = XxxError;
```

BLoC emits:
```dart
(f) => emit(XxxError(failure: f))  // replaces (f) => emit(XxxError(message: f.message))
```

---

## UI Mapping — `FailureL10n` Extension

Each feature's presentation layer defines its own extension that handles all error codes it can encounter. This keeps features decoupled — `feature_catalog` does not need to import `mollar_client_domain`.

**File location per feature:** `lib/src/presentation/utils/failure_l10n.dart`

### `feature_client` (Phase 1)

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
    return code.name;
  }
}
```

### `feature_catalog` (Phase 2)

Handles `ProductNameValidationError` + `MoneyValidationError`. SpanishTaxId and other client-specific errors are not in scope for Catalog forms.

```dart
if (code is ProductNameValidationError) return switch (code) {
  ProductNameValidationError.empty => l10n.errorProductNameEmpty,
};
if (code is MoneyValidationError) return switch (code) {
  MoneyValidationError.negative     => l10n.errorMoneyNegative,
  MoneyValidationError.invalidFormat => l10n.errorMoneyInvalidFormat,
};
```

### `feature_invoice` (Phase 3)

Handles `InvoiceSeriesValidationError` + `MoneyValidationError`.

```dart
if (code is InvoiceSeriesValidationError) return switch (code) {
  InvoiceSeriesValidationError.empty           => l10n.errorInvoiceSeriesEmpty,
  InvoiceSeriesValidationError.notAlphanumeric => l10n.errorInvoiceSeriesInvalid,
};
if (code is MoneyValidationError) return switch (code) {
  MoneyValidationError.negative      => l10n.errorMoneyNegative,
  MoneyValidationError.invalidFormat => l10n.errorMoneyInvalidFormat,
};
```

### `feature_settings` (Phase 4)

Handles `SpanishTaxIdValidationError` + `InvoiceSeriesValidationError`.

```dart
if (code is SpanishTaxIdValidationError) return switch (code) { ... };
if (code is InvoiceSeriesValidationError) return switch (code) { ... };
```

### Widget usage (same pattern everywhere)

```dart
if (state is XxxError)
  Text(state.failure.toLocalizedMessage(context.l10n))
```

---

## l10n Keys (`mollar_l10n/strings.csv`)

All keys added once — used by whichever feature needs them.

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
| `errorProductNameEmpty` | El nombre del producto es obligatorio | Product name is required | El nom del producte és obligatori |
| `errorMoneyNegative` | El importe no puede ser negativo | Amount cannot be negative | L'import no pot ser negatiu |
| `errorMoneyInvalidFormat` | Formato de importe no válido | Invalid amount format | Format d'import no vàlid |
| `errorInvoiceSeriesEmpty` | La serie de factura es obligatoria | Invoice series is required | La sèrie de factura és obligatòria |
| `errorInvoiceSeriesInvalid` | La serie debe ser alfanumérica en mayúsculas | Series must be uppercase alphanumeric | La sèrie ha de ser alfanumèrica en majúscules |

---

## Implementation Order

This is a **breaking change** — the compiler catches every `ValidationFailure('string')` call site. Apply in phase order:

1. **Phase 1** — `ValidationFailure` core change + `SpanishTaxIdValidationError` + all 3 client VOs + `feature_client` state/bloc/extension + l10n keys (Phase 1 rows)
2. **Phase 2** — `MoneyValidationError` + `ProductNameValidationError` + `feature_catalog` state/bloc/extension + l10n keys (Phase 2 rows)
3. **Phase 3** — `InvoiceSeriesValidationError` + `feature_invoice` extension + l10n keys (Phase 3 rows)
4. **Phase 4** — `feature_settings` extension (reuses Phase 1 + Phase 3 enums, no new keys)
5. **Phase 5** — Not applicable (no validation)

Each phase's enum work is included in that phase's `refactor/{context}-value-objects` branch.

---

## Testing

- **VO tests:** Assert `failure.code == EmailValidationError.invalidFormat` (not string content)
- **BLoC tests:** Assert `XxxError` holds the correct `Failure` with expected `.code`
- **`FailureL10n` extension:** Unit test with mock `AppLocalizations` — assert correct key per enum value
- **Exhaustive switch:** Dart's `switch` on sealed enums is exhaustive — compiler enforces every case is handled

---

## Not in Scope

- `Province` VO — `Province.fromCode()` throws for unknown codes (internal use only, no user input form)
- `Category.name` — stays `String` (Phase 2 KISS decision)
- Phase 5 / App Event Bus — no validation errors
