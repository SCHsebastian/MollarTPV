# Input Validation, Spanish Provinces & Design System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add domain-level input validation (NIF checksum, postal code, currency limits), replace free-text province with a typed dropdown of 52 Spanish provinces, and extract reusable form components to the design system.

**Architecture:** Pure validator functions + input formatters in `mollar_core`, `Province` value object alongside `SpanishTaxId`, three new design system atoms (`MollarTextField`, `MollarDropdownField<T>`, `MollarSectionHeader`), then wire everything into existing forms.

**Tech Stack:** Flutter, Dart, fpdart, freezed, drift, flutter_bloc, bloc_test, mocktail

**Spec:** `docs/superpowers/specs/2026-03-25-input-validation-provinces-design-system-design.md`

---

## File Structure

### New Files
| File | Responsibility |
|------|---------------|
| `core/mollar_core/lib/src/value_objects/province.dart` | Province value object (code + name, 52 entries) |
| `core/mollar_core/lib/src/validators/field_validators.dart` | Pure validator functions (required, maxLength, NIF, postal code, currency) |
| `core/mollar_design_system/lib/src/formatters/input_formatters.dart` | TextInputFormatters (PostalCode, Currency, UpperCase) |
| `core/mollar_core/test/value_objects/province_test.dart` | Province unit tests |
| `core/mollar_core/test/validators/field_validators_test.dart` | Validator unit tests |
| `core/mollar_design_system/test/formatters/input_formatters_test.dart` | Formatter unit tests |
| `core/mollar_design_system/lib/src/atoms/mollar_text_field.dart` | Reusable TextFormField wrapper |
| `core/mollar_design_system/lib/src/atoms/mollar_dropdown_field.dart` | Reusable DropdownButtonFormField wrapper |
| `core/mollar_design_system/lib/src/atoms/mollar_section_header.dart` | Section header atom |

### Modified Files
| File | Change |
|------|--------|
| `core/mollar_core/lib/mollar_core.dart` | Add 2 new exports (province, validators) |
| `core/mollar_design_system/lib/mollar_design_system.dart` | Add 4 new exports (3 atoms + formatters) |
| `core/mollar_l10n/l10n/strings.csv` | Add 6 new validation keys |
| `core/mollar_client_domain/lib/src/entities/client.dart` | `province: String?` → `Province?` |
| `core/mollar_business_domain/lib/src/entities/business_config.dart` | `province: String` → `Province` |
| `features/feature_client/lib/src/presentation/bloc/client_event.dart` | `province: String?` → `Province?` |
| `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart` | Province type in params |
| `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart` | Province type in params |
| `features/feature_client/lib/src/presentation/bloc/client_bloc.dart` | Pass Province to use cases |
| `features/feature_client/lib/src/data/repositories/client_repository_impl.dart` | Map Province ↔ code string |
| `features/feature_settings/lib/src/presentation/bloc/business_settings_event.dart` | `province: String` → `Province` |
| `features/feature_settings/lib/src/presentation/bloc/business_settings_bloc.dart` | Pass Province to config |
| `features/feature_settings/lib/src/data/repositories/business_config_repository_impl.dart` | Map Province ↔ code string |
| `app/lib/src/dev/seed_parser.dart` | Parse province from code or name |
| `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart` | Use MollarTextField + MollarDropdownField + validators |
| `features/feature_settings/lib/src/presentation/pages/business_settings_page.dart` | Use DS components + validators |
| `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart` | Use DS components + validators |
| `features/feature_invoice/lib/src/presentation/pages/rectificativa_page.dart` | Use DS components + validators |

---

### Task 1: Province Value Object

**Files:**
- Create: `core/mollar_core/lib/src/value_objects/province.dart`
- Create: `core/mollar_core/test/value_objects/province_test.dart`
- Modify: `core/mollar_core/lib/mollar_core.dart`

- [ ] **Step 1: Write the failing test**

Create `core/mollar_core/test/value_objects/province_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Province', () {
    test('values contains exactly 52 provinces', () {
      expect(Province.values.length, 52);
    });

    test('values is sorted alphabetically by name', () {
      for (var i = 0; i < Province.values.length - 1; i++) {
        final current = Province.values[i].name.toLowerCase();
        final next = Province.values[i + 1].name.toLowerCase();
        expect(
          current.compareTo(next) <= 0,
          isTrue,
          reason: '${Province.values[i].name} should come before '
              '${Province.values[i + 1].name}',
        );
      }
    });

    test('fromCode returns correct province', () {
      final madrid = Province.fromCode('28');
      expect(madrid, isNotNull);
      expect(madrid!.name, 'Madrid');
      expect(madrid.code, '28');
    });

    test('fromCode returns null for invalid code', () {
      expect(Province.fromCode('00'), isNull);
      expect(Province.fromCode('53'), isNull);
      expect(Province.fromCode('99'), isNull);
    });

    test('fromName is case-insensitive', () {
      expect(Province.fromName('madrid')?.code, '28');
      expect(Province.fromName('MADRID')?.code, '28');
      expect(Province.fromName('Madrid')?.code, '28');
    });

    test('fromName returns null for unknown name', () {
      expect(Province.fromName('Atlantis'), isNull);
    });

    test('equality is based on code', () {
      final a = Province.fromCode('28');
      final b = Province.fromCode('28');
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('known provinces have correct codes', () {
      expect(Province.fromCode('08')?.name, 'Barcelona');
      expect(Province.fromCode('07')?.name, 'Illes Balears');
      expect(Province.fromCode('01')?.name, 'Álava');
      expect(Province.fromCode('51')?.name, 'Ceuta');
      expect(Province.fromCode('52')?.name, 'Melilla');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd core/mollar_core && dart test test/value_objects/province_test.dart`
Expected: Compilation error — `Province` not defined yet.

- [ ] **Step 3: Implement Province value object**

Create `core/mollar_core/lib/src/value_objects/province.dart`:

```dart
import 'package:meta/meta.dart';

/// A Spanish province with its INE two-digit code.
///
/// Unlike [SpanishTaxId], this uses nullable returns (not Either) because
/// it represents a finite lookup set, not parsed user input.
@immutable
class Province {
  const Province._(this.code, this.name);

  /// Two-digit INE code ("01" – "52").
  final String code;

  /// Official province name.
  final String name;

  /// All 52 Spanish provinces sorted alphabetically by name.
  /// Sort follows Spanish locale conventions (accented vowels sort with
  /// their base letter: Á=A, É=E, etc.).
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

  static final Map<String, Province> _byCode = {
    for (final p in values) p.code: p,
  };

  /// Lookup by INE code. Returns null if not found.
  static Province? fromCode(String code) => _byCode[code];

  /// Lookup by name (case-insensitive). For migration from free-text data.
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

- [ ] **Step 4: Export from barrel file**

Add to `core/mollar_core/lib/mollar_core.dart`:

```dart
export 'src/value_objects/province.dart';
```

- [ ] **Step 5: Run test to verify it passes**

Run: `cd core/mollar_core && dart test test/value_objects/province_test.dart -r expanded`
Expected: All 8 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_core/lib/src/value_objects/province.dart \
        core/mollar_core/test/value_objects/province_test.dart \
        core/mollar_core/lib/mollar_core.dart
git commit -m "feat(core): add Province value object with 52 Spanish provinces"
```

---

### Task 2: Field Validators

**Files:**
- Create: `core/mollar_core/lib/src/validators/field_validators.dart`
- Create: `core/mollar_core/test/validators/field_validators_test.dart`
- Modify: `core/mollar_core/lib/mollar_core.dart`

- [ ] **Step 1: Write the failing tests**

Create `core/mollar_core/test/validators/field_validators_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  const error = 'error';

  group('validateRequired', () {
    test('returns error for null', () {
      expect(validateRequired(null, errorMessage: error), error);
    });

    test('returns error for empty string', () {
      expect(validateRequired('', errorMessage: error), error);
    });

    test('returns error for whitespace-only', () {
      expect(validateRequired('   ', errorMessage: error), error);
    });

    test('returns null for non-empty string', () {
      expect(validateRequired('hello', errorMessage: error), isNull);
    });
  });

  group('validateMaxLength', () {
    test('returns null when within limit', () {
      expect(validateMaxLength('abc', max: 5, errorMessage: error), isNull);
    });

    test('returns error when exceeding limit', () {
      expect(validateMaxLength('abcdef', max: 5, errorMessage: error), error);
    });

    test('returns null for null input', () {
      expect(validateMaxLength(null, max: 5, errorMessage: error), isNull);
    });

    test('trims before checking length', () {
      expect(validateMaxLength('abc  ', max: 3, errorMessage: error), isNull);
    });
  });

  group('validateSpanishTaxId', () {
    test('returns null for valid NIF', () {
      expect(validateSpanishTaxId('12345678Z', errorMessage: error), isNull);
    });

    test('returns error for invalid NIF checksum', () {
      expect(validateSpanishTaxId('12345678A', errorMessage: error), error);
    });

    test('returns null for empty (use validateRequired separately)', () {
      expect(validateSpanishTaxId('', errorMessage: error), isNull);
    });

    test('returns null for null', () {
      expect(validateSpanishTaxId(null, errorMessage: error), isNull);
    });

    test('returns null for valid CIF', () {
      expect(validateSpanishTaxId('B12345678', errorMessage: error), isNull);
    });

    test('returns null for valid NIE', () {
      expect(validateSpanishTaxId('X1234567L', errorMessage: error), isNull);
    });
  });

  group('validatePostalCode', () {
    test('returns null for valid codes', () {
      expect(validatePostalCode('28001', errorMessage: error), isNull);
      expect(validatePostalCode('08010', errorMessage: error), isNull);
      expect(validatePostalCode('01000', errorMessage: error), isNull);
      expect(validatePostalCode('52001', errorMessage: error), isNull);
    });

    test('returns error for prefix 00', () {
      expect(validatePostalCode('00000', errorMessage: error), error);
    });

    test('returns error for prefix > 52', () {
      expect(validatePostalCode('53000', errorMessage: error), error);
      expect(validatePostalCode('99999', errorMessage: error), error);
    });

    test('returns error for wrong length', () {
      expect(validatePostalCode('1234', errorMessage: error), error);
      expect(validatePostalCode('123456', errorMessage: error), error);
    });

    test('returns error for non-digits', () {
      expect(validatePostalCode('1234A', errorMessage: error), error);
    });

    test('returns null for empty (use validateRequired separately)', () {
      expect(validatePostalCode('', errorMessage: error), isNull);
      expect(validatePostalCode(null, errorMessage: error), isNull);
    });
  });

  group('validatePostalCodeMatchesProvince', () {
    test('returns null when CP matches province', () {
      final madrid = Province.fromCode('28')!;
      expect(
        validatePostalCodeMatchesProvince('28001', madrid, errorMessage: error),
        isNull,
      );
    });

    test('returns error when CP does not match province', () {
      final barcelona = Province.fromCode('08')!;
      expect(
        validatePostalCodeMatchesProvince('28001', barcelona, errorMessage: error),
        error,
      );
    });

    test('returns null when province is null', () {
      expect(
        validatePostalCodeMatchesProvince('28001', null, errorMessage: error),
        isNull,
      );
    });

    test('returns null when CP is too short', () {
      final madrid = Province.fromCode('28')!;
      expect(
        validatePostalCodeMatchesProvince('2', madrid, errorMessage: error),
        isNull,
      );
    });
  });

  group('validatePositiveAmount', () {
    test('returns null for positive number', () {
      expect(validatePositiveAmount('10.50', errorMessage: error), isNull);
    });

    test('returns null for positive with comma', () {
      expect(validatePositiveAmount('10,50', errorMessage: error), isNull);
    });

    test('returns error for zero', () {
      expect(validatePositiveAmount('0', errorMessage: error), error);
    });

    test('returns error for negative', () {
      expect(validatePositiveAmount('-5', errorMessage: error), error);
    });

    test('returns error for non-numeric', () {
      expect(validatePositiveAmount('abc', errorMessage: error), error);
    });

    test('returns null for empty', () {
      expect(validatePositiveAmount('', errorMessage: error), isNull);
      expect(validatePositiveAmount(null, errorMessage: error), isNull);
    });
  });

  group('validateMaxDecimals', () {
    test('returns null for 2 decimals with max 2', () {
      expect(validateMaxDecimals('10.12', max: 2, errorMessage: error), isNull);
    });

    test('returns error for 3 decimals with max 2', () {
      expect(validateMaxDecimals('10.123', max: 2, errorMessage: error), error);
    });

    test('returns null for no decimals', () {
      expect(validateMaxDecimals('10', max: 2, errorMessage: error), isNull);
    });

    test('handles comma separator', () {
      expect(validateMaxDecimals('10,12', max: 2, errorMessage: error), isNull);
      expect(validateMaxDecimals('10,123', max: 2, errorMessage: error), error);
    });

    test('returns null for empty', () {
      expect(validateMaxDecimals(null, max: 2, errorMessage: error), isNull);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd core/mollar_core && dart test test/validators/field_validators_test.dart`
Expected: Compilation error — validators not defined.

- [ ] **Step 3: Implement validators**

Create `core/mollar_core/lib/src/validators/field_validators.dart`:

```dart
import 'package:mollar_core/src/value_objects/province.dart';
import 'package:mollar_core/src/value_objects/spanish_tax_id.dart';

/// Validates that [value] is not null or empty after trimming.
String? validateRequired(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return errorMessage;
  return null;
}

/// Validates that [value] does not exceed [max] characters (after trimming).
String? validateMaxLength(
  String? value, {
  required int max,
  required String errorMessage,
}) {
  if (value != null && value.trim().length > max) return errorMessage;
  return null;
}

/// Validates a Spanish NIF/CIF/NIE using full checksum via [SpanishTaxId.parse].
///
/// Returns null for empty input — combine with [validateRequired] for
/// required NIF fields.
String? validateSpanishTaxId(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  return SpanishTaxId.parse(value).fold((_) => errorMessage, (_) => null);
}

/// Validates a Spanish postal code: exactly 5 digits, prefix in 01–52 range.
String? validatePostalCode(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final v = value.trim();
  if (v.length != 5 || int.tryParse(v) == null) return errorMessage;
  final prefix = int.parse(v.substring(0, 2));
  if (prefix < 1 || prefix > 52) return errorMessage;
  return null;
}

/// Cross-validates postal code prefix against province code.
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

/// Validates that [value] parses to a positive number.
///
/// Handles Spanish comma-as-decimal convention.
String? validatePositiveAmount(String? value, {required String errorMessage}) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = double.tryParse(value.replaceAll(',', '.'));
  if (parsed == null || parsed <= 0) return errorMessage;
  return null;
}

/// Validates that [value] has at most [max] decimal places.
String? validateMaxDecimals(
  String? value, {
  required int max,
  required String errorMessage,
}) {
  if (value == null || value.trim().isEmpty) return null;
  final normalized = value.replaceAll(',', '.');
  final dotIndex = normalized.indexOf('.');
  if (dotIndex == -1) return null;
  if (normalized.length - dotIndex - 1 > max) return errorMessage;
  return null;
}
```

- [ ] **Step 4: Export from barrel file**

Add to `core/mollar_core/lib/mollar_core.dart`:

```dart
export 'src/validators/field_validators.dart';
```

- [ ] **Step 5: Run test to verify it passes**

Run: `cd core/mollar_core && dart test test/validators/field_validators_test.dart -r expanded`
Expected: All tests PASS.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_core/lib/src/validators/field_validators.dart \
        core/mollar_core/test/validators/field_validators_test.dart \
        core/mollar_core/lib/mollar_core.dart
git commit -m "feat(core): add pure domain validator functions"
```

---

### Task 3: Input Formatters

**Files:**
- Create: `core/mollar_design_system/lib/src/formatters/input_formatters.dart`
- Create: `core/mollar_design_system/test/formatters/input_formatters_test.dart`
- Modify: `core/mollar_design_system/lib/mollar_design_system.dart`

**Note:** `mollar_core` is a pure Dart package (no Flutter SDK dependency). `TextInputFormatter` requires `package:flutter/services.dart`, so formatters live in `mollar_design_system` which already depends on Flutter. Formatters are UI-layer input concerns anyway — validators (domain logic) stay in `mollar_core`.

- [ ] **Step 1: Write the failing tests**

Create `core/mollar_design_system/test/formatters/input_formatters_test.dart`:

```dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_design_system/mollar_design_system.dart';

// Helper to simulate TextInputFormatter behavior.
String _applyFormatter(TextInputFormatter formatter, String oldText, String newText) {
  final oldValue = TextEditingValue(text: oldText);
  final newValue = TextEditingValue(
    text: newText,
    selection: TextSelection.collapsed(offset: newText.length),
  );
  return formatter.formatEditUpdate(oldValue, newValue).text;
}

void main() {
  group('PostalCodeFormatter', () {
    final formatter = PostalCodeFormatter();

    test('allows digits', () {
      expect(_applyFormatter(formatter, '', '1'), '1');
      expect(_applyFormatter(formatter, '1', '12'), '12');
      expect(_applyFormatter(formatter, '1234', '12345'), '12345');
    });

    test('rejects letters', () {
      expect(_applyFormatter(formatter, '', 'A'), '');
      expect(_applyFormatter(formatter, '123', '123A'), '123');
    });

    test('rejects more than 5 characters', () {
      expect(_applyFormatter(formatter, '12345', '123456'), '12345');
    });
  });

  group('CurrencyInputFormatter', () {
    final formatter = CurrencyInputFormatter();

    test('allows digits', () {
      expect(_applyFormatter(formatter, '', '1'), '1');
      expect(_applyFormatter(formatter, '1', '10'), '10');
    });

    test('allows one decimal separator', () {
      expect(_applyFormatter(formatter, '10', '10.'), '10.');
      expect(_applyFormatter(formatter, '10', '10,'), '10,');
    });

    test('rejects second separator', () {
      expect(_applyFormatter(formatter, '10.5', '10.5.'), '10.5');
    });

    test('limits decimal places to 2', () {
      expect(_applyFormatter(formatter, '10.1', '10.12'), '10.12');
      expect(_applyFormatter(formatter, '10.12', '10.123'), '10.12');
    });

    test('rejects negative by default', () {
      expect(_applyFormatter(formatter, '', '-'), '');
    });

    test('allows negative when configured', () {
      final signed = CurrencyInputFormatter(allowNegative: true);
      expect(_applyFormatter(signed, '', '-'), '-');
      expect(_applyFormatter(signed, '-', '-1'), '-1');
    });

    test('rejects letters', () {
      expect(_applyFormatter(formatter, '10', '10a'), '10');
    });
  });

  group('UpperCaseFormatter', () {
    final formatter = UpperCaseFormatter();

    test('converts lowercase to uppercase', () {
      expect(_applyFormatter(formatter, '', 'abc'), 'ABC');
    });

    test('preserves uppercase', () {
      expect(_applyFormatter(formatter, '', 'ABC'), 'ABC');
    });

    test('handles mixed case', () {
      expect(_applyFormatter(formatter, 'A', 'Ab'), 'AB');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd core/mollar_design_system && flutter test test/formatters/input_formatters_test.dart`
Expected: Compilation error — formatters not defined.

- [ ] **Step 3: Implement formatters**

Create `core/mollar_design_system/lib/src/formatters/input_formatters.dart`:

```dart
import 'package:flutter/services.dart';

/// Allows only digits, max 5 characters. For Spanish postal codes.
class PostalCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (text.length > 5) return oldValue;
    if (!RegExp(r'^\d*$').hasMatch(text)) return oldValue;
    return newValue;
  }
}

/// Allows digits + one decimal separator (, or .), max [maxDecimals] after
/// separator. Optionally allows leading negative sign.
class CurrencyInputFormatter extends TextInputFormatter {
  const CurrencyInputFormatter({
    this.maxDecimals = 2,
    this.allowNegative = false,
  });

  final int maxDecimals;
  final bool allowNegative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    // Build the allowed pattern dynamically.
    final sign = allowNegative ? r'-?' : '';
    final pattern = '^$sign\\d*[.,]?\\d{0,$maxDecimals}\$';

    if (!RegExp(pattern).hasMatch(text)) return oldValue;
    return newValue;
  }
}

/// Forces all alphabetic input to uppercase.
class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    return newValue.copyWith(
      text: upper,
      selection: TextSelection.collapsed(offset: upper.length),
    );
  }
}
```

- [ ] **Step 4: Export from barrel file**

Add to `core/mollar_design_system/lib/mollar_design_system.dart` under `// Atoms` (or add a `// Formatters` section):

```dart
// Formatters
export 'src/formatters/input_formatters.dart';
```

- [ ] **Step 5: Run test to verify it passes**

Run: `cd core/mollar_design_system && flutter test test/formatters/input_formatters_test.dart -r expanded`
Expected: All tests PASS.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_design_system/lib/src/formatters/input_formatters.dart \
        core/mollar_design_system/test/formatters/input_formatters_test.dart \
        core/mollar_design_system/lib/mollar_design_system.dart
git commit -m "feat(ds): add PostalCode, Currency, and UpperCase input formatters"
```

---

### Task 4: Design System — MollarTextField

**Files:**
- Create: `core/mollar_design_system/lib/src/atoms/mollar_text_field.dart`
- Modify: `core/mollar_design_system/lib/mollar_design_system.dart`

**Reference:** Follow `MollarCurrencyField` visual style (same colors, borders, 12px radius) but use `TextFormField` instead of `TextField`, and use intrinsic height (no `SizedBox(height: 48)`).

- [ ] **Step 1: Implement MollarTextField**

Create `core/mollar_design_system/lib/src/atoms/mollar_text_field.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable text form field with Mollar design system styling.
///
/// Uses [TextFormField] to integrate with Flutter's [Form] widget.
/// Follows the visual conventions of [MollarCurrencyField] (label above,
/// error below, same border/color logic) but uses intrinsic height.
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
    this.maxLength,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final IconData? prefixIcon;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final int? maxLength;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasError = errorText != null;

    final enabledBorderColor = hasError
        ? colors.error.withValues(alpha: 0.5)
        : colors.outlineVariant.withValues(alpha: 0.3);

    final enabledBorderWidth = hasError ? 2.0 : 1.0;

    final fillColor = hasError
        ? colors.errorContainer.withValues(alpha: 0.2)
        : colors.surfaceContainerLowest;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        errorText: errorText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: enabledBorderColor,
            width: enabledBorderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.error,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.error,
            width: 2,
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Export from barrel file**

Add to `core/mollar_design_system/lib/mollar_design_system.dart` under `// Atoms`:

```dart
export 'src/atoms/mollar_text_field.dart';
```

- [ ] **Step 3: Verify it compiles**

Run: `cd core/mollar_design_system && flutter analyze`
Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add core/mollar_design_system/lib/src/atoms/mollar_text_field.dart \
        core/mollar_design_system/lib/mollar_design_system.dart
git commit -m "feat(ds): add MollarTextField atom with Form integration"
```

---

### Task 5: Design System — MollarDropdownField & MollarSectionHeader

**Files:**
- Create: `core/mollar_design_system/lib/src/atoms/mollar_dropdown_field.dart`
- Create: `core/mollar_design_system/lib/src/atoms/mollar_section_header.dart`
- Modify: `core/mollar_design_system/lib/mollar_design_system.dart`

- [ ] **Step 1: Implement MollarDropdownField**

Create `core/mollar_design_system/lib/src/atoms/mollar_dropdown_field.dart`:

```dart
import 'package:flutter/material.dart';

/// Reusable dropdown form field with Mollar design system styling.
///
/// Uses [DropdownButtonFormField] to integrate with Flutter's [Form] widget.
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasError = errorText != null;

    final enabledBorderColor = hasError
        ? colors.error.withValues(alpha: 0.5)
        : colors.outlineVariant.withValues(alpha: 0.3);

    final enabledBorderWidth = hasError ? 2.0 : 1.0;

    final fillColor = hasError
        ? colors.errorContainer.withValues(alpha: 0.2)
        : colors.surfaceContainerLowest;

    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: enabledBorderColor,
            width: enabledBorderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.error,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.error,
            width: 2,
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Implement MollarSectionHeader**

Create `core/mollar_design_system/lib/src/atoms/mollar_section_header.dart`:

```dart
import 'package:flutter/material.dart';

/// Section header for form groups.
///
/// Extracted from the private `_SectionHeader` in `business_settings_page.dart`.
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

- [ ] **Step 3: Export both from barrel file**

Add to `core/mollar_design_system/lib/mollar_design_system.dart` under `// Atoms`:

```dart
export 'src/atoms/mollar_dropdown_field.dart';
export 'src/atoms/mollar_section_header.dart';
```

- [ ] **Step 4: Verify it compiles**

Run: `cd core/mollar_design_system && flutter analyze`
Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add core/mollar_design_system/lib/src/atoms/mollar_dropdown_field.dart \
        core/mollar_design_system/lib/src/atoms/mollar_section_header.dart \
        core/mollar_design_system/lib/mollar_design_system.dart
git commit -m "feat(ds): add MollarDropdownField and MollarSectionHeader atoms"
```

---

### Task 6: New L10n Keys

**Files:**
- Modify: `core/mollar_l10n/l10n/strings.csv`

- [ ] **Step 1: Add new validation keys to strings.csv**

Append these rows to `core/mollar_l10n/l10n/strings.csv`:

```csv
validationInvalidNif,NIF/CIF/NIE no válido,Invalid NIF/CIF/NIE,NIF/CIF/NIE no vàlid
validationInvalidPostalCode,Código postal no válido,Invalid postal code,Codi postal no vàlid
validationPostalCodeProvinceMismatch,El CP no coincide con la provincia,Postal code doesn't match province,El CP no coincideix amb la província
validationMaxLength,Máximo {max} caracteres,Maximum {max} characters,Màxim {max} caràcters
validationMaxDecimals,Máximo {max} decimales,Maximum {max} decimals,Màxim {max} decimals
validationPositiveAmount,Debe ser mayor que 0,Must be greater than 0,Ha de ser més gran que 0
```

- [ ] **Step 2: Regenerate ARB files**

Run: `cd core/mollar_l10n && dart run tools/csv_to_arb.dart`

This reads `l10n/strings.csv` and regenerates `l10n/app_es.arb`, `l10n/app_en.arb`, `l10n/app_ca.arb`. The tool auto-detects `{max}` as an ICU placeholder and generates `@validationMaxLength` metadata entries.

- [ ] **Step 3: Regenerate Dart l10n classes**

Run: `cd core/mollar_l10n && flutter gen-l10n`

This regenerates `lib/src/l10n/app_localizations.dart`, `app_localizations_es.dart`, `app_localizations_en.dart`, `app_localizations_ca.dart`.

- [ ] **Step 4: Verify new keys are accessible**

Check that `app_localizations.dart` now contains:

```dart
String get validationInvalidNif;
String get validationInvalidPostalCode;
String get validationPostalCodeProvinceMismatch;
String validationMaxLength({required Object max});
String validationMaxDecimals({required Object max});
String get validationPositiveAmount;
```

- [ ] **Step 5: Commit**

```bash
git add core/mollar_l10n/
git commit -m "feat(l10n): add validation error message keys for all 3 locales"
```

---

### Task 7: Entity Type Change — Client & BusinessConfig

**Files:**
- Modify: `core/mollar_client_domain/lib/src/entities/client.dart:15`
- Modify: `core/mollar_business_domain/lib/src/entities/business_config.dart:15`

- [ ] **Step 1: Update Client entity**

In `core/mollar_client_domain/lib/src/entities/client.dart`, change line 15:

```dart
// Before:
String? province,

// After:
Province? province,
```

Add import at top:
```dart
import 'package:mollar_core/mollar_core.dart';
```

(Already imported for `SpanishTaxId` — just verify `Province` is accessible.)

- [ ] **Step 2: Update BusinessConfig entity**

In `core/mollar_business_domain/lib/src/entities/business_config.dart`, change line 15:

```dart
// Before:
required String province,

// After:
required Province province,
```

Same import note — `mollar_core` already imported.

- [ ] **Step 3: Regenerate freezed files**

Run: `melos run generate`

This regenerates `client.freezed.dart` and `business_config.freezed.dart`.

- [ ] **Step 4: Verify compilation**

Run: `melos run analyze`
Expected: Compilation errors in downstream files (use cases, blocs, repos, seed parser, tests). This is expected — we fix those in the next tasks.

- [ ] **Step 5: Commit the entity changes only**

```bash
git add core/mollar_client_domain/lib/src/entities/client.dart \
        core/mollar_client_domain/lib/src/entities/client.freezed.dart \
        core/mollar_business_domain/lib/src/entities/business_config.dart \
        core/mollar_business_domain/lib/src/entities/business_config.freezed.dart
git commit -m "feat(domain): change province from String to Province value object"
```

---

### Task 8: Fix Client Cascade (use cases, events, bloc, repo)

**Files:**
- Modify: `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart`
- Modify: `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart`
- Modify: `features/feature_client/lib/src/presentation/bloc/client_event.dart`
- Modify: `features/feature_client/lib/src/presentation/bloc/client_bloc.dart`
- Modify: `features/feature_client/lib/src/data/repositories/client_repository_impl.dart`

- [ ] **Step 1: Update CreateClientParams and CreateClientUseCase**

In `create_client_use_case.dart`:

Change `CreateClientParams.province` from `String?` to `Province?`:
```dart
// Line 47 — change type:
final Province? province;
```

Add import if needed: `import 'package:mollar_core/mollar_core.dart';` (already present).

The use case body at line 32 already passes `params.province` directly to `Client(province: ...)`, so no other change is needed there since `Client.province` is now `Province?`.

- [ ] **Step 2: Update UpdateClientUseCase similarly**

Same change in `update_client_use_case.dart` — the `UpdateClientParams.province` field from `String?` to `Province?`.

- [ ] **Step 3: Update ClientEvent**

In `client_event.dart`, change lines 19 and 29:

```dart
// In createRequested:
Province? province,

// In updateRequested:
Province? province,
```

Add import: `import 'package:mollar_core/mollar_core.dart';`

- [ ] **Step 4: Regenerate freezed for client_event**

Run: `cd features/feature_client && dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Update ClientRepositoryImpl**

In `client_repository_impl.dart`, update `_toDomain` (line 108-118) to map province code to Province:

```dart
Client _toDomain(ClientRecord record) {
  return Client(
    id: record.id,
    nif: _nifConverter.fromSql(record.nif),
    name: record.name,
    street: record.street,
    postalCode: record.postalCode,
    city: record.city,
    province: record.province != null
        ? Province.fromCode(record.province!) ?? Province.fromName(record.province!)
        : null,
  );
}
```

Update `createClient` (line 69) and `updateClient` (line 89) to store province code:

```dart
// In createClient:
province: Value(client.province?.code),

// In updateClient:
province: Value(client.province?.code),
```

Add import: `import 'package:mollar_core/mollar_core.dart';`

- [ ] **Step 6: Verify client feature compiles**

Run: `cd features/feature_client && flutter analyze`
Expected: No errors (tests may still fail — we fix those in Task 11).

- [ ] **Step 7: Commit**

```bash
git add features/feature_client/lib/
git commit -m "feat(client): update province type cascade (use cases, events, bloc, repo)"
```

---

### Task 9: Fix Settings Cascade (events, bloc, repo)

**Files:**
- Modify: `features/feature_settings/lib/src/presentation/bloc/business_settings_event.dart`
- Modify: `features/feature_settings/lib/src/presentation/bloc/business_settings_bloc.dart`
- Modify: `features/feature_settings/lib/src/data/repositories/business_config_repository_impl.dart`

- [ ] **Step 1: Update BusinessSettingsEvent**

In `business_settings_event.dart`, change line 17:

```dart
// Before:
required String province,

// After:
required Province province,
```

Add import: `import 'package:mollar_core/mollar_core.dart';`

- [ ] **Step 2: Regenerate freezed**

Run: `cd features/feature_settings && dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 3: Update BusinessSettingsBloc**

In `business_settings_bloc.dart`, the `_onSave` method at line 64 currently passes `event.province` (was String) to `BusinessConfig(province: ...)`. Since both are now `Province`, no change is needed in the bloc body — the type just flows through.

Verify the import: `import 'package:mollar_core/mollar_core.dart';` (already present via `mollar_business_domain`).

- [ ] **Step 4: Update BusinessConfigRepositoryImpl**

In `business_config_repository_impl.dart`:

Update `_toDomain` (line 55-71) to map province:
```dart
province: Province.fromCode(record.province) ?? Province.fromName(record.province)!,
```

**Note:** The `!` is safe here because business config province is required — if old data has a free-text name that doesn't match any province, this will crash. Add a fallback or log a warning. Safest approach:

```dart
province: Province.fromCode(record.province)
    ?? Province.fromName(record.province)
    ?? Province.values.first,  // fallback — should not happen
```

Update `saveConfig` (line 40) to store province code:
```dart
province: config.province.code,
```

- [ ] **Step 5: Verify settings feature compiles**

Run: `cd features/feature_settings && flutter analyze`
Expected: No errors.

- [ ] **Step 6: Commit**

```bash
git add features/feature_settings/lib/
git commit -m "feat(settings): update province type cascade (events, bloc, repo)"
```

---

### Task 10: Fix Seed Parser

**Files:**
- Modify: `app/lib/src/dev/seed_parser.dart`

- [ ] **Step 1: Update BusinessConfig province parsing**

In `seed_parser.dart`, line 45:

```dart
// Before:
province: bcMap['province'] as String,

// After:
province: Province.fromName(bcMap['province'] as String)
    ?? Province.fromCode(bcMap['province'] as String)
    ?? (throw FormatException('Unknown province: ${bcMap['province']}')),
```

Add import: `import 'package:mollar_core/mollar_core.dart';` (already imported).

- [ ] **Step 2: Update Client province parsing**

In `seed_parser.dart`, line 118:

```dart
// Before:
province: cliMap['province'] as String?,

// After:
province: cliMap['province'] != null
    ? Province.fromName(cliMap['province'] as String)
        ?? Province.fromCode(cliMap['province'] as String)
    : null,
```

- [ ] **Step 3: Verify it compiles**

Run: `cd app && flutter analyze`
Expected: No errors (some tests may fail — addressed in Task 11).

- [ ] **Step 4: Commit**

```bash
git add app/lib/src/dev/seed_parser.dart
git commit -m "fix(seed): parse province as Province value object"
```

---

### Task 11: Fix All Broken Tests

**Files:**
- Modify: `core/mollar_client_domain/test/entities/client_test.dart`
- Modify: `core/mollar_business_domain/test/entities/business_config_test.dart`
- Modify: `features/feature_client/test/domain/usecases/create_client_use_case_test.dart`
- Modify: `features/feature_client/test/domain/usecases/update_client_use_case_test.dart`
- Modify: `features/feature_client/test/presentation/bloc/client_bloc_test.dart`
- Modify: `features/feature_client/test/data/tables/client_tables_test.dart`
- Modify: `features/feature_settings/test/domain/usecases/save_business_config_use_case_test.dart`
- Modify: `features/feature_settings/test/domain/usecases/get_business_config_use_case_test.dart`
- Modify: `features/feature_settings/test/presentation/bloc/business_settings_bloc_test.dart`
- Modify: `features/feature_settings/test/data/tables/business_config_tables_test.dart`
- Modify: `app/test/src/dev/seed_parser_test.dart`
- Modify: `app/test/src/dev/seed_service_test.dart`
- Modify: `app/test/router/onboarding_guard_test.dart`
- Modify: `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart`
- Modify: `core/mollar_invoice_domain/test/usecases/issue_invoice_clock_guard_test.dart`
- Modify: `core/mollar_invoice_domain/test/usecases/void_invoice_use_case_test.dart`
- Modify: `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart`
- Modify: `features/feature_invoice/test/integration/sp5_integration_test.dart`

This is a find-and-replace task. Everywhere tests construct `Client` or `BusinessConfig` with `province: 'some string'`, replace with `province: Province.fromCode('28')!` (or another appropriate province).

- [ ] **Step 1: Find all test files that reference province as a string**

Run: `grep -rn "province:" --include="*_test.dart" .` to see every occurrence.

- [ ] **Step 2: Update entity tests**

In `client_test.dart` and `business_config_test.dart`, replace all occurrences of `province: 'Some Province'` with `province: Province.fromCode('28')!` (Madrid as default test fixture). Add the `mollar_core` import.

- [ ] **Step 3: Update use case tests**

In client use case tests, replace `province: 'Madrid'` with `province: Province.fromCode('28')` in `CreateClientParams` / `UpdateClientParams`.

- [ ] **Step 4: Update bloc tests**

In `client_bloc_test.dart`, replace province strings in `ClientCreateRequested` and `ClientUpdateRequested` events with `Province.fromCode('28')`.

In `business_settings_bloc_test.dart`, replace `province: 'Madrid'` in `BusinessSettingsSaveRequested` with `province: Province.fromCode('28')!`.

- [ ] **Step 5: Update data layer tests**

In `client_tables_test.dart` and `business_config_tables_test.dart`, province in the DB is still a string (the column type didn't change). If these tests construct domain entities, update them. If they test Drift tables directly with raw strings, no change needed.

- [ ] **Step 6: Update seed parser and service tests**

In `seed_parser_test.dart`, update any JSON fixtures that have `"province": "Illes Balears"` — these should still work since `Province.fromName` handles this. But verify.

In `seed_service_test.dart` and `onboarding_guard_test.dart`, update any `BusinessConfig` or `Client` construction.

- [ ] **Step 7: Update invoice domain and feature tests**

These tests construct `BusinessConfig` directly with `province: 'Illes Balears'` as a String — they will break. Replace with `province: Province.fromCode('07')!` (Illes Balears) and add `import 'package:mollar_core/mollar_core.dart';` where missing.

Files to update:
- `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart`
- `core/mollar_invoice_domain/test/usecases/issue_invoice_clock_guard_test.dart`
- `core/mollar_invoice_domain/test/usecases/void_invoice_use_case_test.dart`
- `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart`
- `features/feature_invoice/test/integration/sp5_integration_test.dart`

Run: `grep -rn "province:" core/mollar_invoice_domain/test/ features/feature_invoice/test/` to find all occurrences. Replace each `province: 'someString'` with `province: Province.fromCode('07')!` (or the appropriate code matching the test fixture).

- [ ] **Step 8: Run all tests**

Run: `melos run test`
Expected: All tests PASS.

- [ ] **Step 9: Commit**

```bash
git add -A
git commit -m "fix(tests): update all tests for Province type change"
```

---

### Task 12: Update Client Form Dialog

**Files:**
- Modify: `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart`

- [ ] **Step 1: Rewrite client_form_dialog.dart**

Replace the entire form with DS components + validators. Key changes:

1. Replace 6 `TextFormField` widgets with `MollarTextField`
2. Replace province `TextFormField` with `MollarDropdownField<Province>`
3. Add `UpperCaseFormatter` to NIF field
4. Add `PostalCodeFormatter` to postal code field
5. Wire `validateRequired`, `validateSpanishTaxId`, `validatePostalCode`, `validateMaxLength`, `validatePostalCodeMatchesProvince`
6. Remove `_provinceCtrl` and `_provinceFocus`
7. Add `Province? _selectedProvince` state variable
8. Update `_submit()` to pass `_selectedProvince` instead of free text

```dart
import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

class ClientFormDialog extends StatefulWidget {
  const ClientFormDialog({super.key, this.client});
  final Client? client;

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nifCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _postalCodeCtrl;
  late final TextEditingController _cityCtrl;
  late final FocusNode _nifFocus;
  late final FocusNode _nameFocus;
  late final FocusNode _streetFocus;
  late final FocusNode _postalCodeFocus;
  late final FocusNode _cityFocus;

  Province? _selectedProvince;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    _nifCtrl = TextEditingController(text: widget.client?.nif.value ?? '');
    _nameCtrl = TextEditingController(text: widget.client?.name ?? '');
    _streetCtrl = TextEditingController(text: widget.client?.street ?? '');
    _postalCodeCtrl =
        TextEditingController(text: widget.client?.postalCode ?? '');
    _cityCtrl = TextEditingController(text: widget.client?.city ?? '');
    _selectedProvince = widget.client?.province;
    _nifFocus = FocusNode();
    _nameFocus = FocusNode();
    _streetFocus = FocusNode();
    _postalCodeFocus = FocusNode();
    _cityFocus = FocusNode();
  }

  @override
  void dispose() {
    _nifCtrl.dispose();
    _nameCtrl.dispose();
    _streetCtrl.dispose();
    _postalCodeCtrl.dispose();
    _cityCtrl.dispose();
    _nifFocus.dispose();
    _nameFocus.dispose();
    _streetFocus.dispose();
    _postalCodeFocus.dispose();
    _cityFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<ClientBloc>();
    final nif = _nifCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final street =
        _streetCtrl.text.trim().isEmpty ? null : _streetCtrl.text.trim();
    final postalCode = _postalCodeCtrl.text.trim().isEmpty
        ? null
        : _postalCodeCtrl.text.trim();
    final city =
        _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim();

    if (_isEditing) {
      bloc.add(
        ClientUpdateRequested(
          id: widget.client!.id,
          nif: nif,
          name: name,
          street: street,
          postalCode: postalCode,
          city: city,
          province: _selectedProvince,
        ),
      );
    } else {
      bloc.add(
        ClientCreateRequested(
          nif: nif,
          name: name,
          street: street,
          postalCode: postalCode,
          city: city,
          province: _selectedProvince,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(_isEditing ? l10n.clientEdit : l10n.clientNew),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MollarTextField(
                  label: l10n.fieldNifCifNie,
                  controller: _nifCtrl,
                  focusNode: _nifFocus,
                  prefixIcon: Icons.badge_outlined,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [UpperCaseFormatter()],
                  textInputAction: TextInputAction.next,
                  autofocus: !_isEditing,
                  validator: (v) =>
                      validateRequired(v,
                          errorMessage: l10n.clientValidationNifRequired) ??
                      validateSpanishTaxId(v,
                          errorMessage: l10n.validationInvalidNif),
                  onFieldSubmitted: (_) => _nameFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldNombre,
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  autofocus: _isEditing,
                  maxLength: 100,
                  validator: (v) =>
                      validateRequired(v,
                          errorMessage: l10n.clientValidationNameRequired) ??
                      validateMaxLength(v,
                          max: 100,
                          errorMessage: l10n.validationMaxLength(max: 100)),
                  onFieldSubmitted: (_) => _streetFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldCalle,
                  controller: _streetCtrl,
                  focusNode: _streetFocus,
                  prefixIcon: Icons.location_on_outlined,
                  textInputAction: TextInputAction.next,
                  maxLength: 200,
                  validator: (v) => validateMaxLength(v,
                      max: 200,
                      errorMessage: l10n.validationMaxLength(max: 200)),
                  onFieldSubmitted: (_) => _postalCodeFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldCp,
                  controller: _postalCodeCtrl,
                  focusNode: _postalCodeFocus,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.number,
                  inputFormatters: [PostalCodeFormatter()],
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      validatePostalCode(v,
                          errorMessage: l10n.validationInvalidPostalCode) ??
                      validatePostalCodeMatchesProvince(
                          v, _selectedProvince,
                          errorMessage:
                              l10n.validationPostalCodeProvinceMismatch),
                  onFieldSubmitted: (_) => _cityFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldCity,
                  controller: _cityCtrl,
                  focusNode: _cityFocus,
                  prefixIcon: Icons.apartment_outlined,
                  textInputAction: TextInputAction.done,
                  maxLength: 100,
                  validator: (v) => validateMaxLength(v,
                      max: 100,
                      errorMessage: l10n.validationMaxLength(max: 100)),
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                MollarDropdownField<Province>(
                  label: l10n.fieldProvince,
                  value: _selectedProvince,
                  prefixIcon: Icons.domain_outlined,
                  items: Province.values
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.name),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedProvince = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? l10n.save : l10n.create),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Verify it compiles**

Run: `cd features/feature_client && flutter analyze`
Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart
git commit -m "feat(client): use DS components + validators in client form"
```

---

### Task 13: Update Business Settings Page

**Files:**
- Modify: `features/feature_settings/lib/src/presentation/pages/business_settings_page.dart`

- [ ] **Step 1: Rewrite business_settings_page.dart**

Key changes:
1. Replace all `TextFormField` with `MollarTextField`
2. Replace province `TextFormField` with `MollarDropdownField<Province>`
3. Replace invoice series `DropdownButtonFormField` with `MollarDropdownField<String>`
4. Replace `_SectionHeader` with `MollarSectionHeader`
5. Add formatters + validators
6. Remove `_provinceController` and `_provinceFocus`
7. Add `Province? _selectedProvince` state
8. Update `_populateForm` to resolve province from code or name
9. Update `_onSave` to pass `_selectedProvince!`
10. Delete the private `_SectionHeader` class

The full widget tree follows the same structure as the current page but swaps in DS components. Apply the same pattern as Task 12 for each field. Notable differences from client form:

- All address fields are **required** here (use `validateRequired` chain)
- Province is **required** (add validator to dropdown)
- NIF has `textCapitalization: TextCapitalization.characters` + `UpperCaseFormatter`
- Postal code has `PostalCodeFormatter` + `validateRequired` then `validatePostalCode` then cross-check
- `_populateForm` needs: `_selectedProvince = Province.fromCode(config.province.code)` (since province is now `Province` on the entity, just assign it directly: `_selectedProvince = config.province`)

- [ ] **Step 2: Verify it compiles**

Run: `cd features/feature_settings && flutter analyze`
Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add features/feature_settings/lib/src/presentation/pages/business_settings_page.dart
git commit -m "feat(settings): use DS components + validators in business settings"
```

---

### Task 14: Update Catalog Page

**Files:**
- Modify: `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart`

- [ ] **Step 1: Update product form dialog**

In the product form section (~lines 980-1132):

1. Replace product name `TextFormField` with `MollarTextField` + `validateRequired` + `validateMaxLength(100)`
2. Replace ticket name `TextFormField` with `MollarTextField` + `validateMaxLength(40)`
3. Replace PVP `TextFormField` with `MollarTextField` + `CurrencyInputFormatter()` + `validateRequired` then `validatePositiveAmount` then `validateMaxDecimals(max: 2)`
4. Replace barcode `TextFormField` with `MollarTextField` + `validateMaxLength(50)`
5. Replace IVA `DropdownButtonFormField<IvaType>` with `MollarDropdownField<IvaType>`
6. Replace category `DropdownButtonFormField<String?>` with `MollarDropdownField<String?>`

- [ ] **Step 2: Update category form dialog**

In the category form section (~lines 380-470):

1. Replace category name `TextFormField` with `MollarTextField` + `validateRequired` + `validateMaxLength(50)`

- [ ] **Step 3: Add imports**

Add to catalog_page.dart imports:
```dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
```

- [ ] **Step 4: Verify it compiles**

Run: `cd features/feature_catalog && flutter analyze`
Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add features/feature_catalog/lib/src/presentation/pages/catalog_page.dart
git commit -m "feat(catalog): use DS components + validators in catalog forms"
```

---

### Task 15: Update Rectificativa Page

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/pages/rectificativa_page.dart`

- [ ] **Step 1: Update adjustment step form**

In `_AdjustmentStep` (~lines 553-754):

1. Replace description `TextField` with `MollarTextField` + `validateMaxLength(500)`
2. Replace amount `TextField` with `MollarTextField` + `CurrencyInputFormatter(maxDecimals: 2, allowNegative: true)` + `validateMaxDecimals(max: 2)`
3. Replace IVA `DropdownButtonFormField<IvaType>` with `MollarDropdownField<IvaType>`

- [ ] **Step 2: Update line item editor**

In `_LineItemEditor` (~lines 411-546):

1. Replace quantity `TextField` with `MollarTextField` (keep existing `FilteringTextInputFormatter.digitsOnly`)
2. Replace unit price `TextField` with `MollarTextField` + `CurrencyInputFormatter()` + `validateMaxDecimals(max: 2)`
3. Replace IVA `DropdownButtonFormField<IvaType>` with `MollarDropdownField<IvaType>`

- [ ] **Step 3: Add imports**

```dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
```

- [ ] **Step 4: Verify it compiles**

Run: `cd features/feature_invoice && flutter analyze`
Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/pages/rectificativa_page.dart
git commit -m "feat(invoice): use DS components + validators in rectificativa forms"
```

---

### Task 16: Final Verification

- [ ] **Step 1: Run full analysis**

Run: `melos run analyze`
Expected: No errors across all 13 packages.

- [ ] **Step 2: Run full test suite**

Run: `melos run test`
Expected: All tests PASS.

- [ ] **Step 3: Format all code**

Run: `melos run format`

- [ ] **Step 4: Final commit if formatting changed anything**

```bash
git add -A
git commit -m "chore: format all code"
```

- [ ] **Step 5: Update seed JSON templates**

If the seed JSON files in `app/assets/` reference province as a name string (e.g., `"province": "Illes Balears"`), they should still work because `SeedParser` uses `Province.fromName()`. No change needed unless you want to switch to province codes for consistency.

---

## Task Dependency Graph

```
Task 1 (Province) ──┐
Task 2 (Validators) ─┤
Task 3 (Formatters) ─┤── can run in parallel
Task 4 (TextField) ──┤
Task 5 (Dropdown) ───┤
Task 6 (L10n) ───────┘
         │
Task 7 (Entity change) ← depends on Task 1
         │
    ┌────┴────┐
Task 8      Task 9     ← can run in parallel
(Client)    (Settings)
    └────┬────┘
         │
Task 10 (Seed parser)
         │
Task 11 (Fix tests) ← depends on 7-10
         │
    ┌────┼────┐
Task 12  13   14  15  ← can run in parallel (each form independent)
         │
Task 16 (Final verify)
```
