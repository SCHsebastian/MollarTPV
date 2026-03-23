# SP1-1 & SP1-2 — NIF Validator, BusinessConfig & Client Entities

**Date:** 2026-03-23
**Status:** Approved
**Parent spec:** `2026-03-23-verifactu-compliance-design.md` (SP1 — Business Settings & Device Identity)
**Scope:** SP1-1 (NIF/CIF/NIE Validator) + SP1-2 (BusinessConfig & Client entities + Drift tables)

---

## 1. Overview

Two foundational stories for the Verifactu compliance epic:

- **SP1-1:** Pure-logic validator for Spanish tax IDs (NIF, NIE, CIF) with two-layer validation (regex + control digit)
- **SP1-2:** Domain entities (`BusinessConfig`, `Client`) and their Drift tables, plus schema migration v2→v3

These are independent of each other — the validator isn't used by the entities at this stage. They converge at SP1-4 (client repository validates NIF before save).

---

## 2. SP1-1 — NIF/CIF/NIE Validator

### 2.1 New Enum: TaxIdType

**Location:** `lib/core/core_domain/enums/tax_id_type.dart`

```dart
enum TaxIdType { nif, nie, cif }
```

No fields needed. Follows existing enum file convention (location in `core_domain/enums/`).

### 2.2 Validator Class

**Location:** `lib/core/core_domain/validators/spanish_tax_id_validator.dart`

**API surface:**

```dart
class SpanishTaxIdValidator {
  /// Validates a Spanish tax ID (NIF, NIE, or CIF).
  /// Returns Right(TaxIdType) on success, Left(ValidationFailure) on failure.
  static Either<ValidationFailure, TaxIdType> validate(String input)
}
```

**Design pattern:** Static utility class returning `Either<ValidationFailure, TaxIdType>`. Follows the industry-standard pattern used by production Spanish ID libraries (spain-id, ValidatorCifNifNie, afgomez gist) — validate + detect type in one call.

**Internal structure — three private methods:**
- `_validateNif(String input)` → `Either<ValidationFailure, TaxIdType>`
- `_validateNie(String input)` → `Either<ValidationFailure, TaxIdType>`
- `_validateCif(String input)` → `Either<ValidationFailure, TaxIdType>`

**Flow in `validate()`:**
1. Normalize: trim, uppercase
2. Detect type by first character:
   - Starts with digit → NIF
   - Starts with X, Y, Z → NIE
   - Starts with A-W (excluding I, O, X, Y, Z) → CIF
   - Otherwise → `Left(ValidationFailure('Invalid tax ID format'))`
3. Delegate to the specific validator
4. Each specific validator does regex format check, then control digit/letter verification

### 2.3 Validation Algorithms

**NIF (DNI):**
- Format: `^\d{8}[A-Z]$`
- Control: `letter = "TRWAGMYFPDXBNJZSQVHLCKE"[number % 23]`

**NIE:**
- Format: `^[XYZ]\d{7}[A-Z]$`
- Control: Replace X→0, Y→1, Z→2, then same algorithm as NIF

**CIF:**
- Format: `^[ABCDEFGHJKLMNPQRSUVW]\d{7}[0-9A-J]$`
- Control: Sum odd-position digits (×2, subtract 9 if ≥10), sum even-position digits, control = `(10 - lastDigitOfSum) % 10`
- Letter prefixes KPQS → letter control (`JABCDEFGHI[digit]`), ABEH → numeric control, others → accept either

**Error messages** are specific per failure mode: `"Invalid NIF: incorrect control letter"`, `"Invalid CIF format"`, etc. — useful for form UI display.

### 2.4 Test Suite

**Location:** `test/core/core_domain/validators/spanish_tax_id_validator_test.dart`

| Test group | Cases |
|---|---|
| Valid NIF | Real-format NIFs (e.g., `12345678Z`), boundary numbers |
| Valid NIE | All three prefixes X, Y, Z |
| Valid CIF | Numeric control, letter control, either-accepts-both prefixes |
| Invalid format | Too short, wrong characters, empty string, null-like |
| Invalid control digit | Correct format but wrong check digit/letter for each type |
| Normalization | Lowercase input accepted, whitespace trimmed |

---

## 3. SP1-2 — BusinessConfig & Client Entities + Drift Tables

### 3.1 BusinessConfig Entity

**Location:** `lib/core/core_domain/entities/business_config.dart`

```dart
@freezed
abstract class BusinessConfig with _$BusinessConfig {
  const factory BusinessConfig({
    required String nif,
    required String nombreRazon,
    String? nombreComercial,
    required String street,
    required String postalCode,
    required String city,
    required String province,
    @Default('ES') String countryCode,
    required String invoiceSeriesPrefix,  // Single uppercase letter A-Z
    required String installationNumber,
    required String softwareId,
    required String softwareVersion,
    @Default('Mollar TPV') String softwareName,
  }) = _BusinessConfig;
}
```

Pure data, no computed properties, no private constructor. Singleton semantics enforced at the repository/table level, not the entity level. The entity intentionally has no `id` field — the Drift table uses a fixed `id = '1'` for the singleton constraint, but this is a persistence detail. The mapper (SP1-3) injects `id: '1'` when writing to the table and ignores it when reading back to the entity.

### 3.2 Client Entity

**Location:** `lib/core/core_domain/entities/client.dart`

```dart
@freezed
abstract class Client with _$Client {
  const factory Client({
    required String id,        // UUID
    required String nif,       // Validated by SpanishTaxIdValidator (at SP1-4)
    required String name,
    String? street,
    String? postalCode,
    String? city,
    String? province,
  }) = _Client;
}
```

Follows existing `Product` entity pattern. NIF validation happens at the use case/repository layer (SP1-4), not in the entity itself.

### 3.3 Feature Ownership Decision

| Concept | Entity location | Table location | Rationale |
|---|---|---|---|
| BusinessConfig | `core/core_domain/entities/` | `feature_settings/data/tables/` | Read by many features, written only by settings. Singleton config. |
| Client | `core/core_domain/entities/` | `feature_client/data/tables/` | **Own feature.** Has full CRUD lifecycle, own UI, consumed by settings (link) and invoice (F1 picker). Mirrors how `feature_catalog` owns Product/Category. |

This means SP1-2 creates a new `feature_client/` folder (tables only at this stage). The full feature structure (DAO, repo, DI, routes, pages) is built in SP1-4, SP1-5, SP1-8, SP1-9.

### 3.4 Drift Table: BusinessConfigs

**Location:** `lib/features/feature_settings/data/tables/business_config_tables.dart`

```dart
@DataClassName('BusinessConfigRecord')
class BusinessConfigs extends Table {
  TextColumn get id => text()();  // Always '1' (singleton via fixed PK)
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
  TextColumn get softwareName => text().withDefault(const Constant('Mollar TPV'))();

  @override
  Set<Column> get primaryKey => {id};
}
```

Singleton pattern: `id` is always `'1'`. Save operation uses upsert. No separate singleton mechanism needed.

### 3.5 Drift Table: Clients

**Location:** `lib/features/feature_client/data/tables/client_tables.dart`

```dart
@DataClassName('ClientRecord')
class Clients extends Table {
  TextColumn get id => text()();          // UUID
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

Follows `Products` and `Categories` table patterns exactly.

### 3.6 Database Changes

**File:** `lib/core/core_data/database/app_database.dart`

- Add `BusinessConfigs` and `Clients` to `@DriftDatabase(tables: [...])`
- Bump `schemaVersion` from `2` to `3`
- Migration v2→v3: `createTable(businessConfigs)` + `createTable(clients)` (additive only — new tables, no destructive changes)
- **Important:** The existing `onUpgrade` callback is destructive (deletes all tables and recreates). This must be replaced with a version-aware handler: `if (from < 3) { createTable(businessConfigs); createTable(clients); }`. The existing destructive logic for v1→v2 can remain as-is (no production users yet), but from v3 onward migrations must be additive. SP6-2 will formalize the full step-by-step migration strategy.

### 3.7 Tests

| Test file | What it verifies |
|---|---|
| `test/features/feature_settings/data/tables/business_config_tables_test.dart` | Migration v2→v3 runs, raw insert/read on in-memory DB, singleton constraint (upsert with id='1') |
| `test/features/feature_client/data/tables/client_tables_test.dart` | Migration v2→v3 runs, raw insert/read, nullable fields work |

Tests use `AppDatabase.forTesting(NativeDatabase.memory())` pattern from existing repo tests. Since no DAO exists yet at this stage, tests use raw Drift insert/select operations (e.g., `into(db.businessConfigs).insert(...)`) to exercise the tables directly.

---

## 4. Files Created/Modified Summary

### New files
| File | Story |
|---|---|
| `lib/core/core_domain/enums/tax_id_type.dart` | SP1-1 |
| `lib/core/core_domain/validators/spanish_tax_id_validator.dart` | SP1-1 |
| `lib/core/core_domain/entities/business_config.dart` | SP1-2 |
| `lib/core/core_domain/entities/client.dart` | SP1-2 |
| `lib/features/feature_settings/data/tables/business_config_tables.dart` | SP1-2 |
| `lib/features/feature_client/data/tables/client_tables.dart` | SP1-2 |
| `test/core/core_domain/validators/spanish_tax_id_validator_test.dart` | SP1-1 |
| `test/features/feature_settings/data/tables/business_config_tables_test.dart` | SP1-2 |
| `test/features/feature_client/data/tables/client_tables_test.dart` | SP1-2 |

### Modified files
| File | Change | Story |
|---|---|---|
| `lib/core/core_data/database/app_database.dart` | Add tables, bump schema v2→v3, add migration | SP1-2 |
