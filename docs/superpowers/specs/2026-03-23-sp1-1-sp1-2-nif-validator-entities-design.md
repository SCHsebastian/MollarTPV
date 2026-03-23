# SP1-1 & SP1-2 — Spanish Tax ID Value Object, BusinessConfig & Client Entities

**Date:** 2026-03-23
**Status:** Approved
**Parent spec:** `2026-03-23-verifactu-compliance-design.md` (SP1 — Business Settings & Device Identity)
**Scope:** SP1-1 (SpanishTaxId value object) + SP1-2 (BusinessConfig & Client entities + Drift tables)

---

## 1. Overview

Two foundational stories for the Verifactu compliance epic:

- **SP1-1:** `SpanishTaxId` — a sealed value object that validates and encapsulates Spanish tax IDs (NIF, NIE, CIF). Validation is built into construction: you cannot create an invalid instance.
- **SP1-2:** Domain entities (`BusinessConfig`, `Client`) and their Drift tables, plus schema migration v2→v3. Both entities use `SpanishTaxId` instead of raw `String` for their NIF field.

SP1-1 and SP1-2 are now **coupled by design** — the entities depend on the value object. This is intentional: it makes illegal states unrepresentable at the domain level.

---

## 2. SP1-1 — SpanishTaxId Value Object

### 2.1 Design Pattern: Value Object

Instead of a standalone validator class + `String nif` on entities, we use a **DDD value object** — a sealed class hierarchy where validity is guaranteed at construction time.

**Android analogy:** This is like a Kotlin `@JvmInline value class Nif(val value: String)` with an `init` block that throws on invalid input — except in our case we use `Either` instead of exceptions.

**What this replaces:**
- ~~`TaxIdType` enum~~ → Sealed class subtypes (`Nif`, `Nie`, `Cif`) serve as the type discriminator
- ~~`SpanishTaxIdValidator` static class~~ → `SpanishTaxId.parse()` factory method
- ~~`String nif` on entities~~ → `SpanishTaxId nif` (type-safe, always validated)

### 2.2 SpanishTaxId Sealed Class

**Location:** `lib/core/core_domain/value_objects/spanish_tax_id.dart`

```dart
/// A validated Spanish tax identifier (NIF, NIE, or CIF).
///
/// Cannot be instantiated with an invalid value — use [SpanishTaxId.parse]
/// which returns Either<ValidationFailure, SpanishTaxId>.
sealed class SpanishTaxId {
  /// The normalized (uppercase, trimmed) tax ID string.
  String get value;

  /// Factory that validates and creates the appropriate subtype.
  /// Returns Right(Nif|Nie|Cif) on success, Left(ValidationFailure) on failure.
  static Either<ValidationFailure, SpanishTaxId> parse(String input)
}

final class Nif extends SpanishTaxId { ... }
final class Nie extends SpanishTaxId { ... }
final class Cif extends SpanishTaxId { ... }
```

**Key properties:**
- Constructors are private (`Nif._()`) — only `SpanishTaxId.parse()` can create instances
- `value` is always normalized (uppercase, trimmed)
- Implements `==` and `hashCode` based on `value` (two `SpanishTaxId` with same string are equal)
- Implements `toString()` returning `value` (useful for serialization, hash computation, XML generation)

### 2.3 Parse Flow

`SpanishTaxId.parse(input)`:
1. Normalize: trim, uppercase
2. Detect type by first character:
   - Starts with digit → `_parseNif()`
   - Starts with X, Y, Z → `_parseNie()`
   - Starts with A-W (excluding I, O, X, Y, Z) → `_parseCif()`
   - Otherwise → `Left(ValidationFailure('Invalid tax ID format'))`
3. Each parser does regex format check + control digit/letter verification
4. On success → `Right(Nif._(value))`, `Right(Nie._(value))`, or `Right(Cif._(value))`

### 2.4 Validation Algorithms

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

### 2.5 Drift TypeConverter

**Location:** `lib/core/core_data/converters/spanish_tax_id_converter.dart`

```dart
class SpanishTaxIdConverter extends TypeConverter<SpanishTaxId, String> {
  const SpanishTaxIdConverter();

  @override
  SpanishTaxId fromSql(String fromDb) {
    // DB values were validated before insert, so parse and throw on failure.
    return SpanishTaxId.parse(fromDb).getOrElse(
      (f) => throw StateError('Invalid tax ID in database: $fromDb'),
    );
  }

  @override
  String toSql(SpanishTaxId value) => value.value;
}
```

~10 lines. The `fromSql` throw is safe because we only persist validated values — a corrupt DB value is a true programming error, not a recoverable state.

**Integration strategy:** The converter is NOT applied via `.map()` on the Drift table columns. The `nif` column remains a plain `text()` on the table, and the repository mapper (SP1-3/SP1-4) uses the converter manually when mapping between records and entities. This keeps the Drift-generated record classes simple (`String` types) and gives the mapper explicit control over error handling.

### 2.6 Test Suite

**Location:** `test/core/core_domain/value_objects/spanish_tax_id_test.dart`

| Test group | Cases |
|---|---|
| Valid NIF | Real-format NIFs (e.g., `12345678Z`), boundary numbers. Returns `Right(Nif)`. |
| Valid NIE | All three prefixes X, Y, Z. Returns `Right(Nie)`. |
| Valid CIF | Numeric control, letter control, either-accepts-both prefixes. Returns `Right(Cif)`. |
| Invalid format | Too short, wrong characters, empty string |
| Invalid control digit | Correct format but wrong check digit/letter for each type |
| Normalization | Lowercase input accepted, whitespace trimmed |
| Type discrimination | Pattern matching on sealed subtypes works correctly |
| Equality | Same value string → equal, different strings → not equal |

---

## 3. SP1-2 — BusinessConfig & Client Entities + Drift Tables

### 3.1 BusinessConfig Entity

**Location:** `lib/core/core_domain/entities/business_config.dart`

```dart
@freezed
abstract class BusinessConfig with _$BusinessConfig {
  const factory BusinessConfig({
    required SpanishTaxId nif,           // Value object — always validated
    required String nombreRazon,
    String? nombreComercial,
    required String street,
    required String postalCode,
    required String city,
    required String province,
    @Default('ES') String countryCode,
    required String invoiceSeriesPrefix, // Single uppercase letter A-Z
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
    required String id,              // UUID
    required SpanishTaxId nif,       // Value object — always validated
    required String name,
    String? street,
    String? postalCode,
    String? city,
    String? province,
  }) = _Client;
}
```

Follows existing `Product` entity pattern. NIF is now validated at construction time — no separate validation step needed at SP1-4. The client repository (SP1-4) receives a `Client` with an already-valid `SpanishTaxId`, so it only needs to handle persistence.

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

Singleton pattern: `id` is always `'1'`. Save operation uses upsert. No separate singleton mechanism needed. The `nif` column stores the raw string — the `SpanishTaxIdConverter` handles conversion when mapping to/from the entity (SP1-3).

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

Follows `Products` and `Categories` table patterns exactly. The `nif` column stores the raw string — conversion happens in the repository mapper (SP1-4).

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
| `lib/core/core_domain/value_objects/spanish_tax_id.dart` | SP1-1 |
| `lib/core/core_data/converters/spanish_tax_id_converter.dart` | SP1-1 |
| `lib/core/core_domain/entities/business_config.dart` | SP1-2 |
| `lib/core/core_domain/entities/client.dart` | SP1-2 |
| `lib/features/feature_settings/data/tables/business_config_tables.dart` | SP1-2 |
| `lib/features/feature_client/data/tables/client_tables.dart` | SP1-2 |
| `test/core/core_domain/value_objects/spanish_tax_id_test.dart` | SP1-1 |
| `test/features/feature_settings/data/tables/business_config_tables_test.dart` | SP1-2 |
| `test/features/feature_client/data/tables/client_tables_test.dart` | SP1-2 |

### Modified files
| File | Change | Story |
|---|---|---|
| `lib/core/core_data/database/app_database.dart` | Add tables, bump schema v2→v3, add migration | SP1-2 |

### Removed (compared to earlier design)
| Removed | Replaced by |
|---|---|
| `TaxIdType` enum | Sealed class subtypes (`Nif`, `Nie`, `Cif`) |
| `SpanishTaxIdValidator` static class | `SpanishTaxId.parse()` factory method |
| `validators/` directory | `value_objects/` directory |
