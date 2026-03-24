# SP2 — Invoice Numbering, Tax Breakdown & Invoice Types — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make invoices Verifactu-aware with F1/F2 types, atomic sequential numbering, and per-IVA-rate tax breakdowns.

**Architecture:** Bottom-up (Data → Domain → Presentation). New `InvoiceType` enum in `mollar_core`, new `TaxBreakdown` entity + `TaxBreakdownCalculator` service in `mollar_invoice_domain`, updated Drift schema in `feature_invoice` (no migrations — tables redefined), updated checkout flow in `feature_pos` with route-based client picker from `feature_client`.

**Tech Stack:** Flutter, Drift (SQLite), flutter_bloc, freezed, fpdart, go_router, mocktail, get_it

**Spec:** `docs/superpowers/specs/2026-03-24-sp2-invoice-numbering-tax-breakdown-design.md`

---

## Task 1: Add `InvoiceType` enum to `mollar_core`

**Files:**
- Create: `core/mollar_core/lib/src/enums/invoice_type.dart`
- Modify: `core/mollar_core/lib/mollar_core.dart`

- [ ] **Step 1: Create `InvoiceType` enum**

```dart
// core/mollar_core/lib/src/enums/invoice_type.dart

/// Spanish invoice types per Verifactu regulation.
///
/// - [f1]: Factura completa — requires client data (NIF + name).
/// - [f2]: Factura simplificada (ticket) — anonymous, max 3,000€.
enum InvoiceType { f1, f2 }
```

- [ ] **Step 2: Export from barrel**

In `core/mollar_core/lib/mollar_core.dart`, add:

```dart
export 'src/enums/invoice_type.dart';
```

After the existing `export 'src/enums/iva_type.dart';` line.

- [ ] **Step 3: Verify**

Run: `cd core/mollar_core && dart analyze`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add core/mollar_core/lib/src/enums/invoice_type.dart core/mollar_core/lib/mollar_core.dart
git commit -m "feat(core): add InvoiceType enum (f1/f2) for Verifactu"
```

---

## Task 2: Add `TaxBreakdown` entity to `mollar_invoice_domain`

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/entities/tax_breakdown.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`
- Modify: `core/mollar_invoice_domain/pubspec.yaml` (if `freezed_annotation` not already present)

- [ ] **Step 1: Create `TaxBreakdown` entity**

```dart
// core/mollar_invoice_domain/lib/src/entities/tax_breakdown.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'tax_breakdown.freezed.dart';

/// Tax breakdown for a single IVA rate group within an invoice.
///
/// Computed at issuance time and stored as a canonical record.
/// Used in the Verifactu XML and hash computation.
@freezed
abstract class TaxBreakdown with _$TaxBreakdown {
  const factory TaxBreakdown({
    /// IVA type (general, reducido, superreducido, exento).
    required IvaType ivaType,

    /// Tax rate as percentage (21.0, 10.0, 4.0, 0.0).
    required double tipoImpositivo,

    /// Net amount (total before tax) for this rate group.
    required double baseImponible,

    /// Tax amount for this rate group.
    required double cuotaIva,
  }) = _TaxBreakdown;
}
```

- [ ] **Step 2: Export from barrel**

In `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`, add after the entities export:

```dart
export 'src/entities/tax_breakdown.dart';
```

- [ ] **Step 3: Run build_runner**

Run: `cd core/mollar_invoice_domain && dart run build_runner build --delete-conflicting-outputs`
Expected: Generated `tax_breakdown.freezed.dart` successfully.

- [ ] **Step 4: Verify**

Run: `cd core/mollar_invoice_domain && dart analyze`
Expected: No issues found.

- [ ] **Step 5: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/entities/tax_breakdown.dart core/mollar_invoice_domain/lib/src/entities/tax_breakdown.freezed.dart core/mollar_invoice_domain/lib/mollar_invoice_domain.dart
git commit -m "feat(invoice-domain): add TaxBreakdown freezed entity"
```

---

## Task 3: Update `Invoice` entity and `InvoiceStatus`

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/entities/invoice.dart`

The existing `Invoice` entity needs new fields: `seriesPrefix`, `sequentialNumber`, `invoiceType`, `clientId`, `taxBreakdowns`, `totalAmount` (stored), `totalTax`, `generatedAt`. The `InvoiceStatus` enum needs `draft` removed and `annulled`/`corrected` added. The computed `totalAmount` getter must be replaced with the stored field.

- [ ] **Step 1: Update `InvoiceStatus` enum**

Replace the enum at line 7:

```dart
/// Represents the status lifecycle of an invoice.
///
/// - [issued]: Created at checkout.
/// - [paid]: Payment confirmed.
/// - [annulled]: Cancelled via Registro de Anulación (SP5).
/// - [corrected]: Superseded by a Rectificativa (SP5).
enum InvoiceStatus { issued, paid, annulled, corrected }
```

- [ ] **Step 2: Update `Invoice` freezed class**

Replace the `Invoice` class (lines 26-46) with:

```dart
/// Domain entity representing an invoice in the POS system.
///
/// This is a pure domain object with no framework dependencies.
/// All monetary values are canonical — computed at issuance and stored.
@freezed
abstract class Invoice with _$Invoice {
  const factory Invoice({
    required String id,
    required String seriesPrefix,
    required int sequentialNumber,
    required InvoiceType invoiceType,
    String? clientId,
    required List<InvoiceLineItem> lineItems,
    required List<TaxBreakdown> taxBreakdowns,
    required double totalAmount,
    required double totalTax,
    required DateTime issuedAt,
    required DateTime generatedAt,
    required InvoiceStatus status,
  }) = _Invoice;

  const Invoice._();

  /// Display number: e.g., "AF2-000001".
  String get displayNumber {
    final type = invoiceType == InvoiceType.f1 ? 'F1' : 'F2';
    final num = sequentialNumber.toString().padLeft(6, '0');
    return '$seriesPrefix$type-$num';
  }
}
```

- [ ] **Step 3: Add imports**

At the top of the file, ensure these imports exist:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/tax_breakdown.dart';
```

- [ ] **Step 4: Run build_runner**

Run: `cd core/mollar_invoice_domain && dart run build_runner build --delete-conflicting-outputs`
Expected: Regenerated `invoice.freezed.dart` successfully.

- [ ] **Step 5: Fix compilation errors across dependent packages**

The `Invoice` constructor changed — all call sites that create `Invoice` instances now need the new required fields. These compile errors are expected and will be fixed in subsequent tasks. For now, verify the domain package itself compiles:

Run: `cd core/mollar_invoice_domain && dart analyze`
Expected: No issues in this package (downstream packages will break temporarily).

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/entities/invoice.dart core/mollar_invoice_domain/lib/src/entities/invoice.freezed.dart
git commit -m "feat(invoice-domain): update Invoice entity with SP2 fields (seriesPrefix, sequentialNumber, invoiceType, taxBreakdowns, generatedAt)"
```

---

## Task 4: Create `TaxBreakdownCalculator` domain service

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart`
- Create: `core/mollar_invoice_domain/test/services/tax_breakdown_calculator_test.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`

- [ ] **Step 1: Write the failing tests**

```dart
// core/mollar_invoice_domain/test/services/tax_breakdown_calculator_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  late TaxBreakdownCalculator calculator;

  setUp(() {
    calculator = const TaxBreakdownCalculator();
  });

  group('TaxBreakdownCalculator', () {
    test('single item with 21% IVA', () {
      // Haircut at €25.00 (tax-inclusive)
      final items = [
        const InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25.00,
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].ivaType, IvaType.general);
      expect(result.breakdowns[0].tipoImpositivo, 21.0);
      expect(result.breakdowns[0].baseImponible, 20.66);
      expect(result.breakdowns[0].cuotaIva, 4.34);
      expect(result.totalAmount, 25.00);
      expect(result.totalTax, 4.34);
    });

    test('multiple items same IVA rate grouped', () {
      // Two items at 21%: €25 + €15 = €40 total
      final items = [
        const InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25.00,
          ivaType: IvaType.general,
        ),
        const InvoiceLineItem(
          description: 'Wash',
          quantity: 1,
          unitPrice: 15.00,
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      // Group total = 40.00, base = 40 / 1.21 = 33.06 (rounded), cuota = 6.94
      expect(result.breakdowns[0].baseImponible, 33.06);
      expect(result.breakdowns[0].cuotaIva, 6.94);
      expect(result.totalAmount, 40.00);
      expect(result.totalTax, 6.94);
    });

    test('multiple IVA rates produce separate breakdowns', () {
      final items = [
        const InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25.00,
          ivaType: IvaType.general, // 21%
        ),
        const InvoiceLineItem(
          description: 'Bread',
          quantity: 2,
          unitPrice: 1.50,
          ivaType: IvaType.superreducido, // 4%
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 2);
      expect(result.totalAmount, 28.00); // 25 + 3

      // Find each breakdown
      final general = result.breakdowns.firstWhere(
        (b) => b.ivaType == IvaType.general,
      );
      final superred = result.breakdowns.firstWhere(
        (b) => b.ivaType == IvaType.superreducido,
      );

      expect(general.baseImponible, 20.66);
      expect(general.cuotaIva, 4.34);
      expect(superred.baseImponible, 2.88); // 3.00 / 1.04
      expect(superred.cuotaIva, 0.12);
    });

    test('exento IVA has zero tax', () {
      final items = [
        const InvoiceLineItem(
          description: 'Exempt item',
          quantity: 1,
          unitPrice: 100.00,
          ivaType: IvaType.exento,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].baseImponible, 100.00);
      expect(result.breakdowns[0].cuotaIva, 0.00);
      expect(result.totalTax, 0.00);
    });

    test('quantity multiplies correctly', () {
      // 3 x €10.00 at 10% = €30.00 total
      final items = [
        const InvoiceLineItem(
          description: 'Coffee',
          quantity: 3,
          unitPrice: 10.00,
          ivaType: IvaType.reducido,
        ),
      ];

      final result = calculator.calculate(items);

      // base = 30 / 1.10 = 27.27, cuota = 2.73
      expect(result.breakdowns[0].baseImponible, 27.27);
      expect(result.breakdowns[0].cuotaIva, 2.73);
      expect(result.totalAmount, 30.00);
    });

    test('empty items returns empty breakdowns', () {
      final result = calculator.calculate([]);

      expect(result.breakdowns, isEmpty);
      expect(result.totalAmount, 0.0);
      expect(result.totalTax, 0.0);
    });

    test('base + cuota always equals group total (no rounding drift)', () {
      // Edge case: amounts that could cause rounding issues
      final items = [
        const InvoiceLineItem(
          description: 'Item',
          quantity: 7,
          unitPrice: 3.33,
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);
      final b = result.breakdowns[0];

      // base + cuota must equal the group total exactly
      final groupTotal = 7 * 3.33;
      expect(b.baseImponible + b.cuotaIva, groupTotal);
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd core/mollar_invoice_domain && dart test test/services/tax_breakdown_calculator_test.dart`
Expected: FAIL — `TaxBreakdownCalculator` not found.

- [ ] **Step 3: Implement `TaxBreakdownCalculator`**

```dart
// core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart

import 'dart:math';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/tax_breakdown.dart';

/// Result of a tax breakdown calculation.
class TaxBreakdownResult {
  const TaxBreakdownResult({
    required this.breakdowns,
    required this.totalAmount,
    required this.totalTax,
  });

  final List<TaxBreakdown> breakdowns;
  final double totalAmount;
  final double totalTax;
}

/// Pure domain service that computes the Verifactu desglose from line items.
///
/// Groups line items by IVA rate, then extracts the net base and tax amount
/// from each group's tax-inclusive total. Uses banker's rounding per group.
class TaxBreakdownCalculator {
  const TaxBreakdownCalculator();

  /// Computes tax breakdowns from [lineItems].
  ///
  /// Prices are tax-inclusive (PVP). The desglose extracts net amounts.
  TaxBreakdownResult calculate(List<InvoiceLineItem> lineItems) {
    if (lineItems.isEmpty) {
      return const TaxBreakdownResult(
        breakdowns: [],
        totalAmount: 0,
        totalTax: 0,
      );
    }

    // Group by IVA type.
    final groups = <IvaType, double>{};
    for (final item in lineItems) {
      final lineTotal = item.unitPrice * item.quantity;
      groups.update(
        item.ivaType,
        (existing) => existing + lineTotal,
        ifAbsent: () => lineTotal,
      );
    }

    final breakdowns = <TaxBreakdown>[];
    var totalTax = 0.0;
    var totalAmount = 0.0;

    for (final entry in groups.entries) {
      final ivaType = entry.key;
      final groupTotal = entry.value;
      final rate = ivaType.rate;

      final double baseImponible;
      final double cuotaIva;

      if (rate == 0) {
        baseImponible = _bankersRound(groupTotal, 2);
        cuotaIva = 0.0;
      } else {
        baseImponible = _bankersRound(groupTotal / (1 + rate / 100), 2);
        cuotaIva = _bankersRound(groupTotal - baseImponible, 2);
      }

      breakdowns.add(TaxBreakdown(
        ivaType: ivaType,
        tipoImpositivo: rate,
        baseImponible: baseImponible,
        cuotaIva: cuotaIva,
      ));

      totalTax += cuotaIva;
      totalAmount += groupTotal;
    }

    return TaxBreakdownResult(
      breakdowns: breakdowns,
      totalAmount: totalAmount,
      totalTax: totalTax,
    );
  }

  /// Banker's rounding (round half to even) to [decimals] places.
  static double _bankersRound(double value, int decimals) {
    final factor = pow(10, decimals) as int;
    final shifted = value * factor;
    final truncated = shifted.truncateToDouble();
    final remainder = (shifted - truncated).abs();

    // Use tolerance for floating-point comparison
    if ((remainder - 0.5).abs() < 1e-10) {
      // Round to even
      if (truncated.toInt().isEven) {
        return truncated / factor;
      } else {
        return (truncated + (shifted >= 0 ? 1 : -1)) / factor;
      }
    }
    return shifted.roundToDouble() / factor;
  }
}
```

- [ ] **Step 4: Export from barrel**

In `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`, add:

```dart
export 'src/services/tax_breakdown_calculator.dart';
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd core/mollar_invoice_domain && dart test test/services/tax_breakdown_calculator_test.dart -r expanded`
Expected: All 7 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart core/mollar_invoice_domain/test/services/tax_breakdown_calculator_test.dart core/mollar_invoice_domain/lib/mollar_invoice_domain.dart
git commit -m "feat(invoice-domain): add TaxBreakdownCalculator with banker's rounding and tests"
```

---

## Task 5: Update `IssueInvoiceUseCase` with domain validation

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart`
- Modify: `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`
- Create: `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart`

- [ ] **Step 1: Write the failing tests**

```dart
// core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

// Needed for mocktail to match on these types
class FakeInvoiceLineItem extends Fake implements InvoiceLineItem {}

class FakeTaxBreakdown extends Fake implements TaxBreakdown {}

void main() {
  late IssueInvoiceUseCase useCase;
  late MockInvoiceRepository mockInvoiceRepo;
  late MockBusinessConfigRepository mockConfigRepo;

  setUpAll(() {
    registerFallbackValue(FakeInvoiceLineItem());
    registerFallbackValue(FakeTaxBreakdown());
    registerFallbackValue(InvoiceType.f2);
  });

  setUp(() {
    mockInvoiceRepo = MockInvoiceRepository();
    mockConfigRepo = MockBusinessConfigRepository();
    useCase = IssueInvoiceUseCase(
      invoiceRepository: mockInvoiceRepo,
      businessConfigRepository: mockConfigRepo,
    );
  });

  final sampleLineItems = [
    const InvoiceLineItem(
      description: 'Haircut',
      quantity: 1,
      unitPrice: 25.00,
      ivaType: IvaType.general,
    ),
  ];

  test('should reject F2 invoice when total > 3000€', () async {
    final expensiveItems = [
      const InvoiceLineItem(
        description: 'Expensive service',
        quantity: 1,
        unitPrice: 3500.00,
        ivaType: IvaType.general,
      ),
    ];

    final result = await useCase(IssueInvoiceParams(
      lineItems: expensiveItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should have returned failure'),
    );
  });

  test('should reject F1 invoice without clientId', () async {
    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f1,
      clientId: null,
    ));

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should have returned failure'),
    );
  });

  test('should issue F2 invoice successfully', () async {
    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => Right(_sampleConfig()),
    );

    final invoice = _sampleInvoice();
    when(() => mockInvoiceRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: any(named: 'invoiceType'),
          clientId: any(named: 'clientId'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
        )).thenAnswer((_) async => Right(invoice));

    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isRight(), true);
  });

  test('should read seriesPrefix from BusinessConfig', () async {
    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => Right(_sampleConfig()),
    );

    final invoice = _sampleInvoice();
    when(() => mockInvoiceRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: any(named: 'invoiceType'),
          clientId: any(named: 'clientId'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
        )).thenAnswer((_) async => Right(invoice));

    await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f2,
    ));

    verify(() => mockInvoiceRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: InvoiceType.f2,
          clientId: null,
          seriesPrefix: 'A',
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
        )).called(1);
  });

  test('should fail if BusinessConfig not configured', () async {
    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => const Right(null),
    );

    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isLeft(), true);
  });
}

// Helper to avoid importing business_config into this test file
// In reality, the mock returns a BusinessConfig with seriesPrefix 'A'
BusinessConfig _sampleConfig() => const BusinessConfig(
      nif: SpanishTaxId('12345678Z'),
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

Invoice _sampleInvoice() => Invoice(
      id: 'test-id',
      seriesPrefix: 'A',
      sequentialNumber: 1,
      invoiceType: InvoiceType.f2,
      lineItems: const [
        InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25.00,
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: const [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21.0,
          baseImponible: 20.66,
          cuotaIva: 4.34,
        ),
      ],
      totalAmount: 25.00,
      totalTax: 4.34,
      issuedAt: DateTime(2026, 3, 24),
      generatedAt: DateTime(2026, 3, 24),
      status: InvoiceStatus.issued,
    );
```

Note: this test imports `BusinessConfig` and `BusinessConfigRepository` — ensure `mollar_business_domain` is a **regular dependency** (not dev_dependency) of `mollar_invoice_domain`, since `IssueInvoiceUseCase` imports it at runtime. Add it to `pubspec.yaml`:

```yaml
dependencies:
  mollar_business_domain:
    path: ../mollar_business_domain
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd core/mollar_invoice_domain && dart test test/usecases/issue_invoice_use_case_test.dart`
Expected: FAIL — constructor mismatch / missing params.

- [ ] **Step 3: Update `InvoiceRepository` interface**

Replace `issueInvoice` method in `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart` (line 11-13):

```dart
  /// Creates and persists a new invoice with all computed data.
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
    required InvoiceType invoiceType,
    required String? clientId,
    required String seriesPrefix,
    required List<TaxBreakdown> taxBreakdowns,
    required double totalAmount,
    required double totalTax,
  });
```

Add the necessary import at top:

```dart
import 'package:mollar_invoice_domain/src/entities/tax_breakdown.dart';
```

- [ ] **Step 4: Update `IssueInvoiceUseCase`**

Replace the full file `core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';
import 'package:mollar_invoice_domain/src/services/tax_breakdown_calculator.dart';

/// Issues (creates) a new Verifactu-compliant invoice.
///
/// Validates domain rules:
/// - F2 invoices cannot exceed 3,000€.
/// - F1 invoices require a clientId.
/// - BusinessConfig must be configured (provides seriesPrefix).
///
/// Computes the tax breakdown before delegating to the repository.
class IssueInvoiceUseCase extends UseCase<Invoice, IssueInvoiceParams> {
  IssueInvoiceUseCase({
    required InvoiceRepository invoiceRepository,
    required BusinessConfigRepository businessConfigRepository,
    TaxBreakdownCalculator calculator = const TaxBreakdownCalculator(),
  })  : _invoiceRepository = invoiceRepository,
        _configRepository = businessConfigRepository,
        _calculator = calculator;

  final InvoiceRepository _invoiceRepository;
  final BusinessConfigRepository _configRepository;
  final TaxBreakdownCalculator _calculator;

  static const double _f2MaxAmount = 3000.0;

  @override
  Future<Either<Failure, Invoice>> call(IssueInvoiceParams params) async {
    // Compute tax breakdown first (needed for total validation).
    final taxResult = _calculator.calculate(params.lineItems);

    // Domain rule: F2 cannot exceed 3,000€.
    if (params.invoiceType == InvoiceType.f2 &&
        taxResult.totalAmount > _f2MaxAmount) {
      return const Left(ValidationFailure(
        'F2 invoices cannot exceed €3,000. Use F1 (factura completa) instead.',
      ));
    }

    // Domain rule: F1 requires client.
    if (params.invoiceType == InvoiceType.f1 && params.clientId == null) {
      return const Left(ValidationFailure(
        'F1 invoices require a client. Please select or create a client.',
      ));
    }

    // Read business config for series prefix.
    final configResult = await _configRepository.getConfig();
    return configResult.fold(
      Left.new,
      (config) async {
        if (config == null) {
          return const Left(ValidationFailure(
            'Business configuration required. Complete setup in Settings.',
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
        );
      },
    );
  }
}

/// Parameters for issuing a new invoice.
class IssueInvoiceParams {
  const IssueInvoiceParams({
    required this.lineItems,
    required this.invoiceType,
    this.clientId,
  });

  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;
  final String? clientId;
}
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd core/mollar_invoice_domain && dart test test/usecases/issue_invoice_use_case_test.dart -r expanded`
Expected: All 5 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart core/mollar_invoice_domain/pubspec.yaml
git commit -m "feat(invoice-domain): update IssueInvoiceUseCase with F1/F2 validation, tax breakdown, and BusinessConfig lookup"
```

---

## Task 6: Update Drift tables (no migration)

**Files:**
- Modify: `features/feature_invoice/lib/src/data/tables/invoice_tables.dart`
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_database.dart`

- [ ] **Step 1: Update `invoice_tables.dart`**

Replace the full file:

```dart
import 'package:drift/drift.dart';

/// Drift table for persisting invoices.
@DataClassName('InvoiceRecord')
class Invoices extends Table {
  TextColumn get id => text()();
  TextColumn get seriesPrefix => text()();
  IntColumn get sequentialNumber => integer()();
  TextColumn get invoiceType => text()(); // "f1" or "f2"
  TextColumn get clientId => text().nullable()();
  RealColumn get totalAmount => real()();
  RealColumn get totalTax => real()();
  DateTimeColumn get issuedAt => dateTime()();
  DateTimeColumn get generatedAt => dateTime()();
  TextColumn get status => text()(); // "issued", "paid", "annulled", "corrected"

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for persisting invoice line items.
@DataClassName('LineItemRecord')
class InvoiceLineItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get description => text()();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  TextColumn get ivaType => text()();
  TextColumn get productId => text().nullable()();
}

/// Drift table for persisting tax breakdowns per IVA rate per invoice.
@DataClassName('TaxBreakdownRecord')
class InvoiceTaxBreakdowns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get ivaType => text()();
  RealColumn get tipoImpositivo => real()();
  RealColumn get baseImponible => real()();
  RealColumn get cuotaIva => real()();
}

/// Drift table for atomic invoice counter per series prefix.
@DataClassName('InvoiceCounterRecord')
class InvoiceCounters extends Table {
  TextColumn get seriesPrefix => text()();
  IntColumn get lastNumber => integer()();

  @override
  Set<Column> get primaryKey => {seriesPrefix};
}
```

- [ ] **Step 2: Update `invoice_database.dart`**

Replace the `@DriftDatabase` annotation to include new tables:

```dart
@DriftDatabase(tables: [Invoices, InvoiceLineItems, InvoiceTaxBreakdowns, InvoiceCounters])
class InvoiceDatabase extends _$InvoiceDatabase {
  InvoiceDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
```

- [ ] **Step 3: Run build_runner**

Run: `cd features/feature_invoice && dart run build_runner build --delete-conflicting-outputs`
Expected: Regenerated `invoice_database.g.dart` and `invoice_dao.g.dart`.

- [ ] **Step 4: Verify**

Run: `cd features/feature_invoice && dart analyze`
Expected: May show errors in DAO/Repository (they still reference old schema) — that's expected, fixed in Task 7.

- [ ] **Step 5: Commit**

```bash
git add features/feature_invoice/lib/src/data/tables/invoice_tables.dart features/feature_invoice/lib/src/data/datasources/invoice_database.dart features/feature_invoice/lib/src/data/datasources/invoice_database.g.dart
git commit -m "feat(feature-invoice): update Drift tables for SP2 (tax breakdowns, counters, new invoice columns)"
```

---

## Task 7: Update `InvoiceDao` with breakdowns and counters

**Files:**
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`

- [ ] **Step 1: Update DAO annotation and insert method**

Replace the full file:

```dart
import 'package:drift/drift.dart';
import 'package:feature_invoice/src/data/tables/invoice_tables.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart'
    show InvoiceStatus;

part 'invoice_dao.g.dart';

/// Data Access Object for invoice persistence operations.
@DriftAccessor(tables: [Invoices, InvoiceLineItems, InvoiceTaxBreakdowns, InvoiceCounters])
class InvoiceDao extends DatabaseAccessor<GeneratedDatabase>
    with _$InvoiceDaoMixin {
  InvoiceDao(super.attachedDatabase);

  /// Inserts an invoice, its line items, tax breakdowns, and increments
  /// the series counter — all in a single atomic transaction.
  Future<int> insertInvoiceWithDetails({
    required InvoiceRecord invoice,
    required List<LineItemRecord> items,
    required List<TaxBreakdownRecord> breakdowns,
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

      // 2. Insert the invoice with the sequential number.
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

      // 3. Insert line items.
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

      // 4. Insert tax breakdowns.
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

      return nextNumber;
    });
  }

  /// Retrieves an invoice record by [id].
  Future<InvoiceRecord?> getInvoiceById(String id) {
    return (select(invoices)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Retrieves all line items for a given [invoiceId].
  Future<List<LineItemRecord>> getLineItemsByInvoiceId(String invoiceId) {
    return (select(invoiceLineItems)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Retrieves all tax breakdowns for a given [invoiceId].
  Future<List<TaxBreakdownRecord>> getTaxBreakdownsByInvoiceId(
    String invoiceId,
  ) {
    return (select(invoiceTaxBreakdowns)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Updates the status of an invoice by [id].
  Future<void> updateInvoiceStatus(String id, String newStatus) {
    return (update(invoices)..where((t) => t.id.equals(id)))
        .write(InvoicesCompanion(status: Value(newStatus)));
  }

  /// Fetch invoices with optional date range and status filters.
  Future<List<InvoiceRecord>> fetchInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus>? statuses,
  }) async {
    final query = select(invoices);

    if (startDate != null && endDate != null) {
      query.where(
        (invoice) => invoice.issuedAt.isBetween(
          Constant<DateTime>(startDate),
          Constant<DateTime>(endDate),
        ),
      );
    }

    if (statuses != null && statuses.isNotEmpty) {
      final statusNames = statuses.map((s) => s.name).toList();
      query.where((invoice) => invoice.status.isIn(statusNames));
    }

    query.orderBy([
      (tbl) => OrderingTerm(
        expression: tbl.issuedAt,
        mode: OrderingMode.desc,
      ),
    ]);

    return query.get();
  }
}
```

- [ ] **Step 2: Run build_runner**

Run: `cd features/feature_invoice && dart run build_runner build --delete-conflicting-outputs`
Expected: Regenerated `invoice_dao.g.dart` successfully.

- [ ] **Step 3: Verify**

Run: `cd features/feature_invoice && dart analyze`
Expected: May have errors in repository — fixed in Task 8.

- [ ] **Step 4: Commit**

```bash
git add features/feature_invoice/lib/src/data/datasources/invoice_dao.dart features/feature_invoice/lib/src/data/datasources/invoice_dao.g.dart
git commit -m "feat(feature-invoice): update InvoiceDao with breakdowns, counters, and atomic numbering"
```

---

## Task 8: Update `InvoiceRepositoryImpl`

**Files:**
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Update `issueInvoice` method**

Replace the full file:

```dart
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/tables/invoice_tables.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:uuid/uuid.dart';

/// Concrete implementation of [InvoiceRepository].
///
/// Coordinates between domain expectations and the drift DAO.
class InvoiceRepositoryImpl implements InvoiceRepository {
  InvoiceRepositoryImpl({
    required InvoiceDao invoiceDao,
    Uuid? uuid,
  })  : _invoiceDao = invoiceDao,
        _uuid = uuid ?? const Uuid();

  final InvoiceDao _invoiceDao;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
    required InvoiceType invoiceType,
    required String? clientId,
    required String seriesPrefix,
    required List<TaxBreakdown> taxBreakdowns,
    required double totalAmount,
    required double totalTax,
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
          .map(
            (item) => LineItemRecord(
              id: 0,
              invoiceId: invoiceId,
              description: item.description,
              quantity: item.quantity,
              unitPrice: item.unitPrice,
              ivaType: item.ivaType.name,
              productId: item.productId,
            ),
          )
          .toList();

      final breakdownRecords = taxBreakdowns
          .map(
            (b) => TaxBreakdownRecord(
              id: 0,
              invoiceId: invoiceId,
              ivaType: b.ivaType.name,
              tipoImpositivo: b.tipoImpositivo,
              baseImponible: b.baseImponible,
              cuotaIva: b.cuotaIva,
            ),
          )
          .toList();

      final sequentialNumber = await _invoiceDao.insertInvoiceWithDetails(
        invoice: invoiceRecord,
        items: lineItemRecords,
        breakdowns: breakdownRecords,
      );

      return Right(
        Invoice(
          id: invoiceId,
          seriesPrefix: seriesPrefix,
          sequentialNumber: sequentialNumber,
          invoiceType: invoiceType,
          clientId: clientId,
          lineItems: lineItems,
          taxBreakdowns: taxBreakdowns,
          totalAmount: totalAmount,
          totalTax: totalTax,
          issuedAt: now,
          generatedAt: now,
          status: InvoiceStatus.issued,
        ),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to issue invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Invoice>>> getInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus> statuses,
  }) async {
    try {
      final invoiceRecords = await _invoiceDao.fetchInvoices(
        startDate: startDate,
        endDate: endDate,
        statuses: statuses.isNotEmpty ? statuses : null,
      );

      final domainInvoices = <Invoice>[];

      for (final record in invoiceRecords) {
        final lineItemRecords =
            await _invoiceDao.getLineItemsByInvoiceId(record.id);
        final breakdownRecords =
            await _invoiceDao.getTaxBreakdownsByInvoiceId(record.id);

        domainInvoices.add(_toDomain(record, lineItemRecords, breakdownRecords));
      }

      return Right(domainInvoices);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to fetch invoices: $e'));
    }
  }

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

      return Right(_toDomain(record, lineItemRecords, breakdownRecords));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> voidInvoice(String invoiceId) async {
    try {
      await _invoiceDao.updateInvoiceStatus(
        invoiceId,
        InvoiceStatus.annulled.name,
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to void invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId) async {
    try {
      // Placeholder: integrate with pdf generation service later
      return const Right('Invoice exported successfully');
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to export invoice: $e'));
    }
  }

  Invoice _toDomain(
    InvoiceRecord record,
    List<LineItemRecord> lineItemRecords,
    List<TaxBreakdownRecord> breakdownRecords,
  ) {
    final lineItems = lineItemRecords
        .map(
          (item) => InvoiceLineItem(
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            ivaType: IvaType.values.byName(item.ivaType),
            productId: item.productId,
          ),
        )
        .toList();

    final taxBreakdowns = breakdownRecords
        .map(
          (b) => TaxBreakdown(
            ivaType: IvaType.values.byName(b.ivaType),
            tipoImpositivo: b.tipoImpositivo,
            baseImponible: b.baseImponible,
            cuotaIva: b.cuotaIva,
          ),
        )
        .toList();

    return Invoice(
      id: record.id,
      seriesPrefix: record.seriesPrefix,
      sequentialNumber: record.sequentialNumber,
      invoiceType: InvoiceType.values.byName(record.invoiceType),
      clientId: record.clientId,
      lineItems: lineItems,
      taxBreakdowns: taxBreakdowns,
      totalAmount: record.totalAmount,
      totalTax: record.totalTax,
      issuedAt: record.issuedAt,
      generatedAt: record.generatedAt,
      status: InvoiceStatus.values.byName(record.status),
    );
  }
}
```

- [ ] **Step 2: Verify**

Run: `cd features/feature_invoice && dart analyze`
Expected: No issues (or only downstream BLoC/page issues fixed in later tasks).

- [ ] **Step 3: Commit**

```bash
git add features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart
git commit -m "feat(feature-invoice): update InvoiceRepositoryImpl for SP2 (breakdowns, numbering, new fields)"
```

---

## Task 9: Update `AppDatabase` and DI wiring

**Files:**
- Modify: `app/lib/src/database/app_database.dart`
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`
- Modify: `features/feature_invoice/lib/feature_invoice.dart`
- Modify: `features/feature_pos/lib/src/di/pos_injection.dart`

- [ ] **Step 1: Update `AppDatabase` with new tables**

In `app/lib/src/database/app_database.dart`:

Add the new table instances after the existing invoice tables (line 37):

```dart
  // --- Invoice tables ---
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $InvoiceLineItemsTable invoiceLineItems =
      $InvoiceLineItemsTable(this);
  late final $InvoiceTaxBreakdownsTable invoiceTaxBreakdowns =
      $InvoiceTaxBreakdownsTable(this);
  late final $InvoiceCountersTable invoiceCounters =
      $InvoiceCountersTable(this);
```

Add new tables to `allSchemaEntities` list:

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
        businessConfigs,
      ];
```

Reset schema version to 1 and remove migration strategy (or simplify to `createAll`):

```dart
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) => migrator.createAll(),
      );
```

- [ ] **Step 2: Update invoice DI to inject `BusinessConfigRepository`**

In `features/feature_invoice/lib/src/di/invoice_injection.dart`, update the `IssueInvoiceUseCase` registration:

```dart
    ..registerLazySingleton(() => IssueInvoiceUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
        ))
```

This requires `BusinessConfigRepository` to be already registered (it is, via `registerSettingsFeature`). Ensure settings is registered before invoice in `injection.dart` — check and reorder if needed.

- [ ] **Step 3: Update POS DI — CartBloc now needs `InvoiceType` awareness**

No changes needed to `pos_injection.dart` — CartBloc still only depends on `IssueInvoiceUseCase`. The use case signature changed but DI resolves it automatically since it's registered as `IssueInvoiceUseCase`.

- [ ] **Step 4: Export new tables from barrel**

In `features/feature_invoice/lib/feature_invoice.dart`, the tables barrel already exports `invoice_tables.dart` which now contains the new table classes. Verify it already has:

```dart
export 'src/data/tables/invoice_tables.dart';
```

If not, add it.

- [ ] **Step 5: Verify full project compiles**

Run: `melos run analyze`
Expected: May still have errors in BLoC/Page files that reference old Invoice constructor — fixed in Tasks 10-12.

- [ ] **Step 6: Commit**

```bash
git add app/lib/src/database/app_database.dart features/feature_invoice/lib/src/di/invoice_injection.dart features/feature_invoice/lib/feature_invoice.dart
git commit -m "feat(app): wire new Drift tables and update DI for SP2"
```

---

## Task 10: Add `/clients/select` picker route to `feature_client`

**Files:**
- Create: `features/feature_client/lib/src/presentation/pages/client_picker_page.dart`
- Create: `features/feature_client/lib/src/routes/client_routes.dart`
- Modify: `features/feature_client/lib/feature_client.dart`
- Modify: `app/lib/src/router/app_router.dart`

- [ ] **Step 1: Create `ClientPickerPage`**

A variant of ClientListPage that pops with a `Client` on tap instead of showing edit/delete actions.

```dart
// features/feature_client/lib/src/presentation/pages/client_picker_page.dart

import 'dart:async';

import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:feature_client/src/presentation/bloc/client_state.dart';
import 'package:feature_client/src/presentation/widgets/client_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

/// Client picker page — tap a client to select and return it.
///
/// Used by the POS checkout flow when an F1 invoice is needed.
/// Returns [Client] via `context.pop(client)`.
class ClientPickerPage extends StatefulWidget {
  const ClientPickerPage({super.key});

  @override
  State<ClientPickerPage> createState() => _ClientPickerPageState();
}

class _ClientPickerPageState extends State<ClientPickerPage> {
  late final TextEditingController _searchCtrl;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ClientBloc>().add(ClientsSearchRequested(query: query));
    });
  }

  void _showCreateClientDialog() {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<ClientBloc>(),
          child: const ClientFormDialog(client: null),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar cliente'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Buscar clientes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ClientBloc, ClientState>(
              builder: (context, state) {
                return switch (state) {
                  ClientInitial() || ClientLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ClientError(:final message) => Center(
                      child: Text(message),
                    ),
                  ClientSuccess(:final clients) => clients.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Sin clientes.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _showCreateClientDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Nuevo cliente'),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                          itemCount: clients.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final client = clients[index];
                            return ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.person),
                              ),
                              title: Text(client.name),
                              subtitle: Text(client.nif.value),
                              onTap: () => context.pop(client),
                            );
                          },
                        ),
                };
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateClientDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo cliente'),
      ),
    );
  }
}
```

- [ ] **Step 2: Create `ClientRoutes`**

```dart
// features/feature_client/lib/src/routes/client_routes.dart

/// Route constants for the client feature.
abstract final class ClientRoutes {
  static const String selectPath = '/clients/select';
  static const String selectName = 'client_select';
}
```

- [ ] **Step 3: Update barrel exports**

In `features/feature_client/lib/feature_client.dart`, add:

```dart
export 'src/presentation/pages/client_picker_page.dart';
export 'src/routes/client_routes.dart';
```

- [ ] **Step 4: Wire route in `app_router.dart`**

In `app/lib/src/router/app_router.dart`, add the client picker route after the settings route block (before the closing `]` of `routes:`):

```dart
        // --- Feature: Client (picker for F1 invoices) ---
        GoRoute(
          path: ClientRoutes.selectPath,
          name: ClientRoutes.selectName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => GetIt.instance<ClientBloc>()
                ..add(const ClientsLoadRequested()),
              child: const ClientPickerPage(),
            );
          },
        ),
```

Add the necessary imports at the top of `app_router.dart`:

```dart
import 'package:mollar_client_domain/mollar_client_domain.dart';
```

(The `ClientRoutes`, `ClientPickerPage`, `ClientBloc`, and `ClientsLoadRequested` are already exported from `feature_client`.)

- [ ] **Step 5: Verify**

Run: `cd app && dart analyze`
Expected: No issues related to client picker.

- [ ] **Step 6: Commit**

```bash
git add features/feature_client/lib/src/presentation/pages/client_picker_page.dart features/feature_client/lib/src/routes/client_routes.dart features/feature_client/lib/feature_client.dart app/lib/src/router/app_router.dart
git commit -m "feat(feature-client): add /clients/select picker route for F1 invoice checkout"
```

---

## Task 11: Update CartBloc checkout flow for F1/F2

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_event.dart`
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_state.dart`
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`

- [ ] **Step 1: Add new events**

In `features/feature_pos/lib/src/presentation/bloc/cart_event.dart`, add these new event constructors inside the `CartEvent` sealed class (before the closing `}`):

```dart
  /// User requests F1 (factura completa) — triggers client picker navigation.
  const factory CartEvent.facturaCompletaPressed() = CartFacturaCompletaPressed;

  /// Client selected from picker — proceed with F1 checkout.
  const factory CartEvent.clientSelected({
    required String clientId,
  }) = CartClientSelected;

  /// User cancelled client picker — return to cart.
  const factory CartEvent.clientSelectionCancelled() =
      CartClientSelectionCancelled;
```

- [ ] **Step 2: Update state for navigation**

In `features/feature_pos/lib/src/presentation/bloc/cart_state.dart`, add a field to signal navigation to client picker:

```dart
    /// When true, the UI should navigate to the client picker.
    @Default(false) bool navigateToClientPicker,

    /// When true, checkout was blocked because F1 is required (> 3,000€).
    @Default(false) bool f1Required,
```

Add these after the `checkoutInvoiceId` field (line 21).

- [ ] **Step 3: Run build_runner for freezed**

Run: `cd features/feature_pos && dart run build_runner build --delete-conflicting-outputs`
Expected: Regenerated freezed files.

- [ ] **Step 4: Update CartBloc event handlers**

In `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`:

Register the new event handlers in the constructor (after `on<CartOrderDeleted>` line 19):

```dart
    on<CartFacturaCompletaPressed>(_onFacturaCompleta);
    on<CartClientSelected>(_onClientSelected);
    on<CartClientSelectionCancelled>(_onClientSelectionCancelled);
```

Add the three new handler methods:

```dart
  void _onFacturaCompleta(
    CartFacturaCompletaPressed event,
    Emitter<CartState> emit,
  ) {
    if (state.isEmpty) return;
    emit(state.copyWith(
      navigateToClientPicker: true,
      f1Required: false,
      checkoutError: null,
    ));
  }

  Future<void> _onClientSelected(
    CartClientSelected event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(
      navigateToClientPicker: false,
      isProcessing: true,
      checkoutError: null,
    ));

    await _checkout(emit, InvoiceType.f1, event.clientId);
  }

  void _onClientSelectionCancelled(
    CartClientSelectionCancelled event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(
      navigateToClientPicker: false,
      checkoutError: state.f1Required
          ? 'Total exceeds €3,000. A client is required for F1 invoice.'
          : null,
    ));
  }
```

Update the existing `_onCheckout` method to handle the F1/F2 decision:

```dart
  Future<void> _onCheckout(
    CartCheckoutPressed event,
    Emitter<CartState> emit,
  ) async {
    if (state.isEmpty) return;

    // Check if F1 is required (total > 3,000€).
    if (state.total > 3000) {
      emit(state.copyWith(
        navigateToClientPicker: true,
        f1Required: true,
        checkoutError: null,
      ));
      return;
    }

    // Default: F2 checkout.
    emit(state.copyWith(isProcessing: true, checkoutError: null));
    await _checkout(emit, InvoiceType.f2, null);
  }
```

Extract the checkout logic into a shared method:

```dart
  Future<void> _checkout(
    Emitter<CartState> emit,
    InvoiceType invoiceType,
    String? clientId,
  ) async {
    final lineItems = state.items
        .map(
          (item) => InvoiceLineItem(
            description: item.product.name,
            quantity: item.quantity,
            unitPrice: item.product.pvp,
            ivaType: item.product.ivaType,
            productId: item.product.id,
          ),
        )
        .toList();

    final result = await _issueInvoice(
      IssueInvoiceParams(
        lineItems: lineItems,
        invoiceType: invoiceType,
        clientId: clientId,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        isProcessing: false,
        checkoutError: failure.message,
      )),
      (invoice) {
        final orders = Map<int, List<CartItem>>.of(state.orders)
          ..remove(state.activeOrderId);
        final newId = state.nextOrderId;
        orders[newId] = [];
        emit(state.copyWith(
          orders: orders,
          activeOrderId: newId,
          nextOrderId: newId + 1,
          isProcessing: false,
          checkoutInvoiceId: invoice.id,
          f1Required: false,
        ));
      },
    );
  }
```

Add the import for `InvoiceType`:

```dart
import 'package:mollar_core/mollar_core.dart';
```

- [ ] **Step 5: Verify**

Run: `cd features/feature_pos && dart analyze`
Expected: No issues.

- [ ] **Step 6: Commit**

```bash
git add features/feature_pos/lib/src/presentation/bloc/
git commit -m "feat(feature-pos): update CartBloc with F1/F2 checkout flow and client picker navigation"
```

---

## Task 12: Update CartPanel UI

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/widgets/cart_panel.dart`

- [ ] **Step 1: Add "Factura completa" button and navigation listener**

In the `CartPanel` widget's `BlocConsumer`, add a listener for `navigateToClientPicker`:

Update the `listenWhen` (line 18-20):

```dart
      listenWhen: (prev, curr) =>
          (curr.checkoutInvoiceId != null &&
              prev.checkoutInvoiceId == null) ||
          (curr.navigateToClientPicker && !prev.navigateToClientPicker),
```

Update the `listener` (line 21-27) to handle both cases:

```dart
      listener: (context, state) {
        if (state.checkoutInvoiceId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invoice issued successfully!')),
          );
        }
        if (state.navigateToClientPicker) {
          _navigateToClientPicker(context);
        }
      },
```

Add the navigation helper method as a top-level function before `CartPanel`:

```dart
Future<void> _navigateToClientPicker(BuildContext context) async {
  final result = await GoRouter.of(context).push<Client>(
    ClientRoutes.selectPath,
  );
  if (!context.mounted) return;
  if (result != null) {
    context.read<CartBloc>().add(CartClientSelected(clientId: result.id));
  } else {
    context.read<CartBloc>().add(const CartClientSelectionCancelled());
  }
}
```

Add imports at the top:

```dart
import 'package:feature_client/feature_client.dart'; // ClientRoutes
import 'package:go_router/go_router.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart'; // Client
```

- [ ] **Step 2: Add "Factura completa" button to `_CartSummary`**

In the `_CartSummary` widget, add a text button before the Pay button (before line 287 `SizedBox(width: double.infinity, height: 52`):

```dart
          // Factura completa button
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: state.isProcessing
                  ? null
                  : () => context
                      .read<CartBloc>()
                      .add(const CartFacturaCompletaPressed()),
              icon: const Icon(Icons.description_outlined),
              label: const Text('Factura completa (F1)'),
            ),
          ),
          const SizedBox(height: 4),
```

- [ ] **Step 3: Add `go_router` and `mollar_client_domain` dependencies**

`feature_pos` must NOT import `feature_client` (dependency rule). The navigation uses a string literal for the route path. Only `go_router` (for navigation) and `mollar_client_domain` (for the `Client` return type) are needed. `mollar_client_domain` is a core package — importing it from a feature is allowed.

In `features/feature_pos/pubspec.yaml`, add under dependencies:

```yaml
  mollar_client_domain:
    path: ../../core/mollar_client_domain
  go_router: ^14.0.0
```

- [ ] **Step 4: Verify**

Run: `cd features/feature_pos && dart analyze`
Expected: No issues.

- [ ] **Step 5: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/cart_panel.dart features/feature_pos/pubspec.yaml
git commit -m "feat(feature-pos): add F1 factura completa button and client picker navigation"
```

---

## Task 13: Update Invoice List and Detail pages

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/pages/invoice_list_page.dart`
- Modify: `features/feature_invoice/lib/src/presentation/pages/invoice_detail_page.dart`

- [ ] **Step 1: Update `InvoiceListPage`**

In `invoice_list_page.dart`, find where invoices are displayed in list tiles. Update to show `displayNumber` and invoice type badge. The exact locations depend on the list tile builder — look for where `invoice.id` is used for display and replace with `invoice.displayNumber`. Add a type badge chip.

Wherever invoices are rendered as list items, update to show:

```dart
ListTile(
  leading: CircleAvatar(
    backgroundColor: invoice.invoiceType == InvoiceType.f1
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary,
    child: Text(
      invoice.invoiceType == InvoiceType.f1 ? 'F1' : 'F2',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  ),
  title: Text(invoice.displayNumber),
  subtitle: Text(_formatDate(invoice.issuedAt)),
  trailing: Text(
    '€${invoice.totalAmount.toStringAsFixed(2)}',
    style: theme.textTheme.titleMedium,
  ),
  ...
)
```

- [ ] **Step 2: Update `InvoiceDetailPage` `_DetailBody`**

Replace the header section in `_DetailBody` (lines 82-89) to show the new fields:

```dart
          // Header
          Row(
            children: [
              Chip(
                label: Text(
                  invoice.invoiceType == InvoiceType.f1 ? 'F1 — Completa' : 'F2 — Simplificada',
                ),
              ),
              const Spacer(),
              Chip(
                label: Text(invoice.status.name.toUpperCase()),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            invoice.displayNumber,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text('Date: ${_formatDate(invoice.issuedAt)}'),
```

After the line items section and before the total, add the tax breakdown table:

```dart
          const SizedBox(height: 16),
          Text('Tax Breakdown', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
            },
            children: [
              const TableRow(
                children: [
                  Text('IVA', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Base', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Tax', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Rate', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              ...invoice.taxBreakdowns.map(
                (b) => TableRow(
                  children: [
                    Text(b.ivaType.name),
                    Text('€${b.baseImponible.toStringAsFixed(2)}'),
                    Text('€${b.cuotaIva.toStringAsFixed(2)}'),
                    Text('${b.tipoImpositivo.toStringAsFixed(0)}%'),
                  ],
                ),
              ),
            ],
          ),
```

Update the total section to show base + tax + total:

```dart
          const Divider(),
          const SizedBox(height: 8),
          _SummaryRow(label: 'Base', value: '€${(invoice.totalAmount - invoice.totalTax).toStringAsFixed(2)}'),
          _SummaryRow(label: 'IVA', value: '€${invoice.totalTax.toStringAsFixed(2)}'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '€${invoice.totalAmount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
```

Add a `_SummaryRow` helper widget if not already present:

```dart
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value)],
      ),
    );
  }
}
```

Update references from `InvoiceStatus.cancelled` to `InvoiceStatus.annulled` (line 124):

```dart
          if (invoice.status != InvoiceStatus.annulled) ...[
```

- [ ] **Step 3: Verify**

Run: `cd features/feature_invoice && dart analyze`
Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/pages/invoice_list_page.dart features/feature_invoice/lib/src/presentation/pages/invoice_detail_page.dart
git commit -m "feat(feature-invoice): update invoice list and detail pages with SP2 fields (display number, type badge, tax breakdown)"
```

---

## Task 14: Fix remaining compilation errors and update existing tests

**Files:**
- Various files that reference old `Invoice` constructor or `InvoiceStatus.draft`/`cancelled`

- [ ] **Step 1: Search for all `InvoiceStatus.draft` references**

Run: `grep -r "InvoiceStatus.draft" --include="*.dart" .`

Update all references — `draft` no longer exists. Most likely in tests and BLoCs. Remove or replace with `InvoiceStatus.issued`.

- [ ] **Step 2: Search for all `InvoiceStatus.cancelled` references**

Run: `grep -r "InvoiceStatus.cancelled" --include="*.dart" .`

Replace with `InvoiceStatus.annulled`.

- [ ] **Step 3: Fix existing test files that create `Invoice` instances**

The `Invoice` constructor now requires additional fields. Update all test files that construct `Invoice` objects to include the new required fields:

```dart
Invoice(
  id: 'test-id',
  seriesPrefix: 'A',
  sequentialNumber: 1,
  invoiceType: InvoiceType.f2,
  lineItems: [],
  taxBreakdowns: [],
  totalAmount: 0.0,
  totalTax: 0.0,
  issuedAt: DateTime(2026, 1, 1),
  generatedAt: DateTime(2026, 1, 1),
  status: InvoiceStatus.issued,
)
```

- [ ] **Step 4: Fix BLoC files that reference old Invoice fields**

Update `InvoiceDetailBloc` and `InvoiceListBloc` if they reference `invoice.totalAmount` as a computed getter — it's now a stored field, so the usage should still work. Check for any `InvoiceStatus.cancelled` usage in the void logic.

- [ ] **Step 5: Run full test suite**

Run: `melos run test`
Expected: All tests pass.

- [ ] **Step 6: Run full analysis**

Run: `melos run analyze`
Expected: No issues found.

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "fix: update all references to new Invoice entity and InvoiceStatus values"
```

---

## Task 15: Final integration verification

- [ ] **Step 1: Run full analysis**

Run: `melos run analyze`
Expected: No issues found.

- [ ] **Step 2: Run full test suite**

Run: `melos run test`
Expected: All tests pass.

- [ ] **Step 3: Run build_runner across all packages**

Run: `melos run generate`
Expected: All codegen completes successfully.

- [ ] **Step 4: Format all code**

Run: `melos run format`
Expected: All files formatted.

- [ ] **Step 5: Manual smoke test (if emulator/device available)**

Launch the app. Verify:
1. POS page loads with cart panel showing "Pay" and "Factura completa (F1)" buttons
2. Add products, tap Pay — invoice issues as F2 with display number (e.g., `AF2-000001`)
3. Tap "Factura completa" — navigates to client picker, select client, invoice issues as F1
4. View invoice history — list shows display numbers and F1/F2 badges
5. Tap an invoice — detail page shows tax breakdown table

- [ ] **Step 6: Final commit (if any formatting/fix changes)**

```bash
git add -A
git commit -m "chore: SP2 final cleanup — formatting and codegen"
```
