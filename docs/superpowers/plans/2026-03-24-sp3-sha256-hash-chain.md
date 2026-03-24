# SP3 — SHA-256 Hash Chain Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Cryptographically chain every invoice to the previous one via SHA-256, per Orden HAC/1177/2024 Annex I. Every issued invoice gets a hash computed from its data + the previous hash, stored in a separate `invoice_hashes` table. Chain integrity is verifiable.

**Architecture:** Pure hash computation service in `mollar_invoice_domain` (no side effects). Hash storage via Drift table in `feature_invoice`. Hash computed inside the same DAO transaction that assigns the sequential number (atomicity). Invoice entity exposes hash fields as nullable joined values. Verification use case walks the chain and recomputes hashes.

**Critical invariant:** The `generatedAt` ISO 8601 string used for hash computation is the **single source of truth**. It is computed once in the use case, passed through to the repository and DAO, stored as a text column in `invoice_hashes`, and used verbatim for verification. The `generatedAt` DateTime on the `invoices` table is a separate value for display/queries — the hash always uses the string from `invoice_hashes.generatedAtIso`.

**Tech Stack:** `crypto` (SHA-256), `drift` (storage), `fpdart` (Either), `freezed` (entities), `mocktail` (tests)

**Spec:** `docs/superpowers/specs/2026-03-23-verifactu-compliance-design.md` (Section 6)

**Jira Stories:** SP3-1 through SP3-8

---

## File Structure

### New Files

| File | Responsibility |
|------|---------------|
| `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart` | Pure SHA-256 hash computation for Alta and Anulación records |
| `core/mollar_invoice_domain/test/services/invoice_hash_service_test.dart` | Unit tests for hash service |
| `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart` | Walks chain, recomputes hashes, reports integrity |
| `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart` | Unit tests for verification |
| `core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart` | Abstract interface for hash chain persistence |

### Modified Files

| File | Change |
|------|--------|
| `core/mollar_invoice_domain/pubspec.yaml` | Add `crypto: ^3.0.6` dependency |
| `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` | Export hash service, hash repository, verify use case |
| `core/mollar_invoice_domain/lib/src/entities/invoice.dart` | Add nullable `currentHash` and `previousHash` fields |
| `features/feature_invoice/lib/src/data/tables/invoice_tables.dart` | Add `InvoiceHashes` Drift table |
| `features/feature_invoice/lib/src/data/datasources/invoice_database.dart` | Add `InvoiceHashes` to `@DriftDatabase` tables list |
| `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart` | Add `InvoiceHashes` to `@DriftAccessor` tables, add hash DAO methods, modify `insertInvoiceWithDetails` to accept hash callback |
| `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart` | Inject `InvoiceHashService`, compute hash during issuance, populate hash fields on fetch |
| `features/feature_invoice/lib/src/di/invoice_injection.dart` | Register `InvoiceHashService`, `VerifyHashChainUseCase`, `InvoiceHashRepositoryImpl` |
| `features/feature_invoice/lib/feature_invoice.dart` | Export updated tables |
| `app/lib/src/database/app_database.dart` | Add `$InvoiceHashesTable`, bump schema version to 2, add migration |

---

## Task 1: InvoiceHashService — Pure Hash Computation (SP3-1)

**Files:**
- Modify: `core/mollar_invoice_domain/pubspec.yaml`
- Create: `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart`
- Create: `core/mollar_invoice_domain/test/services/invoice_hash_service_test.dart`

### Context for implementer

The hash service is a **pure function** — no DB, no state, no side effects. It takes invoice data + previous hash and returns a 64-char lowercase hex SHA-256 string.

**Hash formula (Registro de Alta):**
```
IDEmisorFactura={NIF}&NumSerieFactura={SeriesPrefix}&FechaExpedicionFactura={DD-MM-YYYY}&TipoFactura={F1|F2}&CuotaTotal={totalTax}&ImporteTotal={totalAmount}&Huella={previousHash}&FechaHoraHusoGenRegistro={ISO8601}
```

**Hash formula (Registro de Anulación):**
```
IDEmisorFacturaAnulada={NIF}&NumSerieFacturaAnulada={SeriesPrefix}&FechaExpedicionFacturaAnulada={DD-MM-YYYY}&Huella={previousHash}&FechaHoraHusoGenRegistro={ISO8601}
```

**Normalization rules:**
- Amounts: always 2 decimal places with dot separator (e.g., `25.00`, `4.34`)
- Dates: `DD-MM-YYYY` for `FechaExpedicionFactura`
- Timestamps: ISO 8601 with timezone for `FechaHoraHusoGenRegistro` (e.g., `2027-01-15T19:20:30+01:00`)
- Empty `Huella`: include field name with `=` but no value (e.g., `Huella=`)
- No spaces in values

### Steps

- [ ] **Step 1: Add `crypto` dependency to `mollar_invoice_domain`**

Add to `core/mollar_invoice_domain/pubspec.yaml` under `dependencies`:

```yaml
dependencies:
  crypto: ^3.0.6
  fpdart: ^1.1.0
  # ... existing deps
```

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos bootstrap
```

Expected: Dependencies resolve without errors.

- [ ] **Step 2: Write failing tests for Alta hash computation**

Create `core/mollar_invoice_domain/test/services/invoice_hash_service_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  late InvoiceHashService service;

  setUp(() {
    service = const InvoiceHashService();
  });

  group('computeAltaHash', () {
    test('computes correct SHA-256 for first invoice in series (no previous hash)', () {
      // Known input → deterministic output
      final input = 'IDEmisorFactura=12345678Z&NumSerieFactura=A&FechaExpedicionFactura=15-01-2027&TipoFactura=F2&CuotaTotal=4.34&ImporteTotal=25.00&Huella=&FechaHoraHusoGenRegistro=2027-01-15T19:20:30+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(result, expectedHash);
      expect(result.length, 64); // SHA-256 hex is always 64 chars
    });

    test('computes correct SHA-256 for chained invoice (with previous hash)', () {
      // First, compute hash of first invoice
      final firstHash = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      // Second invoice chains to first
      final input = 'IDEmisorFactura=12345678Z&NumSerieFactura=A&FechaExpedicionFactura=15-01-2027&TipoFactura=F1&CuotaTotal=10.50&ImporteTotal=60.50&Huella=$firstHash&FechaHoraHusoGenRegistro=2027-01-15T20:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f1,
        totalTax: 10.50,
        totalAmount: 60.50,
        previousHash: firstHash,
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      expect(result, expectedHash);
      expect(result, isNot(firstHash)); // Different input → different hash
    });

    test('formats amounts with exactly 2 decimal places', () {
      // 10.5 must become "10.50", 100 must become "100.00"
      final input = 'IDEmisorFactura=12345678Z&NumSerieFactura=B&FechaExpedicionFactura=01-02-2027&TipoFactura=F2&CuotaTotal=10.50&ImporteTotal=100.00&Huella=&FechaHoraHusoGenRegistro=2027-02-01T10:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'B',
        issuedAt: DateTime(2027, 2, 1),
        invoiceType: InvoiceType.f2,
        totalTax: 10.5,
        totalAmount: 100,
        previousHash: '',
        generatedAt: '2027-02-01T10:00:00+01:00',
      );

      expect(result, expectedHash);
    });

    test('formats date as DD-MM-YYYY with zero-padding', () {
      // January 5th must be "05-01-2027"
      final input = 'IDEmisorFactura=12345678Z&NumSerieFactura=A&FechaExpedicionFactura=05-01-2027&TipoFactura=F2&CuotaTotal=0.00&ImporteTotal=0.00&Huella=&FechaHoraHusoGenRegistro=2027-01-05T08:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 5),
        invoiceType: InvoiceType.f2,
        totalTax: 0.0,
        totalAmount: 0.0,
        previousHash: '',
        generatedAt: '2027-01-05T08:00:00+01:00',
      );

      expect(result, expectedHash);
    });

    test('hash output is lowercase hex', () {
      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(result, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('different NIF produces different hash', () {
      final hash1 = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final hash2 = service.computeAltaHash(
        nif: '87654321X',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(hash1, isNot(hash2));
    });

    test('is deterministic — same inputs always produce same output', () {
      final hash1 = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final hash2 = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(hash1, hash2);
    });
  });

  group('computeAnulacionHash', () {
    test('computes correct SHA-256 for annulation record', () {
      final input = 'IDEmisorFacturaAnulada=12345678Z&NumSerieFacturaAnulada=A&FechaExpedicionFacturaAnulada=15-01-2027&Huella=&FechaHoraHusoGenRegistro=2027-01-16T10:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAnulacionHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        previousHash: '',
        generatedAt: '2027-01-16T10:00:00+01:00',
      );

      expect(result, expectedHash);
    });

    test('chains annulation to previous hash', () {
      const previousHash = 'abc123def456abc123def456abc123def456abc123def456abc123def456abcd';

      final input = 'IDEmisorFacturaAnulada=12345678Z&NumSerieFacturaAnulada=A&FechaExpedicionFacturaAnulada=15-01-2027&Huella=$previousHash&FechaHoraHusoGenRegistro=2027-01-16T10:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAnulacionHash(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        previousHash: previousHash,
        generatedAt: '2027-01-16T10:00:00+01:00',
      );

      expect(result, expectedHash);
    });
  });

  group('buildAltaInput (visible for testing)', () {
    test('builds correct input string', () {
      final result = InvoiceHashService.buildAltaInput(
        nif: '12345678Z',
        seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: 4.34,
        totalAmount: 25.00,
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(
        result,
        'IDEmisorFactura=12345678Z&NumSerieFactura=A&FechaExpedicionFactura=15-01-2027&TipoFactura=F2&CuotaTotal=4.34&ImporteTotal=25.00&Huella=&FechaHoraHusoGenRegistro=2027-01-15T19:20:30+01:00',
      );
    });
  });
}
```

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/core/mollar_invoice_domain && flutter test test/services/invoice_hash_service_test.dart
```

Expected: FAIL — `InvoiceHashService` class does not exist yet.

- [ ] **Step 3: Implement InvoiceHashService**

Create `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart`:

```dart
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:mollar_core/mollar_core.dart';

/// Pure SHA-256 hash computation for Verifactu invoice records.
///
/// Implements the hash formulas from Orden HAC/1177/2024, Annex I:
/// - **Registro de Alta:** Hash for newly issued invoices.
/// - **Registro de Anulación:** Hash for annulled invoices.
///
/// No side effects, no state — deterministic and unit-testable.
class InvoiceHashService {
  const InvoiceHashService();

  /// Computes the SHA-256 hash for a Registro de Facturación de Alta.
  String computeAltaHash({
    required String nif,
    required String seriesPrefix,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required double totalTax,
    required double totalAmount,
    required String previousHash,
    required String generatedAt,
  }) {
    final input = buildAltaInput(
      nif: nif,
      seriesPrefix: seriesPrefix,
      issuedAt: issuedAt,
      invoiceType: invoiceType,
      totalTax: totalTax,
      totalAmount: totalAmount,
      previousHash: previousHash,
      generatedAt: generatedAt,
    );
    return _sha256(input);
  }

  /// Computes the SHA-256 hash for a Registro de Facturación de Anulación.
  String computeAnulacionHash({
    required String nif,
    required String seriesPrefix,
    required DateTime issuedAt,
    required String previousHash,
    required String generatedAt,
  }) {
    final input = buildAnulacionInput(
      nif: nif,
      seriesPrefix: seriesPrefix,
      issuedAt: issuedAt,
      previousHash: previousHash,
      generatedAt: generatedAt,
    );
    return _sha256(input);
  }

  /// Builds the input string for a Registro de Alta hash.
  ///
  /// Visible for testing — allows asserting on the exact input
  /// without depending on the hash output.
  static String buildAltaInput({
    required String nif,
    required String seriesPrefix,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required double totalTax,
    required double totalAmount,
    required String previousHash,
    required String generatedAt,
  }) {
    final date = _formatDate(issuedAt);
    final type = invoiceType == InvoiceType.f1 ? 'F1' : 'F2';
    final tax = totalTax.toStringAsFixed(2);
    final amount = totalAmount.toStringAsFixed(2);

    return 'IDEmisorFactura=$nif'
        '&NumSerieFactura=$seriesPrefix'
        '&FechaExpedicionFactura=$date'
        '&TipoFactura=$type'
        '&CuotaTotal=$tax'
        '&ImporteTotal=$amount'
        '&Huella=$previousHash'
        '&FechaHoraHusoGenRegistro=$generatedAt';
  }

  /// Builds the input string for a Registro de Anulación hash.
  static String buildAnulacionInput({
    required String nif,
    required String seriesPrefix,
    required DateTime issuedAt,
    required String previousHash,
    required String generatedAt,
  }) {
    final date = _formatDate(issuedAt);

    return 'IDEmisorFacturaAnulada=$nif'
        '&NumSerieFacturaAnulada=$seriesPrefix'
        '&FechaExpedicionFacturaAnulada=$date'
        '&Huella=$previousHash'
        '&FechaHoraHusoGenRegistro=$generatedAt';
  }

  /// Formats a [DateTime] as DD-MM-YYYY (zero-padded).
  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day-$month-$year';
  }

  /// Returns the lowercase hex SHA-256 digest of [input].
  static String _sha256(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
```

- [ ] **Step 4: Run hash service tests**

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/core/mollar_invoice_domain && flutter test test/services/invoice_hash_service_test.dart
```

Expected: ALL PASS.

- [ ] **Step 5: Export InvoiceHashService from barrel**

Add to `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`:

```dart
export 'src/services/invoice_hash_service.dart';
```

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/pubspec.yaml \
  core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart \
  core/mollar_invoice_domain/test/services/invoice_hash_service_test.dart \
  core/mollar_invoice_domain/lib/mollar_invoice_domain.dart
git commit -m "feat(sp3-1): add InvoiceHashService with Alta and Anulación hash computation"
```

---

## Task 2: InvoiceHashes Drift Table (SP3-2)

**Files:**
- Modify: `features/feature_invoice/lib/src/data/tables/invoice_tables.dart`
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_database.dart`
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`
- Modify: `app/lib/src/database/app_database.dart`

### Context for implementer

New Drift table `InvoiceHashes` stores the hash chain. Each row links to an invoice and contains the computed hash + previous hash. The table is added to both the feature-local database (for testing) and the app-level database. After modifying table definitions, you MUST run `melos run generate` to regenerate the `.g.dart` files.

- [ ] **Step 1: Add InvoiceHashes table definition**

Add to `features/feature_invoice/lib/src/data/tables/invoice_tables.dart` (after `InvoiceCounters`):

```dart
/// Drift table for persisting SHA-256 hash chain records.
///
/// Stores the exact NIF and generatedAt ISO string used for hash computation
/// so that verification can recompute hashes without ambiguity.
@DataClassName('InvoiceHashRecord')
class InvoiceHashes extends Table {
  TextColumn get invoiceId => text().unique().references(Invoices, #id)();
  TextColumn get seriesPrefix => text()();
  IntColumn get sequenceNumber => integer()();
  TextColumn get nif => text()();
  TextColumn get generatedAtIso => text()();
  TextColumn get previousHash => text().nullable()();
  TextColumn get currentHash => text()();
  DateTimeColumn get computedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {seriesPrefix, sequenceNumber};
}
```

- [ ] **Step 2: Add InvoiceHashes to feature-local database**

In `features/feature_invoice/lib/src/data/datasources/invoice_database.dart`, add `InvoiceHashes` to the `@DriftDatabase` annotation:

```dart
@DriftDatabase(
  tables: [Invoices, InvoiceLineItems, InvoiceTaxBreakdowns, InvoiceCounters, InvoiceHashes],
)
```

- [ ] **Step 3: Add InvoiceHashes to DAO accessor**

In `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`, add `InvoiceHashes` to the `@DriftAccessor` annotation:

```dart
@DriftAccessor(
  tables: [Invoices, InvoiceLineItems, InvoiceTaxBreakdowns, InvoiceCounters, InvoiceHashes],
)
```

- [ ] **Step 4: Add InvoiceHashes to AppDatabase**

In `app/lib/src/database/app_database.dart`:

1. Add the table instance:
```dart
// --- Invoice tables ---
late final $InvoicesTable invoices = $InvoicesTable(this);
late final $InvoiceLineItemsTable invoiceLineItems = $InvoiceLineItemsTable(this);
late final $InvoiceTaxBreakdownsTable invoiceTaxBreakdowns = $InvoiceTaxBreakdownsTable(this);
late final $InvoiceCountersTable invoiceCounters = $InvoiceCountersTable(this);
late final $InvoiceHashesTable invoiceHashes = $InvoiceHashesTable(this);
```

2. Add to `allSchemaEntities`:
```dart
@override
List<DatabaseSchemaEntity> get allSchemaEntities => [
      categories,
      products,
      clients,
      invoices,
      invoiceLineItems,
      invoiceTaxBreakdowns,
      invoiceCounters,
      invoiceHashes,  // <-- add
      businessConfigs,
    ];
```

3. Bump schema version and add migration:
```dart
@override
int get schemaVersion => 2;

@override
MigrationStrategy get migration => MigrationStrategy(
      onCreate: (migrator) => migrator.createAll(),
      onUpgrade: (migrator, from, to) async {
        if (from < 2) {
          await migrator.createTable(invoiceHashes);
        }
      },
    );
```

- [ ] **Step 5: Run code generation**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run generate
```

Expected: Code generation completes without errors. New `.g.dart` files updated with `InvoiceHashes` table, `InvoiceHashRecord`, `$InvoiceHashesTable`, etc.

- [ ] **Step 6: Verify compilation**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run analyze
```

Expected: No analysis errors.

- [ ] **Step 7: Commit**

```bash
git add features/feature_invoice/lib/src/data/tables/invoice_tables.dart \
  features/feature_invoice/lib/src/data/datasources/invoice_database.dart \
  features/feature_invoice/lib/src/data/datasources/invoice_database.g.dart \
  features/feature_invoice/lib/src/data/datasources/invoice_dao.dart \
  features/feature_invoice/lib/src/data/datasources/invoice_dao.g.dart \
  app/lib/src/database/app_database.dart
git commit -m "feat(sp3-2): add InvoiceHashes Drift table with schema migration v1→v2"
```

---

## Task 3: Hash Chain DAO Operations (SP3-3)

**Files:**
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`
- Create: `features/feature_invoice/test/data/datasources/invoice_dao_hash_test.dart`

### Context for implementer

Add three methods to `InvoiceDao` for hash chain persistence: get the last hash for a series, insert a hash record, and get the full chain for verification. These are the building blocks used by the repository and verification use case.

- [ ] **Step 1: Write failing tests for hash DAO operations**

Create `features/feature_invoice/test/data/datasources/invoice_dao_hash_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/tables/invoice_tables.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InvoiceDatabase db;
  late InvoiceDao dao;

  setUp(() {
    db = InvoiceDatabase(NativeDatabase.memory());
    dao = InvoiceDao(db);
  });

  tearDown(() => db.close());

  /// Helper: insert a minimal invoice record for FK satisfaction.
  Future<void> _insertInvoice(String id, String prefix, int seqNum) async {
    await db.into(db.invoices).insert(
      InvoicesCompanion.insert(
        id: id,
        seriesPrefix: prefix,
        sequentialNumber: seqNum,
        invoiceType: 'f2',
        totalAmount: 25.0,
        totalTax: 4.34,
        issuedAt: DateTime(2027, 1, 15),
        generatedAt: DateTime(2027, 1, 15),
        status: 'issued',
      ),
    );
  }

  group('getLastHashForSeries', () {
    test('returns null when no hashes exist for series', () async {
      final result = await dao.getLastHashForSeries('A');
      expect(result, isNull);
    });

    test('returns the latest hash record for a given series', () async {
      await _insertInvoice('inv-1', 'A', 1);
      await _insertInvoice('inv-2', 'A', 2);

      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hash1',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2',
        seriesPrefix: 'A',
        sequenceNumber: 2,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T20:00:00+01:00',
        previousHash: const Value('hash1'),
        currentHash: 'hash2',
        computedAt: DateTime(2027, 1, 15),
      ));

      final result = await dao.getLastHashForSeries('A');
      expect(result, isNotNull);
      expect(result!.currentHash, 'hash2');
      expect(result.sequenceNumber, 2);
    });

    test('does not return hashes from other series', () async {
      await _insertInvoice('inv-1', 'A', 1);
      await _insertInvoice('inv-2', 'B', 1);

      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hashA',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2',
        seriesPrefix: 'B',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hashB',
        computedAt: DateTime(2027, 1, 15),
      ));

      final result = await dao.getLastHashForSeries('A');
      expect(result!.currentHash, 'hashA');
    });
  });

  group('getFullChain', () {
    test('returns empty list when no hashes exist', () async {
      final result = await dao.getFullChain('A');
      expect(result, isEmpty);
    });

    test('returns all hashes in sequence order', () async {
      await _insertInvoice('inv-1', 'A', 1);
      await _insertInvoice('inv-2', 'A', 2);
      await _insertInvoice('inv-3', 'A', 3);

      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1', seriesPrefix: 'A', sequenceNumber: 1,
        nif: '12345678Z', generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hash1', computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-3', seriesPrefix: 'A', sequenceNumber: 3,
        nif: '12345678Z', generatedAtIso: '2027-01-15T21:00:00+01:00',
        previousHash: const Value('hash2'), currentHash: 'hash3',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2', seriesPrefix: 'A', sequenceNumber: 2,
        nif: '12345678Z', generatedAtIso: '2027-01-15T20:00:00+01:00',
        previousHash: const Value('hash1'), currentHash: 'hash2',
        computedAt: DateTime(2027, 1, 15),
      ));

      final chain = await dao.getFullChain('A');
      expect(chain.length, 3);
      expect(chain[0].sequenceNumber, 1);
      expect(chain[1].sequenceNumber, 2);
      expect(chain[2].sequenceNumber, 3);
    });
  });
}
```

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/features/feature_invoice && flutter test test/data/datasources/invoice_dao_hash_test.dart
```

Expected: FAIL — `insertHash`, `getLastHashForSeries`, `getFullChain` methods don't exist.

- [ ] **Step 2: Implement hash DAO methods**

Add to `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart` (inside the `InvoiceDao` class):

```dart
/// Inserts a new hash record into the chain.
Future<void> insertHash(InvoiceHashesCompanion record) {
  return into(invoiceHashes).insert(record);
}

/// Returns the last hash record for a given [prefix], or null if none.
Future<InvoiceHashRecord?> getLastHashForSeries(String prefix) {
  return (select(invoiceHashes)
        ..where((t) => t.seriesPrefix.equals(prefix))
        ..orderBy([(t) => OrderingTerm.desc(t.sequenceNumber)])
        ..limit(1))
      .getSingleOrNull();
}

/// Returns all hash records for a [prefix], ordered by sequence number.
Future<List<InvoiceHashRecord>> getFullChain(String prefix) {
  return (select(invoiceHashes)
        ..where((t) => t.seriesPrefix.equals(prefix))
        ..orderBy([(t) => OrderingTerm.asc(t.sequenceNumber)]))
      .get();
}

/// Returns the hash record for a specific invoice, or null.
Future<InvoiceHashRecord?> getHashByInvoiceId(String invoiceId) {
  return (select(invoiceHashes)
        ..where((t) => t.invoiceId.equals(invoiceId)))
      .getSingleOrNull();
}
```

You'll also need to add the `Value` import if not already present:
```dart
import 'package:drift/drift.dart'; // already imported — Value comes from here
```

- [ ] **Step 3: Run DAO hash tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/features/feature_invoice && flutter test test/data/datasources/invoice_dao_hash_test.dart
```

Expected: ALL PASS.

- [ ] **Step 4: Run all existing tests to verify no regressions**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run test
```

Expected: All tests pass (no regressions from table/DAO changes).

- [ ] **Step 5: Commit**

```bash
git add features/feature_invoice/lib/src/data/datasources/invoice_dao.dart \
  features/feature_invoice/test/data/datasources/invoice_dao_hash_test.dart
git commit -m "feat(sp3-3): add hash chain DAO operations (insert, getLastForSeries, getFullChain)"
```

---

## Task 4: Add Hash Fields to Invoice Entity (SP3-4)

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/entities/invoice.dart`
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`

### Context for implementer

The Invoice entity gets two new nullable fields: `currentHash` and `previousHash`. These are NOT stored on the `invoices` Drift table — they come from joining with `invoice_hashes`. Pre-hash invoices (created before SP3) will have null for both fields. The repository's `_toDomain` method is updated to accept optional hash data.

- [ ] **Step 1: Add nullable hash fields to Invoice entity**

In `core/mollar_invoice_domain/lib/src/entities/invoice.dart`, add to the `Invoice` factory:

```dart
const factory Invoice({
  required String id,
  required String seriesPrefix,
  required int sequentialNumber,
  required InvoiceType invoiceType,
  required List<InvoiceLineItem> lineItems,
  required List<TaxBreakdown> taxBreakdowns,
  required double totalAmount,
  required double totalTax,
  required DateTime issuedAt,
  required DateTime generatedAt,
  required InvoiceStatus status,
  String? clientId,
  String? currentHash,    // <-- NEW: from invoice_hashes join
  String? previousHash,   // <-- NEW: from invoice_hashes join
}) = _Invoice;
```

- [ ] **Step 2: Regenerate freezed code**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run generate
```

Expected: `invoice.freezed.dart` regenerated with new fields.

- [ ] **Step 3: Update `_toDomain` in InvoiceRepositoryImpl to accept hash data**

In `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`, modify the `_toDomain` method to accept optional hash data:

```dart
Invoice _toDomain(
  InvoiceRecord record,
  List<LineItemRecord> lineItemRecords,
  List<TaxBreakdownRecord> breakdownRecords, {
  String? currentHash,
  String? previousHash,
}) {
  // ... existing mapping code ...

  return Invoice(
    id: record.id,
    seriesPrefix: record.seriesPrefix,
    sequentialNumber: record.sequentialNumber,
    invoiceType: InvoiceType.values.byName(record.invoiceType),
    lineItems: lineItems,
    taxBreakdowns: taxBreakdowns,
    totalAmount: record.totalAmount,
    totalTax: record.totalTax,
    issuedAt: record.issuedAt,
    generatedAt: record.generatedAt,
    status: InvoiceStatus.values.byName(record.status),
    clientId: record.clientId,
    currentHash: currentHash,
    previousHash: previousHash,
  );
}
```

- [ ] **Step 4: Update `getInvoiceById` to join hash data**

In the `getInvoiceById` method:

```dart
@override
Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId) async {
  try {
    final record = await _invoiceDao.getInvoiceById(invoiceId);
    if (record == null) {
      return Left(CacheFailure('Invoice not found: $invoiceId'));
    }

    final lineItemRecords =
        await _invoiceDao.getLineItemsByInvoiceId(invoiceId);
    final breakdownRecords =
        await _invoiceDao.getTaxBreakdownsByInvoiceId(invoiceId);
    final hashRecord = await _invoiceDao.getHashByInvoiceId(invoiceId);

    return Right(_toDomain(
      record,
      lineItemRecords,
      breakdownRecords,
      currentHash: hashRecord?.currentHash,
      previousHash: hashRecord?.previousHash,
    ));
  } on Exception catch (e) {
    return Left(CacheFailure('Failed to get invoice: $e'));
  }
}
```

- [ ] **Step 5: Update `getInvoices` to join hash data**

In the `getInvoices` method, add hash lookup for each invoice:

```dart
for (final record in invoiceRecords) {
  final lineItemRecords =
      await _invoiceDao.getLineItemsByInvoiceId(record.id);
  final breakdownRecords =
      await _invoiceDao.getTaxBreakdownsByInvoiceId(record.id);
  final hashRecord = await _invoiceDao.getHashByInvoiceId(record.id);

  domainInvoices.add(
    _toDomain(
      record,
      lineItemRecords,
      breakdownRecords,
      currentHash: hashRecord?.currentHash,
      previousHash: hashRecord?.previousHash,
    ),
  );
}
```

- [ ] **Step 6: Run all tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run test
```

Expected: All tests pass. Existing tests still work because the new fields are nullable with default null.

- [ ] **Step 7: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/entities/invoice.dart \
  core/mollar_invoice_domain/lib/src/entities/invoice.freezed.dart \
  features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart
git commit -m "feat(sp3-4): expose currentHash/previousHash on Invoice entity via DAO join"
```

---

## Task 5: Integrate Hash into Invoice Issuance (SP3-5)

**Files:**
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`
- Create: `features/feature_invoice/test/data/repositories/invoice_hash_integration_test.dart`

### Context for implementer

This is the most critical task — hash computation must happen atomically with invoice creation. The approach:

1. The DAO's `insertInvoiceWithDetails` method is extended with a **hash callback** parameter.
2. Inside the transaction: counter increment → get previous hash → call callback with (sequentialNumber, previousHash) → insert invoice → insert hash.
3. The repository provides the callback using `InvoiceHashService`.
4. The repository also needs to receive the NIF and `generatedAt` timestamp.

The key insight: the sequential number is only known inside the transaction (assigned by counter increment), but the hash needs it. The callback pattern solves this cleanly — the DAO calls the callback with the number, the callback returns the hash string.

**Android analogy:** This is like Room's `@Transaction` method calling a lambda that computes derived data within the same DB transaction scope.

- [ ] **Step 1: Write integration test for hash-during-issuance**

Create `features/feature_invoice/test/data/repositories/invoice_hash_integration_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/repositories/invoice_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  late InvoiceDatabase db;
  late InvoiceDao dao;
  late InvoiceRepositoryImpl repository;

  setUp(() {
    db = InvoiceDatabase(NativeDatabase.memory());
    dao = InvoiceDao(db);
    repository = InvoiceRepositoryImpl(
      invoiceDao: dao,
      hashService: const InvoiceHashService(),
    );
  });

  tearDown(() => db.close());

  group('invoice issuance with hash', () {
    test('first invoice in series has hash with empty previousHash', () async {
      final result = await repository.issueInvoice(
        lineItems: [
          const InvoiceLineItem(
            description: 'Corte de pelo',
            quantity: 1,
            unitPrice: 25.0,
            ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: 'A',
        taxBreakdowns: [
          const TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21.0,
            baseImponible: 20.66,
            cuotaIva: 4.34,
          ),
        ],
        totalAmount: 25.0,
        totalTax: 4.34,
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(result.isRight(), true);
      final invoice = result.getOrElse((_) => throw Exception('Expected Right'));
      expect(invoice.currentHash, isNotNull);
      expect(invoice.currentHash!.length, 64);
      expect(invoice.previousHash, isNull); // First in chain

      // Verify hash is persisted in DB
      final hashRecord = await dao.getHashByInvoiceId(invoice.id);
      expect(hashRecord, isNotNull);
      expect(hashRecord!.currentHash, invoice.currentHash);
      expect(hashRecord.previousHash, isNull);
    });

    test('second invoice chains to first invoice hash', () async {
      // Issue first invoice
      final first = await repository.issueInvoice(
        lineItems: [
          const InvoiceLineItem(
            description: 'Corte', quantity: 1,
            unitPrice: 25.0, ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: 'A',
        taxBreakdowns: [
          const TaxBreakdown(
            ivaType: IvaType.general, tipoImpositivo: 21.0,
            baseImponible: 20.66, cuotaIva: 4.34,
          ),
        ],
        totalAmount: 25.0, totalTax: 4.34,
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final firstInvoice = first.getOrElse((_) => throw Exception());

      // Issue second invoice
      final second = await repository.issueInvoice(
        lineItems: [
          const InvoiceLineItem(
            description: 'Tinte', quantity: 1,
            unitPrice: 45.0, ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: 'A',
        taxBreakdowns: [
          const TaxBreakdown(
            ivaType: IvaType.general, tipoImpositivo: 21.0,
            baseImponible: 37.19, cuotaIva: 7.81,
          ),
        ],
        totalAmount: 45.0, totalTax: 7.81,
        nif: '12345678Z',
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      final secondInvoice = second.getOrElse((_) => throw Exception());
      expect(secondInvoice.currentHash, isNotNull);
      expect(secondInvoice.previousHash, firstInvoice.currentHash);
      expect(secondInvoice.currentHash, isNot(firstInvoice.currentHash));
    });

    test('different series have independent hash chains', () async {
      // Series A
      final a1 = await repository.issueInvoice(
        lineItems: [
          const InvoiceLineItem(
            description: 'Item', quantity: 1,
            unitPrice: 10.0, ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2, clientId: null, seriesPrefix: 'A',
        taxBreakdowns: [
          const TaxBreakdown(
            ivaType: IvaType.general, tipoImpositivo: 21.0,
            baseImponible: 8.26, cuotaIva: 1.74,
          ),
        ],
        totalAmount: 10.0, totalTax: 1.74,
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      // Series B
      final b1 = await repository.issueInvoice(
        lineItems: [
          const InvoiceLineItem(
            description: 'Item', quantity: 1,
            unitPrice: 10.0, ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2, clientId: null, seriesPrefix: 'B',
        taxBreakdowns: [
          const TaxBreakdown(
            ivaType: IvaType.general, tipoImpositivo: 21.0,
            baseImponible: 8.26, cuotaIva: 1.74,
          ),
        ],
        totalAmount: 10.0, totalTax: 1.74,
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final invoiceA = a1.getOrElse((_) => throw Exception());
      final invoiceB = b1.getOrElse((_) => throw Exception());

      // Both should have no previous hash (first in their series)
      expect(invoiceA.previousHash, isNull);
      expect(invoiceB.previousHash, isNull);
    });
  });
}
```

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/features/feature_invoice && flutter test test/data/repositories/invoice_hash_integration_test.dart
```

Expected: FAIL — `issueInvoice` doesn't accept `nif`/`generatedAt` params, and repository doesn't compute hashes.

- [ ] **Step 2: Extend InvoiceRepository interface with hash-related parameters**

In `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`, add `nif` and `generatedAt` to `issueInvoice`:

```dart
Future<Either<Failure, Invoice>> issueInvoice({
  required List<InvoiceLineItem> lineItems,
  required InvoiceType invoiceType,
  required String? clientId,
  required String seriesPrefix,
  required List<TaxBreakdown> taxBreakdowns,
  required double totalAmount,
  required double totalTax,
  required String nif,
  required String generatedAt,
});
```

- [ ] **Step 3: Update IssueInvoiceUseCase to pass nif and generatedAt**

In `core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart`, update the repository call inside the `configResult.fold`:

```dart
return _invoiceRepository.issueInvoice(
  lineItems: params.lineItems,
  invoiceType: params.invoiceType,
  clientId: params.clientId,
  seriesPrefix: config.invoiceSeriesPrefix,
  taxBreakdowns: taxResult.breakdowns,
  totalAmount: taxResult.totalAmount,
  totalTax: taxResult.totalTax,
  nif: config.nif.value,
  generatedAt: _formatGeneratedAt(DateTime.now()),
);
```

Add the timestamp formatting helper (at the bottom of the class):

```dart
/// Formats a DateTime as ISO 8601 with timezone offset for Spain.
///
/// Example: `2027-01-15T19:20:30+01:00`
static String _formatGeneratedAt(DateTime dateTime) {
  final local = dateTime.toLocal();
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = offset.inHours.abs().toString().padLeft(2, '0');
  final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
  final iso = local.toIso8601String().split('.').first;
  return '$iso$sign$hours:$minutes';
}
```

- [ ] **Step 4: Modify DAO `insertInvoiceWithDetails` to accept hash callback**

In `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`, update the method signature and transaction:

```dart
/// Callback that computes a hash given the sequential number and previous hash.
/// Returns the computed hash string.
typedef HashComputer = String Function(int sequentialNumber, String? previousHash);

/// Data needed for hash storage alongside the computed hash.
class HashInsertData {
  const HashInsertData({required this.nif, required this.generatedAtIso});
  final String nif;
  final String generatedAtIso;
}

/// Inserts an invoice, its line items, tax breakdowns, computes + stores hash,
/// and increments the series counter — all in a single atomic transaction.
///
/// Returns a record of (sequentialNumber, currentHash).
Future<({int sequentialNumber, String? currentHash, String? previousHash})>
    insertInvoiceWithDetails({
  required InvoiceRecord invoice,
  required List<LineItemRecord> items,
  required List<TaxBreakdownRecord> breakdowns,
  HashComputer? computeHash,
  HashInsertData? hashData,
}) {
  return transaction(() async {
    // 1. Get next sequential number atomically.
    final counter = await (select(invoiceCounters)
          ..where((t) => t.seriesPrefix.equals(invoice.seriesPrefix)))
        .getSingleOrNull();

    final nextNumber = (counter?.lastNumber ?? 0) + 1;

    if (counter == null) {
      await into(invoiceCounters).insert(
        InvoiceCountersCompanion.insert(
          seriesPrefix: invoice.seriesPrefix,
          lastNumber: nextNumber,
        ),
      );
    } else {
      await (update(invoiceCounters)
            ..where((t) => t.seriesPrefix.equals(invoice.seriesPrefix)))
          .write(InvoiceCountersCompanion(
        lastNumber: Value(nextNumber),
      ));
    }

    // 2. Compute hash (inside transaction for atomicity).
    String? currentHash;
    String? previousHashValue;

    if (computeHash != null) {
      final lastHash = await (select(invoiceHashes)
            ..where((t) => t.seriesPrefix.equals(invoice.seriesPrefix))
            ..orderBy([(t) => OrderingTerm.desc(t.sequenceNumber)])
            ..limit(1))
          .getSingleOrNull();

      previousHashValue = lastHash?.currentHash;
      currentHash = computeHash(nextNumber, previousHashValue);
    }

    // 3. Insert the invoice with the sequential number.
    await into(invoices).insert(
      InvoicesCompanion.insert(
        id: invoice.id,
        seriesPrefix: invoice.seriesPrefix,
        sequentialNumber: nextNumber,
        invoiceType: invoice.invoiceType,
        clientId: Value(invoice.clientId),
        totalAmount: invoice.totalAmount,
        totalTax: invoice.totalTax,
        issuedAt: invoice.issuedAt,
        generatedAt: invoice.generatedAt,
        status: invoice.status,
      ),
    );

    // 4. Insert line items.
    for (final item in items) {
      await into(invoiceLineItems).insert(
        InvoiceLineItemsCompanion.insert(
          invoiceId: invoice.id,
          description: item.description,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          ivaType: item.ivaType,
          productId: Value(item.productId),
        ),
      );
    }

    // 5. Insert tax breakdowns.
    for (final breakdown in breakdowns) {
      await into(invoiceTaxBreakdowns).insert(
        InvoiceTaxBreakdownsCompanion.insert(
          invoiceId: invoice.id,
          ivaType: breakdown.ivaType,
          tipoImpositivo: breakdown.tipoImpositivo,
          baseImponible: breakdown.baseImponible,
          cuotaIva: breakdown.cuotaIva,
        ),
      );
    }

    // 6. Insert hash record (stores NIF + generatedAtIso for verification round-trip).
    if (currentHash != null && hashData != null) {
      await into(invoiceHashes).insert(
        InvoiceHashesCompanion.insert(
          invoiceId: invoice.id,
          seriesPrefix: invoice.seriesPrefix,
          sequenceNumber: nextNumber,
          nif: hashData.nif,
          generatedAtIso: hashData.generatedAtIso,
          previousHash: Value(previousHashValue),
          currentHash: currentHash,
          computedAt: DateTime.now(),
        ),
      );
    }

    return (
      sequentialNumber: nextNumber,
      currentHash: currentHash,
      previousHash: previousHashValue,
    );
  });
}
```

- [ ] **Step 5: Update InvoiceRepositoryImpl to compute hashes**

Modify `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`:

Add `InvoiceHashService` dependency:

```dart
class InvoiceRepositoryImpl implements InvoiceRepository {
  InvoiceRepositoryImpl({
    required InvoiceDao invoiceDao,
    required InvoiceHashService hashService,
    Uuid? uuid,
  })  : _invoiceDao = invoiceDao,
        _hashService = hashService,
        _uuid = uuid ?? const Uuid();

  final InvoiceDao _invoiceDao;
  final InvoiceHashService _hashService;
  final Uuid _uuid;
```

Update `issueInvoice`:

```dart
@override
Future<Either<Failure, Invoice>> issueInvoice({
  required List<InvoiceLineItem> lineItems,
  required InvoiceType invoiceType,
  required String? clientId,
  required String seriesPrefix,
  required List<TaxBreakdown> taxBreakdowns,
  required double totalAmount,
  required double totalTax,
  required String nif,
  required String generatedAt,
}) async {
  try {
    final invoiceId = _uuid.v4();
    final now = DateTime.now();

    final invoiceRecord = InvoiceRecord(
      id: invoiceId,
      seriesPrefix: seriesPrefix,
      sequentialNumber: 0, // Placeholder — DAO assigns the real number.
      invoiceType: invoiceType.name,
      clientId: clientId,
      totalAmount: totalAmount,
      totalTax: totalTax,
      issuedAt: now,
      generatedAt: now,
      status: InvoiceStatus.issued.name,
    );

    final lineItemRecords = lineItems
        .map((item) => LineItemRecord(
              id: 0, invoiceId: invoiceId,
              description: item.description, quantity: item.quantity,
              unitPrice: item.unitPrice, ivaType: item.ivaType.name,
              productId: item.productId,
            ))
        .toList();

    final breakdownRecords = taxBreakdowns
        .map((b) => TaxBreakdownRecord(
              id: 0, invoiceId: invoiceId,
              ivaType: b.ivaType.name, tipoImpositivo: b.tipoImpositivo,
              baseImponible: b.baseImponible, cuotaIva: b.cuotaIva,
            ))
        .toList();

    final result = await _invoiceDao.insertInvoiceWithDetails(
      invoice: invoiceRecord,
      items: lineItemRecords,
      breakdowns: breakdownRecords,
      computeHash: (sequentialNumber, previousHash) {
        return _hashService.computeAltaHash(
          nif: nif,
          seriesPrefix: seriesPrefix,
          issuedAt: now,
          invoiceType: invoiceType,
          totalTax: totalTax,
          totalAmount: totalAmount,
          previousHash: previousHash ?? '',
          generatedAt: generatedAt,
        );
      },
      hashData: HashInsertData(nif: nif, generatedAtIso: generatedAt),
    );

    return Right(
      Invoice(
        id: invoiceId,
        seriesPrefix: seriesPrefix,
        sequentialNumber: result.sequentialNumber,
        invoiceType: invoiceType,
        lineItems: lineItems,
        taxBreakdowns: taxBreakdowns,
        totalAmount: totalAmount,
        totalTax: totalTax,
        issuedAt: now,
        generatedAt: now,
        status: InvoiceStatus.issued,
        clientId: clientId,
        currentHash: result.currentHash,
        previousHash: result.previousHash,
      ),
    );
  } on Exception catch (e) {
    return Left(CacheFailure('Failed to issue invoice: $e'));
  }
}
```

- [ ] **Step 6: Update DI registration**

In `features/feature_invoice/lib/src/di/invoice_injection.dart`, update the repository registration:

```dart
// --- Hash Service ---
..registerLazySingleton(() => const InvoiceHashService())

// --- Repository ---
..registerLazySingleton<InvoiceRepository>(
  () => InvoiceRepositoryImpl(
    invoiceDao: sl(),
    hashService: sl(),
  ),
)
```

- [ ] **Step 7: Fix existing tests that break from signature changes**

**Two categories of test breakage:**

**A) Use case tests** — `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart`:
- `InvoiceRepository.issueInvoice` signature changed (new `nif` and `generatedAt` params).
- Update all mock `when()` calls:

```dart
when(() => mockRepo.issueInvoice(
  lineItems: any(named: 'lineItems'),
  invoiceType: any(named: 'invoiceType'),
  clientId: any(named: 'clientId'),
  seriesPrefix: any(named: 'seriesPrefix'),
  taxBreakdowns: any(named: 'taxBreakdowns'),
  totalAmount: any(named: 'totalAmount'),
  totalTax: any(named: 'totalTax'),
  nif: any(named: 'nif'),
  generatedAt: any(named: 'generatedAt'),
)).thenAnswer((_) async => Right(_sampleInvoice()));
```

- Also add mock for `getLastInvoiceTimestamp` (needed by clock guard):
```dart
when(() => mockRepo.getLastInvoiceTimestamp(any()))
    .thenAnswer((_) async => const Right(null));
```

**B) DAO tests** — `features/feature_invoice/test/data/datasources/invoice_dao_test.dart` (if exists):
- `insertInvoiceWithDetails` return type changed from `Future<int>` to `Future<({int sequentialNumber, String? currentHash, String? previousHash})>`.
- Update assertions from `expect(result, 1)` to `expect(result.sequentialNumber, 1)`.
- The new `computeHash` and `hashData` params are optional, so existing calls still compile — only the return value destructuring changes.

- [ ] **Step 8: Run all tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run test
```

Expected: ALL PASS — hash integration test + fixed existing tests.

- [ ] **Step 9: Commit**

```bash
git add -A  # Many files changed across packages
git commit -m "feat(sp3-5): integrate SHA-256 hash computation into invoice issuance transaction"
```

---

## Task 6: VerifyHashChainUseCase (SP3-6)

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart`
- Create: `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart`
- Create: `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart`
- Create: `features/feature_invoice/lib/src/data/repositories/invoice_hash_repository_impl.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`

### Context for implementer

The verification use case walks the hash chain for a series, recomputing each hash and comparing it to the stored hash. It returns either `valid` or a list of broken links. This requires:
1. An abstract `InvoiceHashRepository` in the domain layer (so the use case doesn't depend on Drift).
2. A concrete implementation in `feature_invoice` that delegates to the DAO.
3. The use case itself that orchestrates verification.

**Key design:** The use case needs the invoice data (NIF, dates, amounts) to recompute hashes, so the repository must return enough data for recomputation — not just the stored hashes.

- [ ] **Step 1: Create InvoiceHashRepository interface**

Create `core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';

/// A record containing all data needed to verify a hash chain link.
class HashChainLink {
  const HashChainLink({
    required this.invoiceId,
    required this.seriesPrefix,
    required this.sequenceNumber,
    required this.nif,
    required this.issuedAt,
    required this.invoiceType,
    required this.totalTax,
    required this.totalAmount,
    required this.generatedAt,
    required this.storedHash,
    this.storedPreviousHash,
  });

  final String invoiceId;
  final String seriesPrefix;
  final int sequenceNumber;
  final String nif;
  final DateTime issuedAt;
  final InvoiceType invoiceType;
  final double totalTax;
  final double totalAmount;
  final String generatedAt;
  final String storedHash;
  final String? storedPreviousHash;
}

/// Domain contract for hash chain verification data access.
abstract class InvoiceHashRepository {
  /// Returns the full chain for a series with all data needed for recomputation.
  Future<Either<Failure, List<HashChainLink>>> getChainForVerification(
    String seriesPrefix,
  );

  /// Returns all unique series prefixes that have hash chains.
  Future<Either<Failure, List<String>>> getAllSeriesPrefixes();
}
```

- [ ] **Step 2: Create VerifyHashChainUseCase with tests**

Create `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockInvoiceHashRepository extends Mock implements InvoiceHashRepository {}

void main() {
  late MockInvoiceHashRepository mockRepo;
  late VerifyHashChainUseCase useCase;
  const hashService = InvoiceHashService();

  setUp(() {
    mockRepo = MockInvoiceHashRepository();
    useCase = VerifyHashChainUseCase(
      hashRepository: mockRepo,
      hashService: hashService,
    );
  });

  HashChainLink _link({
    required int seq,
    required String hash,
    String? previousHash,
    String nif = '12345678Z',
    String prefix = 'A',
    double totalTax = 4.34,
    double totalAmount = 25.00,
    String generatedAt = '2027-01-15T19:20:30+01:00',
  }) {
    return HashChainLink(
      invoiceId: 'inv-$seq',
      seriesPrefix: prefix,
      sequenceNumber: seq,
      nif: nif,
      issuedAt: DateTime(2027, 1, 15),
      invoiceType: InvoiceType.f2,
      totalTax: totalTax,
      totalAmount: totalAmount,
      generatedAt: generatedAt,
      storedHash: hash,
      storedPreviousHash: previousHash,
    );
  }

  group('verify', () {
    test('returns valid for empty chain', () async {
      when(() => mockRepo.getChainForVerification('A'))
          .thenAnswer((_) async => const Right([]));

      final result = await useCase.verify('A');

      expect(result.isRight(), true);
      result.fold((_) {}, (verification) {
        expect(verification.isValid, true);
        expect(verification.brokenLinks, isEmpty);
      });
    });

    test('returns valid for a correct single-invoice chain', () async {
      final hash = hashService.computeAltaHash(
        nif: '12345678Z', seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15), invoiceType: InvoiceType.f2,
        totalTax: 4.34, totalAmount: 25.00,
        previousHash: '', generatedAt: '2027-01-15T19:20:30+01:00',
      );

      when(() => mockRepo.getChainForVerification('A'))
          .thenAnswer((_) async => Right([
                _link(seq: 1, hash: hash),
              ]));

      final result = await useCase.verify('A');

      expect(result.isRight(), true);
      result.fold((_) {}, (v) => expect(v.isValid, true));
    });

    test('returns valid for a correct multi-invoice chain', () async {
      final hash1 = hashService.computeAltaHash(
        nif: '12345678Z', seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15), invoiceType: InvoiceType.f2,
        totalTax: 4.34, totalAmount: 25.00,
        previousHash: '', generatedAt: '2027-01-15T19:20:30+01:00',
      );
      final hash2 = hashService.computeAltaHash(
        nif: '12345678Z', seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15), invoiceType: InvoiceType.f2,
        totalTax: 10.00, totalAmount: 50.00,
        previousHash: hash1, generatedAt: '2027-01-15T20:00:00+01:00',
      );

      when(() => mockRepo.getChainForVerification('A'))
          .thenAnswer((_) async => Right([
                _link(seq: 1, hash: hash1),
                _link(seq: 2, hash: hash2, previousHash: hash1,
                    totalTax: 10.00, totalAmount: 50.00,
                    generatedAt: '2027-01-15T20:00:00+01:00'),
              ]));

      final result = await useCase.verify('A');
      result.fold((_) {}, (v) => expect(v.isValid, true));
    });

    test('detects tampered hash', () async {
      when(() => mockRepo.getChainForVerification('A'))
          .thenAnswer((_) async => Right([
                _link(seq: 1, hash: 'tampered_hash_value_that_is_wrong'),
              ]));

      final result = await useCase.verify('A');
      result.fold((_) {}, (v) {
        expect(v.isValid, false);
        expect(v.brokenLinks.length, 1);
        expect(v.brokenLinks.first.sequenceNumber, 1);
      });
    });

    test('detects break in chain continuity', () async {
      final hash1 = hashService.computeAltaHash(
        nif: '12345678Z', seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15), invoiceType: InvoiceType.f2,
        totalTax: 4.34, totalAmount: 25.00,
        previousHash: '', generatedAt: '2027-01-15T19:20:30+01:00',
      );
      // hash2 is correct but its storedPreviousHash is wrong
      final wrongPrevious = 'aaaa' * 16; // 64 chars
      final hash2WithWrongChain = hashService.computeAltaHash(
        nif: '12345678Z', seriesPrefix: 'A',
        issuedAt: DateTime(2027, 1, 15), invoiceType: InvoiceType.f2,
        totalTax: 10.00, totalAmount: 50.00,
        previousHash: wrongPrevious, generatedAt: '2027-01-15T20:00:00+01:00',
      );

      when(() => mockRepo.getChainForVerification('A'))
          .thenAnswer((_) async => Right([
                _link(seq: 1, hash: hash1),
                _link(
                  seq: 2, hash: hash2WithWrongChain,
                  previousHash: wrongPrevious,
                  totalTax: 10.00, totalAmount: 50.00,
                  generatedAt: '2027-01-15T20:00:00+01:00',
                ),
              ]));

      final result = await useCase.verify('A');
      result.fold((_) {}, (v) {
        expect(v.isValid, false);
        expect(v.brokenLinks.length, 1);
        expect(v.brokenLinks.first.sequenceNumber, 2);
      });
    });
  });
}
```

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/core/mollar_invoice_domain && flutter test test/usecases/verify_hash_chain_use_case_test.dart
```

Expected: FAIL — `VerifyHashChainUseCase` doesn't exist.

- [ ] **Step 3: Implement VerifyHashChainUseCase**

Create `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_hash_repository.dart';
import 'package:mollar_invoice_domain/src/services/invoice_hash_service.dart';

/// Result of verifying a hash chain for a single series.
class ChainVerificationResult {
  const ChainVerificationResult({
    required this.seriesPrefix,
    required this.totalLinks,
    required this.brokenLinks,
  });

  final String seriesPrefix;
  final int totalLinks;
  final List<BrokenLink> brokenLinks;

  bool get isValid => brokenLinks.isEmpty;
}

/// Describes a single broken link in the hash chain.
class BrokenLink {
  const BrokenLink({
    required this.invoiceId,
    required this.sequenceNumber,
    required this.reason,
  });

  final String invoiceId;
  final int sequenceNumber;
  final String reason;
}

/// Walks the hash chain for a series, recomputes each hash, and confirms integrity.
class VerifyHashChainUseCase {
  const VerifyHashChainUseCase({
    required InvoiceHashRepository hashRepository,
    required InvoiceHashService hashService,
  })  : _hashRepository = hashRepository,
        _hashService = hashService;

  final InvoiceHashRepository _hashRepository;
  final InvoiceHashService _hashService;

  /// Verifies the hash chain for a single [seriesPrefix].
  Future<Either<Failure, ChainVerificationResult>> verify(
    String seriesPrefix,
  ) async {
    final chainResult =
        await _hashRepository.getChainForVerification(seriesPrefix);

    return chainResult.fold(
      Left.new,
      (chain) {
        final brokenLinks = <BrokenLink>[];
        String? expectedPreviousHash;

        for (final link in chain) {
          // 1. Check previousHash continuity.
          if (link.storedPreviousHash != expectedPreviousHash) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Previous hash mismatch: '
                  'stored="${link.storedPreviousHash}", '
                  'expected="$expectedPreviousHash"',
            ));
          }

          // 2. Recompute hash and compare.
          final recomputed = _hashService.computeAltaHash(
            nif: link.nif,
            seriesPrefix: link.seriesPrefix,
            issuedAt: link.issuedAt,
            invoiceType: link.invoiceType,
            totalTax: link.totalTax,
            totalAmount: link.totalAmount,
            previousHash: link.storedPreviousHash ?? '',
            generatedAt: link.generatedAt,
          );

          if (recomputed != link.storedHash) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Hash mismatch: stored="${link.storedHash}", '
                  'recomputed="$recomputed"',
            ));
          }

          expectedPreviousHash = link.storedHash;
        }

        return Right(ChainVerificationResult(
          seriesPrefix: seriesPrefix,
          totalLinks: chain.length,
          brokenLinks: brokenLinks,
        ));
      },
    );
  }

  /// Verifies all hash chains across all series.
  Future<Either<Failure, List<ChainVerificationResult>>> verifyAll() async {
    final prefixesResult = await _hashRepository.getAllSeriesPrefixes();

    return prefixesResult.fold(
      Left.new,
      (prefixes) async {
        final results = <ChainVerificationResult>[];
        for (final prefix in prefixes) {
          final result = await verify(prefix);
          final verification = result.fold(
            (_) => ChainVerificationResult(
              seriesPrefix: prefix,
              totalLinks: 0,
              brokenLinks: [
                BrokenLink(
                  invoiceId: '',
                  sequenceNumber: 0,
                  reason: 'Failed to load chain for verification',
                ),
              ],
            ),
            (v) => v,
          );
          results.add(verification);
        }
        return Right(results);
      },
    );
  }
}
```

- [ ] **Step 4: Export new files from barrel**

Add to `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`:

```dart
export 'src/repositories/invoice_hash_repository.dart';
export 'src/usecases/verify_hash_chain_use_case.dart';
```

- [ ] **Step 5: Run verification tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/core/mollar_invoice_domain && flutter test test/usecases/verify_hash_chain_use_case_test.dart
```

Expected: ALL PASS.

- [ ] **Step 6: Create InvoiceHashRepositoryImpl**

Create `features/feature_invoice/lib/src/data/repositories/invoice_hash_repository_impl.dart`:

```dart
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Concrete implementation of [InvoiceHashRepository] backed by Drift.
class InvoiceHashRepositoryImpl implements InvoiceHashRepository {
  const InvoiceHashRepositoryImpl({required InvoiceDao invoiceDao})
      : _dao = invoiceDao;

  final InvoiceDao _dao;

  @override
  Future<Either<Failure, List<HashChainLink>>> getChainForVerification(
    String seriesPrefix,
  ) async {
    try {
      final hashRecords = await _dao.getFullChain(seriesPrefix);
      final links = <HashChainLink>[];

      for (final hash in hashRecords) {
        final invoice = await _dao.getInvoiceById(hash.invoiceId);
        if (invoice == null) {
          return Left(CacheFailure(
            'Invoice ${hash.invoiceId} referenced by hash chain but not found',
          ));
        }

        links.add(HashChainLink(
          invoiceId: hash.invoiceId,
          seriesPrefix: hash.seriesPrefix,
          sequenceNumber: hash.sequenceNumber,
          nif: hash.nif, // Stored at hash computation time
          issuedAt: invoice.issuedAt,
          invoiceType: InvoiceType.values.byName(invoice.invoiceType),
          totalTax: invoice.totalTax,
          totalAmount: invoice.totalAmount,
          generatedAt: hash.generatedAtIso, // Exact string used for hash
          storedHash: hash.currentHash,
          storedPreviousHash: hash.previousHash,
        ));
      }

      return Right(links);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to load chain: $e'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getAllSeriesPrefixes() async {
    try {
      // Query distinct series prefixes from invoice_hashes
      final chains = await _dao.getAllHashSeriesPrefixes();
      return Right(chains);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to load series prefixes: $e'));
    }
  }

}
```

- [ ] **Step 7: Add `getAllHashSeriesPrefixes` to DAO**

In `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`:

```dart
/// Returns all distinct series prefixes that have hash records.
Future<List<String>> getAllHashSeriesPrefixes() async {
  final query = selectOnly(invoiceHashes, distinct: true)
    ..addColumns([invoiceHashes.seriesPrefix]);
  final rows = await query.get();
  return rows.map((row) => row.read(invoiceHashes.seriesPrefix)!).toList();
}
```

- [ ] **Step 8: Register in DI**

In `features/feature_invoice/lib/src/di/invoice_injection.dart`:

```dart
// --- Hash Repository ---
..registerLazySingleton<InvoiceHashRepository>(
  () => InvoiceHashRepositoryImpl(invoiceDao: sl()),
)

// --- Use Cases ---
..registerLazySingleton(() => VerifyHashChainUseCase(
      hashRepository: sl(),
      hashService: sl(),
    ))
```

Add imports for `InvoiceHashRepositoryImpl` and `InvoiceHashRepository`.

- [ ] **Step 9: Run all tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run test
```

Expected: ALL PASS.

- [ ] **Step 10: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart \
  core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart \
  core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart \
  core/mollar_invoice_domain/lib/mollar_invoice_domain.dart \
  features/feature_invoice/lib/src/data/repositories/invoice_hash_repository_impl.dart \
  features/feature_invoice/lib/src/data/datasources/invoice_dao.dart \
  features/feature_invoice/lib/src/di/invoice_injection.dart
git commit -m "feat(sp3-6): add VerifyHashChainUseCase with chain integrity verification"
```

---

## Task 7: Clock Manipulation Detection (SP3-8)

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart`
- Modify: `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`
- Create: `core/mollar_invoice_domain/test/usecases/issue_invoice_clock_guard_test.dart`

### Context for implementer

Before issuing an invoice, compare `DateTime.now()` with the last invoice's `generatedAt`. If the current time is before the last invoice's time, block issuance — the system clock has been tampered with (or rolled back). This prevents creating invoices with timestamps that break the chain's chronological ordering, which is a Verifactu violation.

**Android analogy:** Like `SystemClock` checks in security-sensitive Android apps that detect time manipulation.

- [ ] **Step 1: Add method to InvoiceRepository for last invoice timestamp**

In `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`:

```dart
/// Returns the generatedAt timestamp of the most recent invoice in a series.
Future<Either<Failure, DateTime?>> getLastInvoiceTimestamp(String seriesPrefix);
```

- [ ] **Step 2: Implement in InvoiceRepositoryImpl**

In `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`:

```dart
@override
Future<Either<Failure, DateTime?>> getLastInvoiceTimestamp(
  String seriesPrefix,
) async {
  try {
    final lastHash = await _invoiceDao.getLastHashForSeries(seriesPrefix);
    if (lastHash == null) return const Right(null);

    final invoice = await _invoiceDao.getInvoiceById(lastHash.invoiceId);
    return Right(invoice?.generatedAt);
  } on Exception catch (e) {
    return Left(CacheFailure('Failed to get last timestamp: $e'));
  }
}
```

- [ ] **Step 3: Write failing test for clock guard**

Create `core/mollar_invoice_domain/test/usecases/issue_invoice_clock_guard_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}
class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

void main() {
  late MockInvoiceRepository mockRepo;
  late MockBusinessConfigRepository mockConfigRepo;
  late IssueInvoiceUseCase useCase;

  setUp(() {
    mockRepo = MockInvoiceRepository();
    mockConfigRepo = MockBusinessConfigRepository();
    useCase = IssueInvoiceUseCase(
      invoiceRepository: mockRepo,
      businessConfigRepository: mockConfigRepo,
    );
  });

  setUpAll(() {
    registerFallbackValue(InvoiceType.f2);
    registerFallbackValue(const <InvoiceLineItem>[]);
    registerFallbackValue(const <TaxBreakdown>[]);
  });

  BusinessConfig _config() => BusinessConfig(
        nif: SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Exception()),
        nombreRazon: 'Test Business',
        street: 'Calle Test 1',
        postalCode: '07001',
        city: 'Palma',
        province: 'Illes Balears',
        invoiceSeriesPrefix: 'A',
        installationNumber: '001',
        softwareId: 'MOLLAR01',
        softwareVersion: '1.0.0',
      );

  test('blocks issuance when clock is behind last invoice', () async {
    // Last invoice was at future time (clock was moved forward then back)
    final futureTime = DateTime.now().add(const Duration(hours: 1));

    when(() => mockConfigRepo.getConfig())
        .thenAnswer((_) async => Right(_config()));
    when(() => mockRepo.getLastInvoiceTimestamp(any()))
        .thenAnswer((_) async => Right(futureTime));

    final result = await useCase.call(IssueInvoiceParams(
      lineItems: [
        const InvoiceLineItem(
          description: 'Test', quantity: 1,
          unitPrice: 10.0, ivaType: IvaType.general,
        ),
      ],
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Expected Left'),
    );
  });

  test('allows issuance when no previous invoices exist', () async {
    when(() => mockConfigRepo.getConfig())
        .thenAnswer((_) async => Right(_config()));
    when(() => mockRepo.getLastInvoiceTimestamp(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => mockRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: any(named: 'invoiceType'),
          clientId: any(named: 'clientId'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
          nif: any(named: 'nif'),
          generatedAt: any(named: 'generatedAt'),
        )).thenAnswer((_) async => Right(Invoice(
          id: 'test', seriesPrefix: 'A', sequentialNumber: 1,
          invoiceType: InvoiceType.f2,
          lineItems: const [], taxBreakdowns: const [],
          totalAmount: 10.0, totalTax: 1.74,
          issuedAt: DateTime.now(), generatedAt: DateTime.now(),
          status: InvoiceStatus.issued,
        )));

    final result = await useCase.call(IssueInvoiceParams(
      lineItems: [
        const InvoiceLineItem(
          description: 'Test', quantity: 1,
          unitPrice: 10.0, ivaType: IvaType.general,
        ),
      ],
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isRight(), true);
  });
}
```

Run:
```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/core/mollar_invoice_domain && flutter test test/usecases/issue_invoice_clock_guard_test.dart
```

Expected: FAIL — clock check not implemented yet.

- [ ] **Step 4: Add clock guard to IssueInvoiceUseCase**

In `core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart`, add the clock check inside the `configResult.fold` success branch, before calling `issueInvoice`:

```dart
// Clock manipulation guard: reject if current time < last invoice time.
final timestampResult = await _invoiceRepository.getLastInvoiceTimestamp(
  config.invoiceSeriesPrefix,
);

return timestampResult.fold(
  Left.new,
  (lastTimestamp) async {
    if (lastTimestamp != null && DateTime.now().isBefore(lastTimestamp)) {
      return const Left(ValidationFailure(
        'System clock appears to be behind the last invoice timestamp. '
        'Please verify your device clock is correct before issuing invoices.',
      ));
    }

    return _invoiceRepository.issueInvoice(
      lineItems: params.lineItems,
      invoiceType: params.invoiceType,
      clientId: params.clientId,
      seriesPrefix: config.invoiceSeriesPrefix,
      taxBreakdowns: taxResult.breakdowns,
      totalAmount: taxResult.totalAmount,
      totalTax: taxResult.totalTax,
      nif: config.nif.value,
      generatedAt: _formatGeneratedAt(DateTime.now()),
    );
  },
);
```

- [ ] **Step 5: Run clock guard tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv/core/mollar_invoice_domain && flutter test test/usecases/issue_invoice_clock_guard_test.dart
```

Expected: ALL PASS.

- [ ] **Step 6: Run all tests**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run test
```

Expected: ALL PASS (update any existing mocks that need the new `getLastInvoiceTimestamp` method).

- [ ] **Step 7: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart \
  core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart \
  core/mollar_invoice_domain/test/usecases/issue_invoice_clock_guard_test.dart \
  features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart
git commit -m "feat(sp3-8): add clock manipulation detection before invoice issuance"
```

---

## Task 8: Chain Verification on App Startup (SP3-7)

**Files:**
- Modify: `app/lib/src/` (app initialization)
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`

### Context for implementer

On app startup, run `VerifyHashChainUseCase.verifyAll()` in the background (non-blocking). If any chain is broken, show a warning dialog. For performance, store a "last verified sequence number" so we don't re-verify the full chain every time.

**Note:** This task is intentionally lighter on specific code because it depends heavily on the app's existing startup/scaffold pattern, which may vary. The implementer should read `app/lib/main.dart` and `app/lib/src/scaffold/app_scaffold.dart` to understand the current startup flow.

- [ ] **Step 1: Read current app startup flow**

Read these files to understand where to hook in:
- `app/lib/main.dart`
- `app/lib/src/scaffold/app_scaffold.dart`
- `app/lib/src/di/injection.dart`

- [ ] **Step 2: Create a startup verification service**

Create a lightweight service that runs verification after the app scaffold mounts:

```dart
// In app/ or feature_invoice — depends on existing patterns
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class StartupChainVerifier {
  const StartupChainVerifier({
    required VerifyHashChainUseCase verifyHashChain,
  }) : _verifyHashChain = verifyHashChain;

  final VerifyHashChainUseCase _verifyHashChain;

  /// Runs verification in background. Returns broken chain results (if any).
  Future<List<ChainVerificationResult>> verify() async {
    final result = await _verifyHashChain.verifyAll();
    return result.fold(
      (_) => [], // If we can't verify, don't block startup
      (results) => results.where((r) => !r.isValid).toList(),
    );
  }
}
```

- [ ] **Step 3: Hook into app startup**

In the app scaffold or main initialization, after DI is configured:

```dart
// Non-blocking — fire and forget with callback
WidgetsBinding.instance.addPostFrameCallback((_) async {
  final verifier = sl<StartupChainVerifier>();
  final brokenChains = await verifier.verify();
  if (brokenChains.isNotEmpty && mounted) {
    // Show warning dialog
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hash Chain Warning'),
        content: Text(
          'Invoice chain integrity issue detected in '
          '${brokenChains.length} series. '
          'Please contact support.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
});
```

- [ ] **Step 4: Register in DI**

```dart
..registerLazySingleton(() => StartupChainVerifier(
      verifyHashChain: sl(),
    ))
```

- [ ] **Step 5: Run all tests and verify app compiles**

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run analyze && melos run test
```

Expected: No analysis errors, all tests pass.

- [ ] **Step 6: Commit**

```bash
git add app/ features/feature_invoice/
git commit -m "feat(sp3-7): add hash chain verification on app startup with warning dialog"
```

---

## Summary

| Task | Story | What | Key Files |
|------|-------|------|-----------|
| 1 | SP3-1 | Pure InvoiceHashService (Alta + Anulación) | `mollar_invoice_domain/services/` |
| 2 | SP3-2 | InvoiceHashes Drift table + migration | `feature_invoice/tables/`, `app_database.dart` |
| 3 | SP3-3 | Hash DAO operations | `invoice_dao.dart` |
| 4 | SP3-4 | Hash fields on Invoice entity | `invoice.dart`, `invoice_repository_impl.dart` |
| 5 | SP3-5 | Hash integration in issuance transaction | DAO + repo + use case |
| 6 | SP3-6 | VerifyHashChainUseCase | `mollar_invoice_domain/usecases/` |
| 7 | SP3-8 | Clock manipulation detection | `issue_invoice_use_case.dart` |
| 8 | SP3-7 | Startup chain verification | `app/` startup flow |

**Total estimated commits:** 8 (one per task)

**AEAT spec verification note:** Before implementing, verify the exact hash field names and format against the official AEAT PDF `Veri-Factu_especificaciones_huella_hash_registros.pdf`. The field order and naming in this plan is based on the project spec which was derived from publicly available documentation. Adjustments may be needed if the official PDF differs.
