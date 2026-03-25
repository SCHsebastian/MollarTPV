# Input Validation, Spanish Provinces & Design System Extraction

**Date:** 2026-03-25
**Status:** Approved
**Branch:** `feat/sp4-qr-pdf-receipt` (current)

## Problem

1. **Missing input validation:** Forms across the app (client, settings, catalog, rectificativa) lack domain-level validation — NIF fields only check "not empty" (checksum exists in `SpanishTaxId.parse()` but isn't wired to UI), postal codes have no format check, prices accept >2 decimals, and no `maxLength` constraints exist.
2. **Province is free text:** Both client and business settings store province as a raw `String`. Spanish provinces are a finite, well-defined set of 52 values with codes that map to postal code prefixes — free text invites typos and prevents cross-validation.
3. **Form boilerplate:** Every form reinvents `TextFormField` decoration, error styling, and focus management. The design system has specialized atoms (`MollarCurrencyField`, `MollarNumberField`) but no general-purpose text field or dropdown.

## Solution

Three coordinated changes:

1. **Domain validators + formatters** in `mollar_core` — pure functions following existing `String? Function(String?)` convention, reusing `SpanishTaxId.parse()`.
2. **`Province` value object** in `mollar_core` — `@immutable`, const list, code+name pairs. Uses a simpler pattern than `SpanishTaxId` (nullable returns instead of `Either`) because `Province` represents a finite lookup set, not parsed user input.
3. **Design system atoms** — `MollarTextField`, `MollarDropdownField<T>`, `MollarSectionHeader` extracted from existing patterns.

## Requirements

- Validators are pure functions at domain level — no l10n dependency (error messages passed by caller)
- Input formatters prevent invalid keystrokes where UX is clear (postal code digits-only, currency max 2 decimals)
- Province dropdown sorted alphabetically by name, stores code in DB
- Postal code ↔ province cross-validation (first 2 digits of CP = province code)
- All existing forms updated to use new components + validators
- Design system components follow existing `MollarCurrencyField` conventions (Theme-aware, `errorText` external, 12px border radius)
- New `MollarTextField` uses intrinsic sizing (no forced `SizedBox(height:)`) per project rule "no forced sizes"
- Existing `MollarCurrencyField`/`MollarNumberField` have `SizedBox(height: 48)` — noted as tech debt but out of scope for this spec

---

## Part 1: Domain Layer (`mollar_core`)

### 1.1 Province Value Object

**File:** `core/mollar_core/lib/src/value_objects/province.dart`

Uses a simpler pattern than `SpanishTaxId`: `@immutable`, private constructor, equality by code, nullable returns (not `Either`) because it's a finite lookup set, not parsed user input.

```dart
@immutable
class Province {
  const Province._(this.code, this.name);

  /// Two-digit INE code ("01" – "52").
  final String code;

  /// Official province name (e.g., "Barcelona", "Madrid").
  final String name;

  /// All 52 Spanish provinces sorted alphabetically by name.
  /// Sort follows Spanish locale conventions (accented vowels sort with
  /// their base letter: Á=A, É=E, etc.).
  /// A unit test asserts this order is correct.
  static const List<Province> values = [
    Province._('15', 'A Coruña'),
    Province._('01', 'Álava'),
    Province._('02', 'Albacete'),
    Province._('03', 'Alicante'),
    Province._('04', 'Almería'),
    Province._('33', 'Asturias'),
    Province._('05', 'Ávila'),
    Province._('06', 'Badajoz'),
    Province._('08', 'Barcelona'),
    Province._('48', 'Bizkaia'),
    Province._('09', 'Burgos'),
    Province._('10', 'Cáceres'),
    Province._('11', 'Cádiz'),
    Province._('39', 'Cantabria'),
    Province._('12', 'Castellón'),
    Province._('51', 'Ceuta'),
    Province._('13', 'Ciudad Real'),
    Province._('14', 'Córdoba'),
    Province._('16', 'Cuenca'),
    Province._('20', 'Gipuzkoa'),
    Province._('17', 'Girona'),
    Province._('18', 'Granada'),
    Province._('19', 'Guadalajara'),
    Province._('21', 'Huelva'),
    Province._('22', 'Huesca'),
    Province._('07', 'Illes Balears'),
    Province._('23', 'Jaén'),
    Province._('26', 'La Rioja'),
    Province._('35', 'Las Palmas'),
    Province._('24', 'León'),
    Province._('25', 'Lleida'),
    Province._('27', 'Lugo'),
    Province._('28', 'Madrid'),
    Province._('29', 'Málaga'),
    Province._('52', 'Melilla'),
    Province._('30', 'Murcia'),
    Province._('31', 'Navarra'),
    Province._('32', 'Ourense'),
    Province._('34', 'Palencia'),
    Province._('36', 'Pontevedra'),
    Province._('37', 'Salamanca'),
    Province._('38', 'Santa Cruz de Tenerife'),
    Province._('40', 'Segovia'),
    Province._('41', 'Sevilla'),
    Province._('42', 'Soria'),
    Province._('43', 'Tarragona'),
    Province._('44', 'Teruel'),
    Province._('45', 'Toledo'),
    Province._('46', 'Valencia'),
    Province._('47', 'Valladolid'),
    Province._('49', 'Zamora'),
    Province._('50', 'Zaragoza'),
  ];

  /// Index by code for O(1) lookup.
  static final Map<String, Province> _byCode = {
    for (final p in values) p.code: p,
  };

  /// Lookup by INE code. Returns null if not found.
  static Province? fromCode(String code) => _byCode[code];

  /// Lookup by name (case-insensitive). For DB migration from free-text.
  static Province? fromName(String name) {
    final lower = name.toLowerCase();
    for (final p in values) {
      if (p.name.toLowerCase() == lower) return p;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is Province && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => '$name ($code)';
}
```

**Barrel export:** Add to `mollar_core.dart`:
```dart
export 'src/value_objects/province.dart';
```

### 1.2 Validators

**File:** `core/mollar_core/lib/src/validators/field_validators.dart`

Pure functions returning `String?` (null = valid). Error messages passed by the caller (l10n at the call site). This matches the existing inline validator convention but centralizes the logic.

```dart
/// Validates that [value] is not null or empty after trimming.
String? validateRequired(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return errorMessage;
  return null;
}

/// Validates that [value] does not exceed [max] characters.
String? validateMaxLength(String? value, {required int max, required String errorMessage}) {
  if (value != null && value.trim().length > max) return errorMessage;
  return null;
}

/// Validates a Spanish NIF/CIF/NIE using full checksum (reuses SpanishTaxId.parse).
String? validateSpanishTaxId(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null; // Use validateRequired separately
  return SpanishTaxId.parse(value).fold((_) => errorMessage, (_) => null);
}

/// Validates a Spanish postal code: exactly 5 digits, prefix 01-52.
String? validatePostalCode(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final v = value.trim();
  if (v.length != 5 || int.tryParse(v) == null) return errorMessage;
  final prefix = int.parse(v.substring(0, 2));
  if (prefix < 1 || prefix > 52) return errorMessage;
  return null;
}

/// Cross-validates postal code prefix against selected province code.
String? validatePostalCodeMatchesProvince(
  String? postalCode,
  Province? province, {
  required String errorMessage,
}) {
  if (postalCode == null || postalCode.trim().length < 2 || province == null) {
    return null;
  }
  final cpPrefix = postalCode.trim().substring(0, 2);
  if (cpPrefix != province.code) return errorMessage;
  return null;
}

/// Validates that [value] parses to a positive number (uses comma→dot convention).
String? validatePositiveAmount(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = double.tryParse(value.replaceAll(',', '.'));
  if (parsed == null || parsed <= 0) return errorMessage;
  return null;
}

/// Validates that [value] has at most [max] decimal places.
String? validateMaxDecimals(String? value, {required int max, required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final normalized = value.replaceAll(',', '.');
  final dotIndex = normalized.indexOf('.');
  if (dotIndex == -1) return null;
  if (normalized.length - dotIndex - 1 > max) return errorMessage;
  return null;
}
```

**Barrel export:** Add to `mollar_core.dart`:
```dart
export 'src/validators/field_validators.dart';
```

**Composing validators in UI (example):**
```dart
validator: (v) =>
    validateRequired(v, errorMessage: l10n.clientValidationNifRequired) ??
    validateSpanishTaxId(v, errorMessage: l10n.validationInvalidNif),
```

### 1.3 Input Formatters

**File:** `core/mollar_core/lib/src/formatters/input_formatters.dart`

```dart
/// Allows only digits, max 5 characters. For Spanish postal codes.
class PostalCodeFormatter extends TextInputFormatter { ... }

/// Allows digits + one decimal separator (, or .), max [maxDecimals] after separator.
/// Optionally allows negative sign if [allowNegative] is true.
class CurrencyInputFormatter extends TextInputFormatter {
  const CurrencyInputFormatter({this.maxDecimals = 2, this.allowNegative = false});
  final int maxDecimals;
  final bool allowNegative;
}

/// Forces all alphabetic input to uppercase. For NIF/CIF/NIE fields.
class UpperCaseFormatter extends TextInputFormatter { ... }
```

**Barrel export:** Add to `mollar_core.dart`:
```dart
export 'src/formatters/input_formatters.dart';
```

---

## Part 2: Design System (`mollar_design_system`)

### 2.1 MollarTextField — Atom

**File:** `core/mollar_design_system/lib/src/atoms/mollar_text_field.dart`

A `TextFormField` wrapper that follows `MollarCurrencyField` visual conventions (label above, error below, same colors/borders from Theme). Key difference: uses `TextFormField` to integrate with Flutter's `Form` widget.

```dart
class MollarTextField extends StatelessWidget {
  const MollarTextField({
    required this.label,
    this.controller,
    this.onChanged,
    this.errorText,
    this.prefixIcon,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.onFieldSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.maxLength,              // Hard character limit (shows counter)
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;           // External error (e.g., from Bloc)
  final IconData? prefixIcon;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;  // Form-integrated validation
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final int? maxLength;              // Maps to TextFormField.maxLength
  final int maxLines;
}
```

**Sizing:** Uses intrinsic height (no `SizedBox` wrapper) per project rule "no forced sizes". This differs from `MollarCurrencyField` which has `SizedBox(height: 48)` — that's existing tech debt, not a pattern to follow.

**Styling:** Same as `MollarCurrencyField` — reads `Theme.of(context).colorScheme` and `.textTheme`, uses error container for error state, 12px border radius, same border widths.

**Note on `MollarCurrencyField`:** It uses `TextField` (not `TextFormField`), so it does not participate in `Form.validate()`. This is existing tech debt but out of scope for this spec — `MollarCurrencyField` is used only in the POS numpad flow which has its own validation via `PaymentBloc`. The new `CurrencyInputFormatter` from this spec is designed for `MollarTextField`-based currency inputs in forms (e.g., catalog PVP, rectificativa amount), not for `MollarCurrencyField`.

### 2.2 MollarDropdownField<T> — Atom

**File:** `core/mollar_design_system/lib/src/atoms/mollar_dropdown_field.dart`

```dart
class MollarDropdownField<T> extends StatelessWidget {
  const MollarDropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.prefixIcon,
    this.errorText,
    this.validator,
    super.key,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final IconData? prefixIcon;
  final String? errorText;
  final String? Function(T?)? validator;
}
```

**Styling:** Matches `MollarTextField` — same label-above pattern, same border/color logic.

### 2.3 MollarSectionHeader — Atom

**File:** `core/mollar_design_system/lib/src/atoms/mollar_section_header.dart`

Extracted from `_SectionHeader` in `business_settings_page.dart`. Identical implementation:

```dart
class MollarSectionHeader extends StatelessWidget {
  const MollarSectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
```

### 2.4 Barrel File Updates

Add to `mollar_design_system.dart`:
```dart
// Atoms
export 'src/atoms/mollar_dropdown_field.dart';
export 'src/atoms/mollar_section_header.dart';
export 'src/atoms/mollar_text_field.dart';
```

---

## Part 3: Form Updates

### 3.1 Client Form Dialog (`feature_client`)

**Changes:**
- Replace all 6 `TextFormField` with `MollarTextField`
- Replace province `TextFormField` with `MollarDropdownField<Province>`
- Add `UpperCaseFormatter` to NIF field
- Add `PostalCodeFormatter` to postal code field
- Wire validators: `validateRequired`, `validateSpanishTaxId`, `validatePostalCode`, `validateMaxLength`, `validatePostalCodeMatchesProvince`
- Remove `_provinceCtrl` and `_provinceFocus` — replaced by `Province? _selectedProvince` state
- Update `_submit()` to pass `_selectedProvince?.code` instead of free text

**Validator wiring example (NIF):**
```dart
MollarTextField(
  label: context.l10n.fieldNifCifNie,
  controller: _nifCtrl,
  focusNode: _nifFocus,
  prefixIcon: Icons.badge_outlined,
  textCapitalization: TextCapitalization.characters,
  inputFormatters: [UpperCaseFormatter()],
  textInputAction: TextInputAction.next,
  autofocus: !_isEditing,
  validator: (v) =>
      validateRequired(v, errorMessage: context.l10n.clientValidationNifRequired) ??
      validateSpanishTaxId(v, errorMessage: context.l10n.validationInvalidNif),
  onFieldSubmitted: (_) => _nameFocus.requestFocus(),
),
```

### 3.2 Business Settings Page (`feature_settings`)

**Changes:**
- Replace all `TextFormField` with `MollarTextField`
- Replace province `TextFormField` with `MollarDropdownField<Province>`
- Replace invoice series `DropdownButtonFormField` with `MollarDropdownField<String>`
- Replace `_SectionHeader` with `MollarSectionHeader`
- Add formatters: `UpperCaseFormatter` (NIF), `PostalCodeFormatter` (CP)
- Wire all validators with l10n error messages
- Remove `_provinceController` and `_provinceFocus` — replaced by `Province? _selectedProvince`
- Update `_populateForm()` to resolve `Province.fromCode()` or `Province.fromName()` for migration
- Update `_onSave()` to pass `_selectedProvince!.code`

### 3.3 Catalog Page (`feature_catalog`)

**Changes:**
- Replace product form `TextFormField` widgets with `MollarTextField`
- Replace category form `TextFormField` with `MollarTextField`
- Replace `DropdownButtonFormField<IvaType>` with `MollarDropdownField<IvaType>`
- Replace `DropdownButtonFormField<String?>` (category) with `MollarDropdownField<String?>`
- Add `CurrencyInputFormatter(maxDecimals: 2)` to PVP field
- Add `validateMaxLength` to name (100), ticketName (40), barcode (50)
- Add `validateMaxDecimals(max: 2)` to price validator chain

### 3.4 Rectificativa Page (`feature_invoice`)

**Changes:**
- Replace adjustment `TextField` widgets with `MollarTextField`
- Add `CurrencyInputFormatter(maxDecimals: 2, allowNegative: true)` to amount field
- Add `validateMaxDecimals(max: 2)` to amount and unit price validators
- Add `validateMaxLength(500)` to description field
- Replace line item `DropdownButtonFormField<IvaType>` with `MollarDropdownField<IvaType>`

### 3.5 Data Model Impact

| Entity | Field | Before | After | DB Column |
|--------|-------|--------|-------|-----------|
| `Client` | `province` | `String?` | `Province?` | `text` (stores code) |
| `BusinessConfig` | `province` | `String` | `Province` | `text` (stores code) |

**DAO mapping:** Province columns stay `text` in Drift. DAOs map using `Province.fromCode()` on read and `province.code` on write. This matches how `SpanishTaxId` is already stored as its `.value` string.

**Migration from free text:** When loading old data where province is a name string, `Province.fromName()` provides a fallback lookup. If neither code nor name matches, the field is treated as null (client) or requires re-entry (settings).

### 3.6 New L10n Keys Required

| Key | ES | EN | CA |
|-----|----|----|-----|
| `validationInvalidNif` | NIF/CIF/NIE no válido | Invalid NIF/CIF/NIE | NIF/CIF/NIE no vàlid |
| `validationInvalidPostalCode` | Código postal no válido | Invalid postal code | Codi postal no vàlid |
| `validationPostalCodeProvinceMismatch` | El CP no coincide con la provincia | Postal code doesn't match province | El CP no coincideix amb la província |
| `validationMaxLength` | Máximo {max} caracteres | Maximum {max} characters | Màxim {max} caràcters |
| `validationMaxDecimals` | Máximo {max} decimales | Maximum {max} decimals | Màxim {max} decimals |
| `validationPositiveAmount` | Debe ser mayor que 0 | Must be greater than 0 | Ha de ser més gran que 0 |

Note: `validationPositiveAmount` can reuse existing `catalogValidationPricePositive` where appropriate, but a generic key is cleaner for cross-feature use.

---

## Testing Strategy

### Domain Tests (`mollar_core`)

**Province:**
- `fromCode` with valid codes ("01", "28", "52") and invalid ("00", "53", "99")
- `fromName` case-insensitive ("madrid", "MADRID", "Madrid") and unknown names
- `values` list has exactly 52 entries
- `values` list is sorted alphabetically by name (assert `values[i].name <= values[i+1].name` using Spanish locale collation)
- Equality: same code = equal, different code = not equal

**field_validators:**
- `validateRequired`: null, empty, whitespace-only → error; non-empty → null
- `validateMaxLength`: within limit → null; exceeds → error; null/empty → null (skip)
- `validateSpanishTaxId`: valid NIF/CIF/NIE → null; bad checksum → error; empty → null (skip, use with validateRequired)
- `validatePostalCode`:
  - Valid: "28001", "08010", "01000", "52001"
  - Invalid: "00000" (prefix 00), "53000" (prefix > 52), "99999", "1234" (4 digits), "1234A" (non-digit), null/empty → null (skip)
- `validatePostalCodeMatchesProvince`: matching CP+province → null; mismatch → error; either null → null (skip)
- `validatePositiveAmount`: "10.50" → null; "0" → error; "-5" → error; "abc" → error; null → null
- `validateMaxDecimals`: "10.12" (max 2) → null; "10.123" → error; "10" → null; null → null

**input_formatters:**
- `PostalCodeFormatter`: accepts digits, rejects letters, max 5 chars
- `CurrencyInputFormatter`: accepts "10.50", "10,50"; rejects "10.123" (>2 decimals); rejects second separator; `allowNegative: true` accepts leading "-"
- `UpperCaseFormatter`: "abc" → "ABC"

### Widget Tests (per feature)
- Verify validators fire on form submission with invalid data
- Verify formatters prevent invalid keystrokes
- Verify province dropdown shows all 52 provinces sorted
- Verify CP ↔ province cross-validation triggers correctly

### L10n Note
The `validationMaxLength` and `validationMaxDecimals` keys use ICU `{max}` placeholder syntax. Verify the CSV-to-ARB pipeline supports this (ARB uses `{paramName}` natively, so this should work — but verify during implementation).

---

## Files Changed Summary

### New Files
- `core/mollar_core/lib/src/value_objects/province.dart`
- `core/mollar_core/lib/src/validators/field_validators.dart`
- `core/mollar_core/lib/src/formatters/input_formatters.dart`
- `core/mollar_design_system/lib/src/atoms/mollar_text_field.dart`
- `core/mollar_design_system/lib/src/atoms/mollar_dropdown_field.dart`
- `core/mollar_design_system/lib/src/atoms/mollar_section_header.dart`
- Tests for all new domain + design system files

### Modified Files — Barrel Exports & L10n
- `core/mollar_core/lib/mollar_core.dart` — new exports (province, validators, formatters)
- `core/mollar_design_system/lib/mollar_design_system.dart` — new exports (3 atoms)
- `core/mollar_l10n/l10n/strings.csv` — new validation keys (+ ARB regeneration)

### Modified Files — Entity Type Change Cascade (`String` → `Province`)

Changing `Client.province` from `String?` to `Province?` and `BusinessConfig.province` from `String` to `Province` cascades through:

**Domain entities (+ regenerate freezed):**
- `core/mollar_client_domain/lib/src/entities/client.dart`
- `core/mollar_client_domain/lib/src/entities/client.freezed.dart`
- `core/mollar_business_domain/lib/src/entities/business_config.dart`
- `core/mollar_business_domain/lib/src/entities/business_config.freezed.dart`

**Use cases (parameter type change):**
- `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart`
- `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart`

**BloC events (parameter type change + regenerate freezed):**
- `features/feature_client/lib/src/presentation/bloc/client_event.dart`
- `features/feature_client/lib/src/presentation/bloc/client_event.freezed.dart`
- `features/feature_client/lib/src/presentation/bloc/client_bloc.dart`
- `features/feature_settings/lib/src/presentation/bloc/business_settings_event.dart`
- `features/feature_settings/lib/src/presentation/bloc/business_settings_event.freezed.dart`
- `features/feature_settings/lib/src/presentation/bloc/business_settings_bloc.dart`

**Data layer (DAO mapping: `Province.code` ↔ `Province.fromCode()`):**
- `features/feature_client/lib/src/data/tables/client_tables.dart`
- `features/feature_client/lib/src/data/repositories/client_repository_impl.dart`
- `features/feature_settings/lib/src/data/tables/business_config_tables.dart`
- `features/feature_settings/lib/src/data/repositories/business_config_repository_impl.dart`

**Dev seed (province field in JSON parsing):**
- `app/lib/src/dev/seed_parser.dart`

**Presentation (form updates — also get new DS components + validators):**
- `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart`
- `features/feature_settings/lib/src/presentation/pages/business_settings_page.dart`

### Modified Files — Form Updates Only (no entity cascade)
- `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart`
- `features/feature_invoice/lib/src/presentation/pages/rectificativa_page.dart`

### Modified Files — Tests (update province from String to Province)
- `core/mollar_client_domain/test/entities/client_test.dart`
- `core/mollar_business_domain/test/entities/business_config_test.dart`
- `features/feature_client/test/domain/usecases/create_client_use_case_test.dart`
- `features/feature_client/test/domain/usecases/update_client_use_case_test.dart`
- `features/feature_client/test/presentation/bloc/client_bloc_test.dart`
- `features/feature_client/test/data/tables/client_tables_test.dart`
- `features/feature_settings/test/domain/usecases/save_business_config_use_case_test.dart`
- `features/feature_settings/test/domain/usecases/get_business_config_use_case_test.dart`
- `features/feature_settings/test/presentation/bloc/business_settings_bloc_test.dart`
- `features/feature_settings/test/data/tables/business_config_tables_test.dart`
- `app/test/src/dev/seed_parser_test.dart`
- `app/test/src/dev/seed_service_test.dart`
- `app/test/router/onboarding_guard_test.dart`
- Invoice domain tests reference BusinessConfig but only need province as a string for hash — verify if type change affects them:
  - `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart`
  - `core/mollar_invoice_domain/test/usecases/issue_invoice_clock_guard_test.dart`
  - `core/mollar_invoice_domain/test/usecases/void_invoice_use_case_test.dart`
  - `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart`
  - `features/feature_invoice/test/integration/sp5_integration_test.dart`
