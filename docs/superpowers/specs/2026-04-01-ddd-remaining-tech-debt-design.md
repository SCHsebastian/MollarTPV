# DDD Remaining Tech Debt — Value Objects, Formz & l10n

**Date:** 2026-04-01
**Status:** Draft
**Scope:** Fix all 5 remaining findings from the DDD audit

## Problem Statement

The DDD audit identified 5 unfixed items — all violations of the Value Object pattern or presentation-layer hygiene:

| # | Finding | Impact |
|---|---------|--------|
| 1 | BusinessConfig has 9 raw String fields | Domain logic bypass, no self-validation |
| 2 | Settings page has no Formz integration | Validation duplicated in UI, not delegated to VOs |
| 3 | TaxBreakdown.tipoImpositivo is a raw double | Inconsistent with Money/IvaType pattern |
| 4 | Client form has 2 hardcoded Spanish labels | l10n violation |
| 5 | Client address fields are raw Strings | Same as #1 but in Client entity |

## Approach

**One branch per bounded context**, merged sequentially per DDD_RULES.md:

1. `ddd/core-shared-vos` — Shared VOs in `mollar_core`
2. `ddd/business-config-vos` — Business-specific VOs + entity migration in `mollar_business_domain`
3. `ddd/client-address-vos` — Client entity migration in `mollar_client_domain` + l10n fix in `feature_client`
4. `ddd/tax-rate-vo` — TaxRate VO in `mollar_core` + TaxBreakdown migration in `mollar_invoice_domain`
5. `ddd/settings-formz` — BusinessSettingsFormCubit in `feature_settings`

Each branch merges to `main` before the next starts.

---

## Branch 1: `ddd/core-shared-vos`

### New Value Objects in `core/mollar_core/lib/src/value_objects/`

All follow the `@freezed` pattern (like `ClientName`) with `create()` returning `Either<ValidationFailure, T>` and `fromTrusted()` throwing on invalid data.

#### StreetAddress

- **File:** `street_address.dart`
- **Validation:** Non-empty after trim, max 200 characters
- **Error enum:** `StreetAddressValidationError { empty, tooLong }`

```dart
@freezed
abstract class StreetAddress with _$StreetAddress {
  const factory StreetAddress._(String value) = _StreetAddress;

  static Either<ValidationFailure, StreetAddress> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(StreetAddressValidationError.empty));
    }
    if (trimmed.length > 200) {
      return const Left(ValidationFailure(StreetAddressValidationError.tooLong));
    }
    return Right(StreetAddress._(trimmed));
  }

  static StreetAddress fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

#### PostalCode

- **File:** `postal_code.dart`
- **Validation:** Exactly 5 digits (Spanish format). Format-only, no range check.
- **Error enum:** `PostalCodeValidationError { empty, invalidFormat }`

```dart
@freezed
abstract class PostalCode with _$PostalCode {
  const factory PostalCode._(String value) = _PostalCode;

  static final _pattern = RegExp(r'^\d{5}$');

  static Either<ValidationFailure, PostalCode> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(PostalCodeValidationError.empty));
    }
    if (!_pattern.hasMatch(trimmed)) {
      return const Left(ValidationFailure(PostalCodeValidationError.invalidFormat));
    }
    return Right(PostalCode._(trimmed));
  }

  static PostalCode fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

#### City

- **File:** `city.dart`
- **Validation:** Non-empty after trim, max 100 characters
- **Error enum:** `CityValidationError { empty, tooLong }`

```dart
@freezed
abstract class City with _$City {
  const factory City._(String value) = _City;

  static Either<ValidationFailure, City> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(CityValidationError.empty));
    }
    if (trimmed.length > 100) {
      return const Left(ValidationFailure(CityValidationError.tooLong));
    }
    return Right(City._(trimmed));
  }

  static City fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

#### CountryCode

- **File:** `country_code.dart`
- **Validation:** Exactly 2 uppercase ASCII letters (ISO 3166-1 alpha-2)
- **Error enum:** `CountryCodeValidationError { empty, invalidFormat }`
- **Note:** Stores uppercase. `create()` uppercases input for convenience.

```dart
@freezed
abstract class CountryCode with _$CountryCode {
  const factory CountryCode._(String value) = _CountryCode;

  static final _pattern = RegExp(r'^[A-Z]{2}$');

  static Either<ValidationFailure, CountryCode> create(String raw) {
    final upper = raw.trim().toUpperCase();
    if (upper.isEmpty) {
      return const Left(ValidationFailure(CountryCodeValidationError.empty));
    }
    if (!_pattern.hasMatch(upper)) {
      return const Left(ValidationFailure(CountryCodeValidationError.invalidFormat));
    }
    return Right(CountryCode._(upper));
  }

  static CountryCode fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

#### TaxRate

- **File:** `tax_rate.dart`
- **Pattern:** `@immutable final class` (like `Money`) — wraps a double, may need formatting.
- **Validation:** Finite, 0 <= value <= 100
- **Error enum:** `TaxRateValidationError { negative, exceedsMax, invalidFormat }`

```dart
@immutable
final class TaxRate {
  const TaxRate._(this.value);

  final double value;

  static Either<ValidationFailure, TaxRate> create(double rate) {
    if (rate.isNaN || rate.isInfinite) {
      return const Left(ValidationFailure(TaxRateValidationError.invalidFormat));
    }
    if (rate < 0) {
      return const Left(ValidationFailure(TaxRateValidationError.negative));
    }
    if (rate > 100) {
      return const Left(ValidationFailure(TaxRateValidationError.exceedsMax));
    }
    return Right(TaxRate._(rate));
  }

  static TaxRate fromTrusted(double rate) =>
      create(rate).getOrElse((f) => throw StateError(f.message));

  /// Formats as percentage string for display (e.g., "21%").
  String toPercentString() => '${value.toStringAsFixed(0)}%';

  /// Formats with 2 decimals for Verifactu XML serialization.
  String toFixedString() => value.toStringAsFixed(2);

  @override
  bool operator ==(Object other) => other is TaxRate && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => toPercentString();
}
```

### Exports

Add all new VOs + their error enums to `core/mollar_core/lib/mollar_core.dart` barrel file.

### Tests

Each VO gets a dedicated test file in `core/mollar_core/test/value_objects/`:

- `street_address_test.dart` — empty, whitespace-only, valid, too long, fromTrusted
- `postal_code_test.dart` — empty, 4 digits, 6 digits, letters, valid "28001", fromTrusted
- `city_test.dart` — empty, whitespace-only, valid, too long, fromTrusted
- `country_code_test.dart` — empty, "E" (too short), "ESP" (too long), "es" (lowercased → valid), "ES" valid, fromTrusted
- `tax_rate_test.dart` — NaN, infinite, -1, 0 (valid), 21 (valid), 100 (valid), 101 (invalid), toPercentString, toFixedString, fromTrusted

---

## Branch 2: `ddd/business-config-vos`

### New Value Objects in `core/mollar_business_domain/lib/src/value_objects/`

These are business-context-specific. Same `@freezed` pattern.

#### BusinessName (nombreRazon)

- **File:** `business_name.dart`
- **Validation:** Non-empty after trim, max 200 characters
- **Error enum:** `BusinessNameValidationError { empty, tooLong }`

#### CommercialName (nombreComercial)

- **File:** `commercial_name.dart`
- **Validation:** Non-empty after trim (if provided — the field is nullable at entity level), max 200 characters
- **Error enum:** `CommercialNameValidationError { empty, tooLong }`
- **Note:** The entity field remains `CommercialName?`. The VO itself does not allow empty — if the user leaves it blank, the entity stores `null`, not an empty CommercialName.

#### InstallationNumber

- **File:** `installation_number.dart`
- **Validation:** Non-empty after trim
- **Error enum:** `InstallationNumberValidationError { empty }`

#### SoftwareId

- **File:** `software_id.dart`
- **Validation:** Non-empty after trim
- **Error enum:** `SoftwareIdValidationError { empty }`

#### SoftwareVersion

- **File:** `software_version.dart`
- **Validation:** Non-empty after trim
- **Error enum:** `SoftwareVersionValidationError { empty }`

#### SoftwareName

- **File:** `software_name.dart`
- **Validation:** Non-empty after trim
- **Error enum:** `SoftwareNameValidationError { empty }`
- **Note:** The default value `'Mollar TPV'` is applied in `SaveBusinessConfigUseCase` (as a constant), not on the entity. The VO itself has no default.

### Entity Migration: BusinessConfig

Update `core/mollar_business_domain/lib/src/entities/business_config.dart`:

```dart
@freezed
abstract class BusinessConfig with _$BusinessConfig {
  const BusinessConfig._();

  const factory BusinessConfig({
    required SpanishTaxId nif,
    required BusinessName nombreRazon,           // was String
    CommercialName? nombreComercial,              // was String?
    required StreetAddress street,                // was String
    required PostalCode postalCode,               // was String
    required City city,                           // was String
    required Province province,
    required CountryCode countryCode,                      // was String 'ES', default applied in use case
    required InvoiceSeries invoiceSeriesPrefix,
    required InstallationNumber installationNumber, // was String
    required SoftwareId softwareId,                 // was String
    required SoftwareVersion softwareVersion,       // was String
    required SoftwareName softwareName,                    // was String, default applied in use case
    NetworkId? networkId,                           // was String?
  }) = _BusinessConfig;

  bool get isComplete =>
      street.value.isNotEmpty &&      // VOs guarantee non-empty, so this is always true now
      postalCode.value.isNotEmpty &&   // but we keep the getter for backward compat
      installationNumber.value.isNotEmpty;

  String get fullAddress =>
      '${street.value}, ${postalCode.value} ${city.value} (${province.name})';
}
```

**`isComplete` simplification:** Since all required VOs are non-empty by construction, `isComplete` is now always `true` for a valid `BusinessConfig`. We keep the getter but simplify its body — the compiler enforces what runtime checks used to.

#### NetworkId

- **File:** `network_id.dart` in `mollar_business_domain`
- **Validation:** Non-empty after trim (nullable at entity level, same pattern as CommercialName)
- **Error enum:** `NetworkIdValidationError { empty }`

### Exports

Add all new VOs to `core/mollar_business_domain/lib/mollar_business_domain.dart`.

### Data Layer Updates

#### Repository: `business_config_repository_impl.dart`

Update `_toDomain()` to use `fromTrusted()` for each new VO:

```dart
BusinessConfig _toDomain(BusinessConfigRecord record) {
  return BusinessConfig(
    nif: _nifConverter.fromSql(record.nif),
    nombreRazon: BusinessName.fromTrusted(record.nombreRazon),
    nombreComercial: record.nombreComercial != null
        ? CommercialName.fromTrusted(record.nombreComercial!)
        : null,
    street: StreetAddress.fromTrusted(record.street),
    postalCode: PostalCode.fromTrusted(record.postalCode),
    city: City.fromTrusted(record.city),
    province: Province.fromCode(record.province)
        ?? Province.fromName(record.province)
        ?? Province.values.first,
    countryCode: CountryCode.fromTrusted(record.countryCode),
    invoiceSeriesPrefix: InvoiceSeries.fromTrusted(record.invoiceSeriesPrefix),
    installationNumber: InstallationNumber.fromTrusted(record.installationNumber),
    softwareId: SoftwareId.fromTrusted(record.softwareId),
    softwareVersion: SoftwareVersion.fromTrusted(record.softwareVersion),
    softwareName: SoftwareName.fromTrusted(record.softwareName),
    networkId: record.networkId != null
        ? NetworkId.fromTrusted(record.networkId!)
        : null,
  );
}
```

Update `saveConfig()` to extract `.value` from each VO when building the Companion.

#### Use Case: `save_business_config_use_case.dart`

Validate all raw string inputs through VOs before constructing the entity. Add `create()` calls for `BusinessName`, `StreetAddress`, `PostalCode`, `City`, `InstallationNumber`. Return `Left(ValidationFailure(...))` on any failure.

`SaveBusinessConfigParams` stays with raw Strings — it's the use case's job to validate and convert.

### Tests

- Unit tests for each new VO in `core/mollar_business_domain/test/value_objects/`
- Update existing `BusinessConfig` tests to use VOs
- Update `SaveBusinessConfigUseCase` tests to verify validation failures

### Drift Tables

`BusinessConfigs` table stays unchanged — it stores raw strings. The VO conversion happens in the repository layer (`_toDomain` / `saveConfig`). No migration needed.

---

## Branch 3: `ddd/client-address-vos`

### Entity Migration: Client

Update `core/mollar_client_domain/lib/src/entities/client.dart`:

```dart
@freezed
abstract class Client with _$Client {
  const factory Client({
    required String id,
    required SpanishTaxId nif,
    required ClientName name,
    Email? email,
    PhoneNumber? phone,
    StreetAddress? street,     // was String?
    PostalCode? postalCode,    // was String?
    City? city,                // was String?
    Province? province,
  }) = _Client;

  const Client._();

  bool get canReceiveInvoice => true;

  bool get hasCompleteAddress =>
      street != null &&
      postalCode != null &&
      city != null &&
      province != null;

  bool get hasContactInfo => email != null || phone != null;
}
```

### Data Layer Updates

Update `feature_client` repository to use `fromTrusted()` on DB reads and `.value` on writes. Same pattern as BusinessConfig.

Update `CreateClientParams` and `UpdateClientParams` — these keep raw Strings. Use cases validate via `create()` and convert empty strings to `null`.

Update `ClientFormCubit.submit()` — replace the manual trim-and-null logic for street/postalCode/city with VO `create()` calls:

```dart
final street = state.street.value.trim().isEmpty
    ? null
    : StreetAddress.create(state.street.value).getOrElse(
        (_) => throw StateError('street validated above'),
      );
```

### Client Form l10n Fix

In `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart`:

**Line 149:** `'Correo electrónico'` → Add l10n key `fieldEmail` to `strings.csv` and use `l10n.fieldEmail`

**Line 163:** `'Teléfono'` → Add l10n key `fieldPhone` to `strings.csv` and use `l10n.fieldPhone`

New CSV rows:
```
fieldEmail,Correo electrónico,Email,Correu electrònic
fieldPhone,Teléfono,Phone,Telèfon
```

Then run `melos run l10n` to regenerate ARB files.

### Client Form Address Fields as FormzInputs

Since we're already touching the client form and adding address VOs, we should also convert the raw `String street/postalCode/city` fields in `ClientFormState` to proper `FormzInput` types. This completes the Formz pattern for the client form:

#### New FormzInputs in `feature_client/lib/src/presentation/form/inputs/`:

- `street_input.dart` — `FormzInput<String, StreetAddressValidationError>`, delegates to `StreetAddress.create()`. Optional: returns `null` (valid) for empty input since street is nullable.
- `postal_code_input.dart` — `FormzInput<String, PostalCodeValidationError>`, delegates to `PostalCode.create()`. Optional: returns `null` for empty.
- `city_input.dart` — `FormzInput<String, CityValidationError>`, delegates to `City.create()`. Optional: returns `null` for empty.

**Key pattern for optional FormzInputs:** Since address fields are optional on Client, the validator returns `null` (valid) when the input is empty. It only validates when the user has typed something:

```dart
class StreetInput extends FormzInput<String, StreetAddressValidationError> {
  const StreetInput.pure() : super.pure('');
  const StreetInput.dirty(super.value) : super.dirty();

  @override
  StreetAddressValidationError? validator(String value) {
    if (value.trim().isEmpty) return null; // optional field
    return StreetAddress.create(value).fold(
      (f) => f.code as StreetAddressValidationError,
      (_) => null,
    );
  }
}
```

Update `ClientFormState` to use these inputs and include them in `isValid`.

### Tests

- Update client repository tests
- Update client form cubit tests for new FormzInputs
- Update create/update use case tests

---

## Branch 4: `ddd/tax-rate-vo`

### Entity Migration: TaxBreakdown

Update `core/mollar_invoice_domain/lib/src/entities/tax_breakdown.dart`:

```dart
@freezed
abstract class TaxBreakdown with _$TaxBreakdown {
  const factory TaxBreakdown({
    required IvaType ivaType,
    required TaxRate tipoImpositivo,    // was double
    required Money baseImponible,
    required Money cuotaIva,
  }) = _TaxBreakdown;
}
```

### Cascading Updates

#### `TaxBreakdownCalculator`

Change `tipoImpositivo: rate` to `tipoImpositivo: TaxRate.fromTrusted(rate)` — the rate comes from `IvaType.rate` which is always valid.

#### `feature_invoice` data layer

- `invoice_repository_impl.dart` — `_toDomain`: use `TaxRate.fromTrusted(b.tipoImpositivo)`, save: use `.value`
- `invoice_dao.dart` — write `breakdown.tipoImpositivo.value`
- `xml_generation_service.dart` — `XmlTaxBreakdown.tipoImpositivo` stays `double` (it's a data transfer object for XML). Extract `.value` when constructing from domain.
- `receipt_pdf_builder.dart` — use `b.tipoImpositivo.toPercentString()` instead of `'${b.tipoImpositivo.toStringAsFixed(0)}%'`
- `invoice_detail_content.dart` — same: use `toPercentString()`
- `submission_repository_impl.dart` — extract `.value` when mapping

#### Drift Table

`InvoiceTaxBreakdowns.tipoImpositivo` stays `RealColumn` — no migration. Conversion in repository layer.

### Tests

Update all test files that construct `TaxBreakdown` with raw `double` to use `TaxRate.fromTrusted(21)` etc. Files affected:
- `tax_breakdown_calculator_test.dart`
- `issue_invoice_use_case_test.dart`
- `void_invoice_use_case_test.dart`
- `issue_rectificativa_use_case_test.dart`
- `process_sale_use_case_test.dart`
- `xml_generation_service_test.dart`
- `receipt_pdf_builder_test.dart`
- `invoice_qr_integration_test.dart`
- `invoice_hash_integration_test.dart`

---

## Branch 5: `ddd/settings-formz`

### Architecture Change

The Settings page currently uses a **BLoC with raw TextEditingControllers and inline validators**. Per CLAUDE.md, forms should use the **Form Cubit** pattern:

- New `BusinessSettingsFormCubit` (Cubit, not BLoC) — handles field changes and form submission
- New `BusinessSettingsFormState` — Equatable data class with FormzInputs
- Existing `BusinessSettingsBloc` — keeps handling load (read-only, screen BLoC pattern). Save responsibility moves to the form cubit.

### New FormzInputs in `feature_settings/lib/src/presentation/form/inputs/`

Each delegates validation to its domain VO:

| Input | VO | Notes |
|-------|----|-------|
| `NifInput` | `SpanishTaxId.parse()` | Same pattern as client's NifInput |
| `BusinessNameInput` | `BusinessName.create()` | Required |
| `CommercialNameInput` | `CommercialName.create()` | Optional (valid when empty) |
| `StreetInput` | `StreetAddress.create()` | Required (not optional like client) |
| `PostalCodeInput` | `PostalCode.create()` | Required |
| `CityInput` | `City.create()` | Required |
| `InstallationNumberInput` | `InstallationNumber.create()` | Required |

Province, InvoiceSeries — not FormzInputs (they're dropdowns with fixed valid values).

### BusinessSettingsFormState

```dart
class BusinessSettingsFormState extends Equatable {
  const BusinessSettingsFormState({
    this.nif = const NifInput.pure(),
    this.businessName = const BusinessNameInput.pure(),
    this.commercialName = const CommercialNameInput.pure(),
    this.street = const StreetInput.pure(),
    this.postalCode = const PostalCodeInput.pure(),
    this.city = const CityInput.pure(),
    this.installationNumber = const InstallationNumberInput.pure(),
    this.province,
    this.invoiceSeriesPrefix = 'A',
    this.status = FormzSubmissionStatus.initial,
    this.submissionError,
  });

  final NifInput nif;
  final BusinessNameInput businessName;
  final CommercialNameInput commercialName;
  final StreetInput street;
  final PostalCodeInput postalCode;
  final CityInput city;
  final InstallationNumberInput installationNumber;
  final Province? province;
  final String invoiceSeriesPrefix;
  final FormzSubmissionStatus status;
  final Failure? submissionError;

  bool get isValid => Formz.validate([
        nif, businessName, commercialName, street,
        postalCode, city, installationNumber,
      ]) && province != null;

  // copyWith, props...
}
```

### BusinessSettingsFormCubit

```dart
class BusinessSettingsFormCubit extends Cubit<BusinessSettingsFormState> {
  BusinessSettingsFormCubit({
    required SaveBusinessConfigUseCase saveBusinessConfigUseCase,
  }) : _saveConfig = saveBusinessConfigUseCase,
       super(const BusinessSettingsFormState());

  final SaveBusinessConfigUseCase _saveConfig;

  void initialize(BusinessConfig config) { /* populate from existing config */ }

  void onNifChanged(String value) => ...;
  void onBusinessNameChanged(String value) => ...;
  // ... one method per field

  Future<void> submit() async {
    // Mark all dirty, check isValid
    // Call _saveConfig with raw strings (use case validates)
    // Emit success/failure
  }
}
```

### Page Refactor

`BusinessSettingsPage` changes:
- Remove all inline `validator:` callbacks — FormzInputs handle validation
- Remove `_formKey` / `Form` widget — Formz tracks validity, not Flutter Form
- Add `BlocProvider` for `BusinessSettingsFormCubit` in the route builder
- `BlocConsumer` on the BLoC still handles the initial load. On load success → call `formCubit.initialize(config)`
- `BlocListener` on the form cubit detects `FormzSubmissionStatus.success` → show snackbar, tell BLoC to reload
- Each `MollarTextField.onChanged` calls the form cubit
- Each `MollarTextField.errorText` reads from form state's `displayError`
- Save button checks `formState.isValid`

### Event Simplification

`BusinessSettingsEvent.saveRequested` can be removed (save goes through form cubit now). The BLoC only has `loadRequested`.

### DI Registration

Register `BusinessSettingsFormCubit` as a **factory** in `settings_injection.dart`.

### Tests

- New `BusinessSettingsFormCubit` tests — mock `SaveBusinessConfigUseCase`, test field changes, validation, submit success/failure
- Update `BusinessSettingsBloc` tests — remove save-related tests
- FormzInput unit tests for each new input

---

## Summary of New Files

### Branch 1 (mollar_core)
- 5 VO files + 5 test files
- Barrel file update

### Branch 2 (mollar_business_domain)
- 7 VO files (BusinessName, CommercialName, InstallationNumber, SoftwareId, SoftwareVersion, SoftwareName, NetworkId) + 7 test files
- Entity update + repository update + use case update
- Barrel file update

### Branch 3 (mollar_client_domain + feature_client)
- Entity update
- 3 FormzInput files (StreetInput, PostalCodeInput, CityInput)
- ClientFormState update, ClientFormCubit update
- 2 l10n CSV rows + regenerate
- Repository + use case updates

### Branch 4 (mollar_invoice_domain)
- Entity update (TaxBreakdown)
- TaxBreakdownCalculator update
- 6+ data layer file updates in feature_invoice
- ~10 test file updates

### Branch 5 (feature_settings)
- 7 FormzInput files
- BusinessSettingsFormState + BusinessSettingsFormCubit (new files)
- BusinessSettingsPage refactor
- Event simplification
- DI update
- New cubit tests + input tests

---

## Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| TaxRate change breaks Verifactu hash | TaxRate.value is the same double — hash computation uses `.value` or `.toFixedString()`, no semantic change |
| BusinessConfig isComplete always true | This is correct — VOs enforce non-empty at construction time. The guard becomes a compile-time guarantee. |
| Large test update surface in Branch 4 | Changes are mechanical (wrap `21` with `TaxRate.fromTrusted(21)`) — low risk |
| Settings form cubit introduces new state | Follows the exact pattern already proven in ClientFormCubit — no new patterns |

## Non-Goals

- Province VO — already an enum, adequate
- Drift table migrations — not needed, VOs map at the repository layer
- Postal code range validation — deferred, format-only is sufficient
- Client form full address validation (cross-field: postal code matches province) — already exists in Settings, not needed in Client form where address is optional
