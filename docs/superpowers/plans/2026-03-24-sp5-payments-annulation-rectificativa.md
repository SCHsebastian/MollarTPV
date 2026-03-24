# SP5: Payments, Annulation & Rectificativa — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add payment processing (cash/card/split), invoice annulation with AEAT-compliant hash chain, and rectificativa invoices (por sustitución/diferencias) to Mollar TPV.

**Architecture:** All changes within existing packages — `mollar_core` (enums), `mollar_invoice_domain` (entities, use cases, services), `feature_invoice` (data layer, UI), `feature_pos` (payment bottom sheet, cart integration). No new packages. TDD throughout.

**Tech Stack:** Flutter, flutter_bloc, drift, freezed, fpdart, mocktail, bloc_test

**Spec:** `docs/superpowers/specs/2026-03-24-sp5-payments-annulation-rectificativa-design.md`

---

## File Structure

### New Files
| File | Purpose |
|------|---------|
| `core/mollar_core/lib/src/enums/payment_method.dart` | `PaymentMethod { cash, card }` enum |
| `core/mollar_core/lib/src/enums/correction_method.dart` | `CorrectionMethod { sustitution, diferencias }` enum |
| `core/mollar_invoice_domain/lib/src/entities/payment_entry.dart` | `PaymentEntry` freezed value object |
| `core/mollar_invoice_domain/lib/src/usecases/process_sale_use_case.dart` | Atomic checkout: validate payments + issue invoice |
| `core/mollar_invoice_domain/lib/src/usecases/issue_rectificativa_use_case.dart` | Issue corrective invoice (R1/R5) |
| `core/mollar_invoice_domain/test/usecases/process_sale_use_case_test.dart` | Tests for payment validation + checkout |
| `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart` | Tests for rectificativa logic |
| `core/mollar_invoice_domain/test/services/invoice_hash_service_r_type_test.dart` | Tests for R1/R5 hash computation |
| `features/feature_invoice/lib/src/presentation/bloc/payment_bloc.dart` | Payment bottom sheet state management |
| `features/feature_invoice/lib/src/presentation/bloc/payment_event.dart` | Payment events |
| `features/feature_invoice/lib/src/presentation/bloc/payment_state.dart` | Payment states |
| `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart` | Adaptive payment sheet (phone/tablet/desktop) |
| `features/feature_invoice/lib/src/presentation/widgets/payment_numpad.dart` | Numpad + quick amount buttons |
| `features/feature_invoice/lib/src/presentation/pages/rectificativa_page.dart` | 3-step rectificativa wizard |
| `features/feature_invoice/lib/src/presentation/bloc/rectificativa_bloc.dart` | Rectificativa wizard state management |
| `features/feature_invoice/lib/src/presentation/bloc/rectificativa_event.dart` | Rectificativa events |
| `features/feature_invoice/lib/src/presentation/bloc/rectificativa_state.dart` | Rectificativa states |
| `features/feature_invoice/test/presentation/bloc/payment_bloc_test.dart` | Payment bloc tests |
| `features/feature_invoice/test/presentation/bloc/rectificativa_bloc_test.dart` | Rectificativa bloc tests |

### Modified Files
| File | Changes |
|------|---------|
| `core/mollar_core/lib/src/enums/invoice_type.dart` | Add `r1, r5` variants |
| `core/mollar_core/lib/mollar_core.dart` | Export new enums |
| `core/mollar_invoice_domain/lib/src/entities/invoice.dart` | Add `payments`, `rectifiedInvoiceId`, `correctionMethod` fields + `@Assert` |
| `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart` | Add R1/R5 to `buildAltaInput` switch |
| `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart` | Add `payments` param to `issueInvoice()`, add `issueRectificativa()`, update `voidInvoice()` return type |
| `core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart` | Add `recordType` field to `HashChainLink` |
| `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart` | Handle both alta and anulacion record types when recomputing hashes |
| `core/mollar_invoice_domain/lib/src/usecases/void_invoice_use_case.dart` | Full rewrite: validation, hash computation, config lookup |
| `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` | Export new files |
| `features/feature_invoice/lib/src/data/tables/invoice_tables.dart` | Add `InvoicePayments` table, columns to `Invoices`, `recordType` to `InvoiceHashes` |
| `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart` | Add payment insertion, anulación hash insert, rectificativa queries |
| `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart` | Implement payment storage, voidInvoice, issueRectificativa |
| `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_bloc.dart` | Wire rectificativa navigation event |
| `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_event.dart` | Add `navigateToRectificativa` event |
| `features/feature_invoice/lib/src/presentation/pages/invoice_detail_page.dart` | Add Void/Rectify buttons, payment info section, status badges |
| `features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart` | Status-dependent display (annulled/corrected banners) |
| `features/feature_invoice/lib/src/di/invoice_injection.dart` | Register new use cases, blocs |
| `features/feature_invoice/lib/src/routes/invoice_routes.dart` | Add rectificativa route |
| `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart` | Replace direct `IssueInvoiceUseCase` with `ProcessSaleUseCase` + payment flow |
| `features/feature_pos/lib/src/presentation/bloc/cart_event.dart` | Add `CartPaymentConfirmed` event |
| `features/feature_pos/lib/src/presentation/bloc/cart_state.dart` | Add `showPaymentSheet`, `checkoutChange` fields |
| `app/lib/src/database/app_database.dart` | Register `InvoicePayments` table, bump schema version |
| `app/lib/src/router/app_router.dart` | Add rectificativa route |

---

## Task 1: Core Enums — PaymentMethod, CorrectionMethod, InvoiceType expansion

**Files:**
- Create: `core/mollar_core/lib/src/enums/payment_method.dart`
- Create: `core/mollar_core/lib/src/enums/correction_method.dart`
- Modify: `core/mollar_core/lib/src/enums/invoice_type.dart`
- Modify: `core/mollar_core/lib/mollar_core.dart`

- [ ] **Step 1: Create PaymentMethod enum**

```dart
// core/mollar_core/lib/src/enums/payment_method.dart

/// Payment methods accepted by the POS system.
enum PaymentMethod { cash, card }
```

- [ ] **Step 2: Create CorrectionMethod enum**

```dart
// core/mollar_core/lib/src/enums/correction_method.dart

/// How a rectificativa invoice corrects the original.
///
/// - [sustitution]: Replaces the original invoice entirely.
/// - [diferencias]: Only records the adjustment (+/-).
enum CorrectionMethod { sustitution, diferencias }
```

- [ ] **Step 3: Expand InvoiceType enum**

```dart
// core/mollar_core/lib/src/enums/invoice_type.dart

/// Spanish invoice types per Verifactu regulation.
///
/// - [f1]: Factura completa — requires client data (NIF + name).
/// - [f2]: Factura simplificada (ticket) — anonymous, max 3,000€.
/// - [r1]: Factura rectificativa — corrects an F1 invoice.
/// - [r5]: Factura rectificativa simplificada — corrects an F2 invoice.
enum InvoiceType { f1, f2, r1, r5 }
```

- [ ] **Step 4: Export new enums from barrel**

Add to `core/mollar_core/lib/mollar_core.dart`:

```dart
export 'src/enums/correction_method.dart';
export 'src/enums/invoice_type.dart';
export 'src/enums/iva_type.dart';
export 'src/enums/payment_method.dart';
export 'src/failures/failure.dart';
export 'src/usecases/use_case.dart';
export 'src/value_objects/spanish_tax_id.dart';
```

- [ ] **Step 5: Fix compile errors from InvoiceType expansion**

The `buildAltaInput` switch in `invoice_hash_service.dart` will break because it's exhaustive on `InvoiceType`. Update:

```dart
// core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart
// In buildAltaInput, replace the switch:
final type = switch (invoiceType) {
  InvoiceType.f1 => 'F1',
  InvoiceType.f2 => 'F2',
  InvoiceType.r1 => 'R1',
  InvoiceType.r5 => 'R5',
};
```

Also fix `Invoice.displayNumber` getter in `invoice.dart`:

```dart
String get displayNumber {
  final type = switch (invoiceType) {
    InvoiceType.f1 => 'F1',
    InvoiceType.f2 => 'F2',
    InvoiceType.r1 => 'R1',
    InvoiceType.r5 => 'R5',
  };
  final num = sequentialNumber.toString().padLeft(6, '0');
  return '$seriesPrefix$type-$num';
}
```

- [ ] **Step 6: Run analyze to verify no compile errors**

Run: `melos run analyze`
Expected: No errors (warnings OK)

- [ ] **Step 7: Commit**

```bash
git add core/mollar_core/ core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart core/mollar_invoice_domain/lib/src/entities/invoice.dart
git commit -m "feat(sp5-1): add PaymentMethod, CorrectionMethod enums, expand InvoiceType with R1/R5"
```

---

## Task 2: Domain Model — PaymentEntry + Invoice entity changes

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/entities/payment_entry.dart`
- Modify: `core/mollar_invoice_domain/lib/src/entities/invoice.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`

- [ ] **Step 1: Create PaymentEntry value object**

```dart
// core/mollar_invoice_domain/lib/src/entities/payment_entry.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'payment_entry.freezed.dart';

/// A single payment applied to an invoice.
@freezed
abstract class PaymentEntry with _$PaymentEntry {
  const factory PaymentEntry({
    required PaymentMethod method,
    required double amount,
  }) = _PaymentEntry;
}
```

- [ ] **Step 2: Add new fields to Invoice entity**

In `invoice.dart`, add imports and modify the `Invoice` factory:

```dart
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';

@freezed
abstract class Invoice with _$Invoice {
  @Assert(
    '(invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5) '
    '? (rectifiedInvoiceId != null && correctionMethod != null) '
    ': (rectifiedInvoiceId == null && correctionMethod == null)',
    'R-type invoices require rectifiedInvoiceId and correctionMethod; '
    'F-types must not have them',
  )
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
    @Default([]) List<PaymentEntry> payments,
    String? clientId,
    String? currentHash,
    String? previousHash,
    String? rectifiedInvoiceId,
    CorrectionMethod? correctionMethod,
  }) = _Invoice;

  const Invoice._();

  String get displayNumber {
    final type = switch (invoiceType) {
      InvoiceType.f1 => 'F1',
      InvoiceType.f2 => 'F2',
      InvoiceType.r1 => 'R1',
      InvoiceType.r5 => 'R5',
    };
    final num = sequentialNumber.toString().padLeft(6, '0');
    return '$seriesPrefix$type-$num';
  }
}
```

Note: `payments` defaults to `[]` for backward compatibility with existing code that creates `Invoice` without payment data.

- [ ] **Step 3: Export PaymentEntry from barrel**

Add to `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`:

```dart
export 'src/entities/payment_entry.dart';
```

- [ ] **Step 4: Run code generation**

Run: `cd core/mollar_invoice_domain && dart run build_runner build --delete-conflicting-outputs`
Expected: Generated `payment_entry.freezed.dart` and updated `invoice.freezed.dart`

- [ ] **Step 5: Fix existing tests and code that construct Invoice**

All existing code that creates `Invoice(...)` must be updated if it doesn't compile. The new fields have defaults (`payments: @Default([])`, others nullable), so most code should compile without changes. Run:

Run: `melos run analyze`
Expected: No errors. Fix any that appear.

- [ ] **Step 6: Run existing tests**

Run: `melos run test`
Expected: All existing tests pass (new fields are optional/defaulted).

- [ ] **Step 7: Commit**

```bash
git add core/mollar_invoice_domain/
git commit -m "feat(sp5-2): add PaymentEntry value object, extend Invoice with payment and rectificativa fields"
```

---

## Task 3: Data Layer — New tables, DAO extensions, schema bump

**Files:**
- Modify: `features/feature_invoice/lib/src/data/tables/invoice_tables.dart`
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_database.dart` (if exists)
- Modify: `app/lib/src/database/app_database.dart`

- [ ] **Step 1: Add InvoicePayments table and modify Invoices + InvoiceHashes**

In `invoice_tables.dart`, add after `InvoiceCounters`:

```dart
/// Drift table for persisting payment entries per invoice.
@DataClassName('PaymentRecord')
class InvoicePayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get method => text()(); // "cash" or "card"
  RealColumn get amount => real()();
}
```

Add two columns to `Invoices` table:

```dart
TextColumn get rectifiedInvoiceId => text().nullable()();
TextColumn get correctionMethod => text().nullable()(); // "sustitution" or "diferencias"
```

Modify `InvoiceHashes` table — remove `unique()` from `invoiceId` and add `recordType`:

```dart
@DataClassName('InvoiceHashRecord')
class InvoiceHashes extends Table {
  TextColumn get invoiceId => text().references(Invoices, #id)();  // removed .unique()
  TextColumn get seriesPrefix => text()();
  IntColumn get sequenceNumber => integer()();
  TextColumn get nif => text()();
  TextColumn get generatedAtIso => text()();
  TextColumn get previousHash => text().nullable()();
  TextColumn get currentHash => text()();
  DateTimeColumn get computedAt => dateTime()();
  TextColumn get recordType => text().withDefault(const Constant('alta'))(); // "alta" or "anulacion"

  @override
  Set<Column> get primaryKey => {seriesPrefix, sequenceNumber};
}
```

- [ ] **Step 2: Update DAO @DriftAccessor annotation**

Add `InvoicePayments` to the DAO tables list:

```dart
@DriftAccessor(
  tables: [
    Invoices,
    InvoiceLineItems,
    InvoiceTaxBreakdowns,
    InvoiceCounters,
    InvoiceHashes,
    InvoicePayments,
  ],
)
```

- [ ] **Step 3: Add DAO methods for payments**

Add to `InvoiceDao`:

```dart
/// Retrieves all payment records for a given [invoiceId].
Future<List<PaymentRecord>> getPaymentsByInvoiceId(String invoiceId) {
  return (select(invoicePayments)
        ..where((t) => t.invoiceId.equals(invoiceId)))
      .get();
}

/// Finds the rectificativa that corrects a given [invoiceId], if any.
Future<InvoiceRecord?> getRectificativaForInvoice(String invoiceId) {
  return (select(invoices)
        ..where((t) => t.rectifiedInvoiceId.equals(invoiceId)))
      .getSingleOrNull();
}
```

- [ ] **Step 4: Modify insertInvoiceWithDetails to accept payments**

Add `List<PaymentRecord> payments` parameter and insert them in the transaction. After step 5 (tax breakdowns), add:

```dart
// 6. Insert payment records.
for (final payment in payments) {
  await into(invoicePayments).insert(
    InvoicePaymentsCompanion.insert(
      invoiceId: invoice.id,
      method: payment.method,
      amount: payment.amount,
    ),
  );
}
```

Update the method signature:

```dart
Future<({int sequentialNumber, String? currentHash, String? previousHash})>
    insertInvoiceWithDetails({
  required InvoiceRecord invoice,
  required List<LineItemRecord> items,
  required List<TaxBreakdownRecord> breakdowns,
  List<PaymentRecord> payments = const [],
  HashComputer? computeHash,
  HashInsertData? hashData,
})
```

- [ ] **Step 5: Add DAO method for anulación hash record**

```dart
/// Inserts an anulación hash record and updates invoice status atomically.
Future<({String currentHash, String? previousHash})> insertAnulacionRecord({
  required String invoiceId,
  required String seriesPrefix,
  required String nif,
  required String generatedAtIso,
  required String Function(String? previousHash) computeHash,
}) {
  return transaction(() async {
    // Get next chain sequence number.
    final lastHash = await getLastHashForSeries(seriesPrefix);
    final nextSeq = (lastHash?.sequenceNumber ?? 0) + 1;
    final previousHash = lastHash?.currentHash;

    final currentHash = computeHash(previousHash);

    await into(invoiceHashes).insert(
      InvoiceHashesCompanion.insert(
        invoiceId: invoiceId,
        seriesPrefix: seriesPrefix,
        sequenceNumber: nextSeq,
        nif: nif,
        generatedAtIso: generatedAtIso,
        previousHash: Value(previousHash),
        currentHash: currentHash,
        computedAt: DateTime.now(),
        recordType: const Value('anulacion'),
      ),
    );

    await updateInvoiceStatus(invoiceId, 'annulled');

    return (currentHash: currentHash, previousHash: previousHash);
  });
}
```

- [ ] **Step 6: Register InvoicePayments in app database + feature database**

In `app/lib/src/database/app_database.dart`, add `InvoicePayments` to the `@DriftDatabase` tables list and bump schema version.

In `features/feature_invoice/lib/src/data/datasources/invoice_database.dart`, add `InvoicePayments` to the feature-local database tables.

No migration needed — destructive DB recreation during dev.

- [ ] **Step 7: Run code generation**

Run: `melos run generate`
Expected: DAO mixin regenerated with `InvoicePayments` accessors

- [ ] **Step 8: Run analyze**

Run: `melos run analyze`
Expected: No errors

- [ ] **Step 9: Commit**

```bash
git add features/feature_invoice/lib/src/data/ app/lib/src/database/
git commit -m "feat(sp5-3): add InvoicePayments table, anulación hash support, DAO extensions"
```

---

## Task 4: ProcessSaleUseCase — Atomic checkout with payment validation

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/usecases/process_sale_use_case.dart`
- Create: `core/mollar_invoice_domain/test/usecases/process_sale_use_case_test.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`

- [ ] **Step 1: Write failing tests for ProcessSaleUseCase**

```dart
// core/mollar_invoice_domain/test/usecases/process_sale_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockIssueInvoiceUseCase extends Mock implements IssueInvoiceUseCase {}

void main() {
  late ProcessSaleUseCase sut;
  late MockIssueInvoiceUseCase mockIssueInvoice;

  setUp(() {
    mockIssueInvoice = MockIssueInvoiceUseCase();
    sut = ProcessSaleUseCase(issueInvoice: mockIssueInvoice);
  });

  setUpAll(() {
    registerFallbackValue(IssueInvoiceParams(
      lineItems: const [],
      invoiceType: InvoiceType.f2,
    ));
  });

  final testLineItems = [
    const InvoiceLineItem(
      description: 'Corte',
      quantity: 1,
      unitPrice: 15.0,
      ivaType: IvaType.general,
    ),
  ];

  group('payment validation', () {
    test('returns InsufficientPayment when payments do not cover total', () async {
      final result = await sut(ProcessSaleParams(
        lineItems: testLineItems,
        invoiceType: InvoiceType.f2,
        payments: [const PaymentEntry(method: PaymentMethod.cash, amount: 5.0)],
      ));

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('computes correct change for cash overpayment', () async {
      final testInvoice = Invoice(
        id: '1', seriesPrefix: 'A', sequentialNumber: 1,
        invoiceType: InvoiceType.f2, lineItems: testLineItems,
        taxBreakdowns: const [], totalAmount: 18.15, totalTax: 3.15,
        issuedAt: DateTime(2027), generatedAt: DateTime(2027),
        status: InvoiceStatus.paid,
      );

      when(() => mockIssueInvoice(any()))
          .thenAnswer((_) async => Right(testInvoice));

      final result = await sut(ProcessSaleParams(
        lineItems: testLineItems,
        invoiceType: InvoiceType.f2,
        payments: [const PaymentEntry(method: PaymentMethod.cash, amount: 20.0)],
      ));

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected success'),
        (sale) => expect(sale.change, closeTo(1.85, 0.01)),
      );
    });

    test('returns error when card total exceeds invoice total', () async {
      final result = await sut(ProcessSaleParams(
        lineItems: testLineItems,
        invoiceType: InvoiceType.f2,
        payments: [const PaymentEntry(method: PaymentMethod.card, amount: 100.0)],
      ));

      // Card cannot produce change — card total must not exceed invoice total.
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('Card')),
        (_) => fail('Expected failure'),
      );
    });

    test('handles split payment: cash + card covering total', () async {
      final testInvoice = Invoice(
        id: '1', seriesPrefix: 'A', sequentialNumber: 1,
        invoiceType: InvoiceType.f2, lineItems: testLineItems,
        taxBreakdowns: const [], totalAmount: 18.15, totalTax: 3.15,
        issuedAt: DateTime(2027), generatedAt: DateTime(2027),
        status: InvoiceStatus.paid,
      );

      when(() => mockIssueInvoice(any()))
          .thenAnswer((_) async => Right(testInvoice));

      final result = await sut(ProcessSaleParams(
        lineItems: testLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          const PaymentEntry(method: PaymentMethod.cash, amount: 10.0),
          const PaymentEntry(method: PaymentMethod.card, amount: 8.15),
        ],
      ));

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected success'),
        (sale) => expect(sale.change, closeTo(0.0, 0.01)),
      );
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd core/mollar_invoice_domain && dart test test/usecases/process_sale_use_case_test.dart`
Expected: FAIL — `ProcessSaleUseCase` not defined

- [ ] **Step 3: Implement ProcessSaleUseCase**

```dart
// core/mollar_invoice_domain/lib/src/usecases/process_sale_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';
import 'package:mollar_invoice_domain/src/services/tax_breakdown_calculator.dart';
import 'package:mollar_invoice_domain/src/usecases/issue_invoice_use_case.dart';

/// Atomic checkout: validates payments, computes change, issues invoice as paid.
class ProcessSaleUseCase extends UseCase<SaleResult, ProcessSaleParams> {
  ProcessSaleUseCase({
    required IssueInvoiceUseCase issueInvoice,
    TaxBreakdownCalculator calculator = const TaxBreakdownCalculator(),
  })  : _issueInvoice = issueInvoice,
        _calculator = calculator;

  final IssueInvoiceUseCase _issueInvoice;
  final TaxBreakdownCalculator _calculator;

  @override
  Future<Either<Failure, SaleResult>> call(ProcessSaleParams params) async {
    // 1. Compute total to validate payments against.
    final taxResult = _calculator.calculate(params.lineItems);
    final total = taxResult.totalAmount;

    // 2. Validate payments cover total.
    final paymentSum = params.payments.fold<double>(
      0.0,
      (sum, p) => sum + p.amount,
    );
    if (paymentSum < total) {
      return Left(ValidationFailure(
        'Insufficient payment: ${paymentSum.toStringAsFixed(2)}€ '
        'does not cover ${total.toStringAsFixed(2)}€.',
      ));
    }

    // 3. Validate card cannot produce change.
    final cashTotal = params.payments
        .where((p) => p.method == PaymentMethod.cash)
        .fold<double>(0.0, (sum, p) => sum + p.amount);
    final cardTotal = params.payments
        .where((p) => p.method == PaymentMethod.card)
        .fold<double>(0.0, (sum, p) => sum + p.amount);

    if (cardTotal > total) {
      return Left(ValidationFailure(
        'Card payment (${cardTotal.toStringAsFixed(2)}€) cannot exceed '
        'total (${total.toStringAsFixed(2)}€). Card does not produce change.',
      ));
    }

    // 4. Compute change (only from cash overpayment).
    final change = (cashTotal + cardTotal) - total;

    // 4. Delegate to IssueInvoiceUseCase.
    final result = await _issueInvoice(IssueInvoiceParams(
      lineItems: params.lineItems,
      invoiceType: params.invoiceType,
      clientId: params.clientId,
      payments: params.payments,
    ));

    return result.map((invoice) => SaleResult(
      invoice: invoice,
      change: change,
    ));
  }
}

/// Parameters for processing a sale.
class ProcessSaleParams {
  const ProcessSaleParams({
    required this.lineItems,
    required this.invoiceType,
    required this.payments,
    this.clientId,
  });

  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;
  final List<PaymentEntry> payments;
  final String? clientId;
}

/// Result of a successful sale.
class SaleResult {
  const SaleResult({required this.invoice, required this.change});

  final Invoice invoice;
  final double change;
}
```

**Important:** Three changes are needed to pass payments through the existing chain:

1. Add `payments` to `IssueInvoiceParams` in `issue_invoice_use_case.dart`:

```dart
class IssueInvoiceParams {
  const IssueInvoiceParams({
    required this.lineItems,
    required this.invoiceType,
    this.clientId,
    this.payments = const [],
  });

  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;
  final String? clientId;
  final List<PaymentEntry> payments;
}
```

2. Add `payments` parameter to `InvoiceRepository.issueInvoice()` interface:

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
  List<PaymentEntry> payments = const [],
});
```

3. Pass `params.payments` through in `IssueInvoiceUseCase.call()` to the repository call. Set invoice status to `'paid'` when payments are provided, `'issued'` otherwise (backward compat).

- [ ] **Step 4: Export from barrel**

Add to `mollar_invoice_domain.dart`:

```dart
export 'src/usecases/process_sale_use_case.dart';
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd core/mollar_invoice_domain && dart test test/usecases/process_sale_use_case_test.dart`
Expected: All pass

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/
git commit -m "feat(sp5-4): add ProcessSaleUseCase with payment validation and change calculation"
```

---

## Task 5: VoidInvoiceUseCase — Full rewrite with hash chain

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/usecases/void_invoice_use_case.dart`
- Modify: `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`
- Create: `core/mollar_invoice_domain/test/usecases/void_invoice_use_case_test.dart` (or update existing)

- [ ] **Step 1: Write failing tests**

```dart
// Test: cannot void a non-paid invoice
// Test: computes anulación hash correctly
// Test: returns VoidResult with hash data
// Test: clock manipulation guard
```

Test structure follows the same pattern as `issue_invoice_use_case_test.dart` — mock `InvoiceRepository` and `BusinessConfigRepository`, verify domain rules.

- [ ] **Step 2: Update InvoiceRepository interface**

Change `voidInvoice` return type and add new method signature:

```dart
/// Voids an invoice: inserts anulación hash record, updates status.
Future<Either<Failure, VoidResult>> voidInvoice({
  required String invoiceId,
  required String nif,
  required String generatedAt,
});
```

Add `VoidResult` class to the repository file or a separate file:

```dart
class VoidResult {
  const VoidResult({
    required this.voidedInvoice,
    required this.anulacionHash,
  });

  final Invoice voidedInvoice;
  final String anulacionHash;
}
```

- [ ] **Step 3: Rewrite VoidInvoiceUseCase**

```dart
class VoidInvoiceUseCase extends UseCase<VoidResult, String> {
  VoidInvoiceUseCase({
    required InvoiceRepository invoiceRepository,
    required BusinessConfigRepository businessConfigRepository,
  })  : _invoiceRepository = invoiceRepository,
        _configRepository = businessConfigRepository;

  final InvoiceRepository _invoiceRepository;
  final BusinessConfigRepository _configRepository;

  static String _formatGeneratedAt(DateTime dateTime) {
    // Same helper as IssueInvoiceUseCase — extract to a shared static method
    // in InvoiceHashService or a utility class to avoid duplication.
    // For now, duplicate; refactor in a later step if desired.
    final local = dateTime.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final iso = local.toIso8601String().split('.').first;
    return '$iso$sign$hours:$minutes';
  }

  @override
  Future<Either<Failure, VoidResult>> call(String invoiceId) async {
    // 1. Fetch invoice.
    final invoiceResult = await _invoiceRepository.getInvoiceById(invoiceId);
    return invoiceResult.fold(
      Left.new,
      (invoice) async {
        // 2. Validate status.
        if (invoice.status != InvoiceStatus.paid) {
          return Left(ValidationFailure(
            'Only paid invoices can be voided. Current status: ${invoice.status.name}.',
          ));
        }

        // 3. Get business config.
        final configResult = await _configRepository.getConfig();
        return configResult.fold(
          Left.new,
          (config) async {
            if (config == null) {
              return const Left(ValidationFailure(
                'Business configuration required.',
              ));
            }

            // 4. Clock guard.
            final tsResult = await _invoiceRepository.getLastInvoiceTimestamp(
              invoice.seriesPrefix,
            );
            return tsResult.fold(
              Left.new,
              (lastTs) async {
                if (lastTs != null && DateTime.now().isBefore(lastTs)) {
                  return const Left(ValidationFailure(
                    'System clock appears behind. Verify device clock.',
                  ));
                }

                // 5. Delegate to repository.
                return _invoiceRepository.voidInvoice(
                  invoiceId: invoiceId,
                  nif: config.nif.value,
                  generatedAt: _formatGeneratedAt(DateTime.now()),
                );
              },
            );
          },
        );
      },
    );
  }
}
```

- [ ] **Step 4: Update HashChainLink and VerifyHashChainUseCase for anulación records**

The `HashChainLink` class in `invoice_hash_repository.dart` needs a new `recordType` field (`'alta'` or `'anulacion'`). The `VerifyHashChainUseCase` currently calls `computeAltaHash` unconditionally for every link — it must now check `recordType` and call `computeAnulacionHash` for anulación records. Without this, verification will report false chain integrity failures on any series that has a void.

In `HashChainLink`, add:
```dart
final String recordType; // "alta" or "anulacion"
```

In `VerifyHashChainUseCase`, update the hash recomputation loop:
```dart
final recomputedHash = link.recordType == 'anulacion'
    ? hashService.computeAnulacionHash(
        nif: link.nif,
        seriesPrefix: link.seriesPrefix,
        issuedAt: link.issuedAt,
        previousHash: previousHash ?? '',
        generatedAt: link.generatedAt,
      )
    : hashService.computeAltaHash(
        nif: link.nif,
        seriesPrefix: link.seriesPrefix,
        issuedAt: link.issuedAt,
        invoiceType: link.invoiceType,
        totalTax: link.totalTax,
        totalAmount: link.totalAmount,
        previousHash: previousHash ?? '',
        generatedAt: link.generatedAt,
      );
```

Also update `InvoiceHashRepositoryImpl` to read and map the `recordType` column to `HashChainLink`.

- [ ] **Step 5: Update DI for new VoidInvoiceUseCase constructor**

The rewritten `VoidInvoiceUseCase` now requires `BusinessConfigRepository` in addition to `InvoiceRepository`. Update the DI registration in `invoice_injection.dart` immediately to prevent compile errors:

```dart
..registerLazySingleton(() => VoidInvoiceUseCase(
      invoiceRepository: sl(),
      businessConfigRepository: sl(),
    ))
```

- [ ] **Step 6: Run tests**

Run: `cd core/mollar_invoice_domain && dart test test/usecases/void_invoice_use_case_test.dart`
Expected: All pass

- [ ] **Step 7: Commit**

```bash
git add core/mollar_invoice_domain/ features/feature_invoice/lib/src/di/
git commit -m "feat(sp5-5): rewrite VoidInvoiceUseCase with validation, hash chain, clock guard; update VerifyHashChainUseCase for anulación"
```

---

## Task 6: IssueRectificativaUseCase

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/usecases/issue_rectificativa_use_case.dart`
- Create: `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart`
- Modify: `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`

- [ ] **Step 1: Write failing tests**

Key test cases:
- F2 original → R5 type automatically
- F1 original → R1 type automatically
- Series prefix derived: "A" → "RA"
- Cannot rectify non-paid invoice
- R5 sustitución exceeding 3,000€ returns specific failure
- R1 requires clientId
- Diferencias allows negative total
- Sustitución requires positive total

- [ ] **Step 2: Add repository method**

Add to `InvoiceRepository`:

```dart
/// Issues a rectificativa invoice and marks the original as corrected.
Future<Either<Failure, RectificativaResult>> issueRectificativa({
  required String originalInvoiceId,
  required CorrectionMethod correctionMethod,
  required InvoiceType rectificativaType,
  required List<InvoiceLineItem> lineItems,
  required List<PaymentEntry> payments,
  required String seriesPrefix,
  required List<TaxBreakdown> taxBreakdowns,
  required double totalAmount,
  required double totalTax,
  required String nif,
  required String generatedAt,
  String? clientId,
});
```

Add `RectificativaResult`:

```dart
class RectificativaResult {
  const RectificativaResult({
    required this.rectificativa,
    required this.originalInvoice,
  });

  final Invoice rectificativa;
  final Invoice originalInvoice;
}
```

- [ ] **Step 3: Implement IssueRectificativaUseCase**

Follows same pattern as `IssueInvoiceUseCase`. Key logic:
1. Fetch original invoice, validate status = paid
2. Determine type: `original.invoiceType == f2 ? r5 : r1`
3. Derive series: `'R${original.seriesPrefix}'`
4. Validate R5 sustitución limit, R1 client requirement
5. Compute tax breakdown, delegate to repository

- [ ] **Step 4: Export and run tests**

- [ ] **Step 5: Commit**

```bash
git add core/mollar_invoice_domain/
git commit -m "feat(sp5-6): add IssueRectificativaUseCase with R1/R5 auto-detection and validation"
```

---

## Task 7: Repository Implementation — Payment storage, void, rectificativa

**Files:**
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Update issueInvoice to store payments and set status to 'paid'**

Pass payment records to DAO's `insertInvoiceWithDetails`. Map `PaymentEntry` → `PaymentRecord`.

- [ ] **Step 2: Implement voidInvoice**

```dart
@override
Future<Either<Failure, VoidResult>> voidInvoice({
  required String invoiceId,
  required String nif,
  required String generatedAt,
}) async {
  try {
    final invoice = await _invoiceDao.getInvoiceById(invoiceId);
    if (invoice == null) {
      return const Left(ValidationFailure('Invoice not found.'));
    }

    final result = await _invoiceDao.insertAnulacionRecord(
      invoiceId: invoiceId,
      seriesPrefix: invoice.seriesPrefix,
      nif: nif,
      generatedAtIso: generatedAt,
      computeHash: (previousHash) => _hashService.computeAnulacionHash(
        nif: nif,
        seriesPrefix: invoice.seriesPrefix,
        issuedAt: invoice.issuedAt,
        previousHash: previousHash ?? '',
        generatedAt: generatedAt,
      ),
    );

    // Re-fetch updated invoice and map to domain entity using existing pattern.
    // Use the same mapping approach as getInvoiceById():
    // 1. Fetch InvoiceRecord
    // 2. Fetch line items via getLineItemsByInvoiceId()
    // 3. Fetch tax breakdowns via getTaxBreakdownsByInvoiceId()
    // 4. Fetch payments via getPaymentsByInvoiceId()
    // 5. Map all records to domain Invoice entity
    final domainInvoice = await _fetchAndMapInvoice(invoiceId);

    return Right(VoidResult(
      voidedInvoice: domainInvoice,
      anulacionHash: result.currentHash,
    ));
  } catch (e) {
    return Left(DatabaseFailure('Failed to void invoice: $e'));
  }
}
```

- [ ] **Step 3: Implement issueRectificativa**

Similar to `issueInvoice` but:
- Creates invoice with `rectifiedInvoiceId` and `correctionMethod` columns
- Updates original invoice status to `corrected` in same transaction
- Uses derived "RA" series prefix

- [ ] **Step 4: Update getInvoiceById to fetch payments**

Load payment records and map to `PaymentEntry` list when constructing domain `Invoice`.

- [ ] **Step 5: Run all tests**

Run: `melos run test`
Expected: All pass

- [ ] **Step 6: Commit**

```bash
git add features/feature_invoice/lib/src/data/
git commit -m "feat(sp5-7): implement payment storage, voidInvoice, issueRectificativa in repository"
```

---

## Task 8: PaymentBloc — Bottom sheet state management

**Files:**
- Create: `features/feature_invoice/lib/src/presentation/bloc/payment_event.dart`
- Create: `features/feature_invoice/lib/src/presentation/bloc/payment_state.dart`
- Create: `features/feature_invoice/lib/src/presentation/bloc/payment_bloc.dart`
- Create: `features/feature_invoice/test/presentation/bloc/payment_bloc_test.dart`

- [ ] **Step 1: Write failing bloc tests**

Use `bloc_test` package. Key scenarios:
- Selecting cash method shows numpad
- Selecting card method shows confirm button
- Selecting split shows entry list
- Entering tender amount updates state
- Quick amount buttons set correct values
- Adding split entry reduces remaining
- Confirm disabled when remaining > 0
- Change calculated correctly for cash

- [ ] **Step 2: Define events**

```dart
@freezed
sealed class PaymentEvent with _$PaymentEvent {
  const factory PaymentEvent.methodSelected(PaymentMethod method) = PaymentMethodSelected;
  const factory PaymentEvent.amountEntered(double amount) = PaymentAmountEntered;
  const factory PaymentEvent.quickAmountPressed(double amount) = PaymentQuickAmountPressed;
  const factory PaymentEvent.exactAmountPressed() = PaymentExactAmountPressed;
  const factory PaymentEvent.splitEntryConfirmed() = PaymentSplitEntryConfirmed;
  const factory PaymentEvent.splitEntryRemoved(int index) = PaymentSplitEntryRemoved;
  const factory PaymentEvent.confirmed() = PaymentConfirmed;
}
```

- [ ] **Step 3: Define state**

```dart
@freezed
abstract class PaymentState with _$PaymentState {
  const factory PaymentState({
    required double total,
    @Default(PaymentMethod.cash) PaymentMethod activeMethod,
    @Default([]) List<PaymentEntry> entries,
    @Default(0.0) double currentAmount,
    @Default(false) bool isSplitMode,
  }) = _PaymentState;

  const PaymentState._();

  double get totalPaid => entries.fold(0.0, (s, e) => s + e.amount);
  double get remaining => total - totalPaid;
  double get change {
    if (remaining > 0) return 0;
    final cashTotal = entries
        .where((e) => e.method == PaymentMethod.cash)
        .fold(0.0, (s, e) => s + e.amount);
    final nonCashTotal = totalPaid - cashTotal;
    return cashTotal - (total - nonCashTotal);
  }
  bool get canConfirm => remaining <= 0;
}
```

- [ ] **Step 4: Implement PaymentBloc**

- [ ] **Step 5: Run tests, verify pass**

- [ ] **Step 6: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/bloc/payment_* features/feature_invoice/test/
git commit -m "feat(sp5-8): add PaymentBloc with cash/card/split state management"
```

---

## Task 9: Payment Bottom Sheet Widget — Responsive UI

**Files:**
- Create: `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`
- Create: `features/feature_invoice/lib/src/presentation/widgets/payment_numpad.dart`

- [ ] **Step 1: Create PaymentNumpad widget**

Stateless widget with a 3x4 grid of number buttons + quick amount buttons (50€, 100€, Exact). Emits numpad events to parent via callback.

- [ ] **Step 2: Create PaymentBottomSheet widget**

Adaptive layout using `LayoutBuilder`:
- **Width < 600** (phone): Single column — method tabs, amount display, numpad, confirm button
- **Width >= 600** (tablet/desktop): Two columns — left (methods + summary + confirm), right (numpad)

Uses `BlocProvider` with `PaymentBloc`. Shows as `showModalBottomSheet` on phone/tablet, `showDialog` on desktop.

Key UI elements:
- Method selector tabs (Cash / Card / Split)
- Tender amount display
- Quick amount buttons row
- Numpad
- Split entries list with remove buttons
- "Add payment method" button in split mode
- Confirm button with change display

- [ ] **Step 3: Run app to visually verify**

Run: `cd app && flutter run -d macos` (or your preferred device)
Verify: Bottom sheet adapts correctly at different window sizes

- [ ] **Step 4: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/widgets/payment_*
git commit -m "feat(sp5-9): add responsive payment bottom sheet with numpad"
```

---

## Task 10: Cart Integration — Wire payment flow into POS checkout

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_event.dart`
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_state.dart`
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`

- [ ] **Step 1: Add cart events and state fields**

New event:
```dart
const factory CartEvent.paymentConfirmed(List<PaymentEntry> payments) = CartPaymentConfirmed;
```

New state fields:
```dart
@Default(false) bool showPaymentSheet,
@Default(0.0) double checkoutChange,
```

- [ ] **Step 2: Modify CartBloc checkout flow**

Change `_onCheckout` to emit `showPaymentSheet: true` instead of directly issuing invoice. Add new handler:

```dart
Future<void> _onPaymentConfirmed(
  CartPaymentConfirmed event,
  Emitter<CartState> emit,
) async {
  emit(state.copyWith(isProcessing: true, showPaymentSheet: false));

  final lineItems = state.items.map((item) => InvoiceLineItem(...)).toList();

  final result = await _processSale(ProcessSaleParams(
    lineItems: lineItems,
    invoiceType: /* f1 or f2 based on state */,
    payments: event.payments,
    clientId: /* from state if f1 */,
  ));

  result.fold(
    (failure) => emit(state.copyWith(
      isProcessing: false,
      checkoutError: failure.message,
    )),
    (sale) {
      final orders = Map<int, List<CartItem>>.of(state.orders)
        ..remove(state.activeOrderId);
      final newId = state.nextOrderId;
      orders[newId] = [];
      emit(state.copyWith(
        orders: orders,
        activeOrderId: newId,
        nextOrderId: newId + 1,
        isProcessing: false,
        checkoutInvoiceId: sale.invoice.id,
        checkoutChange: sale.change,
        f1Required: false,
      ));
    },
  );
}
```

- [ ] **Step 3: Update DI — inject ProcessSaleUseCase into CartBloc**

In `invoice_injection.dart`, register `ProcessSaleUseCase`. In the app's POS DI (wherever `CartBloc` is registered), inject `ProcessSaleUseCase` instead of `IssueInvoiceUseCase`.

- [ ] **Step 4: Update existing CartBloc tests**

Existing tests that mock `IssueInvoiceUseCase` need to mock `ProcessSaleUseCase` instead.

- [ ] **Step 5: Run all tests**

Run: `melos run test`
Expected: All pass

- [ ] **Step 6: Commit**

```bash
git add features/feature_pos/ features/feature_invoice/lib/src/di/
git commit -m "feat(sp5-10): wire payment flow into CartBloc, replace direct invoice issuance"
```

---

## Task 11: Invoice Detail — Void & Rectify buttons, status badges

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/pages/invoice_detail_page.dart`
- Modify: `features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart`
- Modify: `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_bloc.dart`
- Modify: `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_event.dart`
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`

- [ ] **Step 1: Add payment info section to invoice detail**

Show `PaymentEntry` list when invoice has payments. Display method + amount per entry. Show change amount for cash payments.

- [ ] **Step 2: Add status badges**

Based on `invoice.status`:
- `paid` → green "PAID" badge
- `annulled` → red "ANNULLED" badge + strikethrough on line items + anulación hash banner
- `corrected` → amber "CORRECTED" badge + "Corrected by RAR5-000001" link

- [ ] **Step 3: Add Void and Rectify action buttons**

Visible only when `status == paid`. Void button shows confirmation dialog. Rectify button navigates to rectificativa page.

- [ ] **Step 4: Update InvoiceDetailBloc**

Add `navigateToRectificativa` event that emits a state the UI listens to for navigation. Update `VoidInvoiceUseCase` injection (now takes `BusinessConfigRepository`).

- [ ] **Step 5: Update DI**

Update `InvoiceDetailBloc` factory to inject the rewritten `VoidInvoiceUseCase`.

- [ ] **Step 6: Run app to verify visually**

- [ ] **Step 7: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/ features/feature_invoice/lib/src/di/
git commit -m "feat(sp5-11): add void/rectify buttons, payment info, status badges to invoice detail"
```

---

## Task 12: Rectificativa Page — 3-step wizard

**Files:**
- Create: `features/feature_invoice/lib/src/presentation/bloc/rectificativa_event.dart`
- Create: `features/feature_invoice/lib/src/presentation/bloc/rectificativa_state.dart`
- Create: `features/feature_invoice/lib/src/presentation/bloc/rectificativa_bloc.dart`
- Create: `features/feature_invoice/lib/src/presentation/pages/rectificativa_page.dart`
- Create: `features/feature_invoice/test/presentation/bloc/rectificativa_bloc_test.dart`
- Modify: `features/feature_invoice/lib/src/routes/invoice_routes.dart`
- Modify: `app/lib/src/router/app_router.dart`

- [ ] **Step 1: Write failing RectificativaBloc tests**

Key scenarios:
- Step 1 → Step 2a when sustitución selected
- Step 1 → Step 2b when diferencias selected
- Step 2 → Step 3 (confirm) with valid data
- Confirm dispatches IssueRectificativaUseCase
- Handles R5 limit failure, prompts for client upgrade to R1

- [ ] **Step 2: Define events and state**

States model the wizard steps:
```dart
@freezed
sealed class RectificativaState with _$RectificativaState {
  const factory RectificativaState.chooseMethod({required Invoice original}) = RectificativaChooseMethod;
  const factory RectificativaState.editItems({
    required Invoice original,
    required CorrectionMethod method,
    required List<InvoiceLineItem> lineItems,
  }) = RectificativaEditItems;
  const factory RectificativaState.enterAdjustment({
    required Invoice original,
    required CorrectionMethod method,
  }) = RectificativaEnterAdjustment;
  const factory RectificativaState.confirm({
    required Invoice original,
    required CorrectionMethod method,
    required List<InvoiceLineItem> lineItems,
    required InvoiceType rectificativaType,
    required String seriesPrefix,
  }) = RectificativaConfirm;
  const factory RectificativaState.processing() = RectificativaProcessing;
  const factory RectificativaState.success({required Invoice rectificativa}) = RectificativaSuccess;
  const factory RectificativaState.error(Failure failure) = RectificativaError;
}
```

- [ ] **Step 3: Implement RectificativaBloc**

- [ ] **Step 4: Create RectificativaPage**

Responsive 3-step wizard:
- **Phone:** Stacked single column
- **Tablet/Desktop:** Two columns where applicable (e.g., item list + numpad side by side in step 2)

Step 1: Two tappable cards for sustitución/diferencias
Step 2a: Editable line item list (pre-populated from original)
Step 2b: Simple adjustment form (description + amount)
Step 3: Summary + payment (reuses PaymentBottomSheet) + confirm button

- [ ] **Step 5: Add route**

In `invoice_routes.dart`, add:
```dart
GoRoute(
  path: 'rectificativa/:invoiceId',
  builder: (context, state) => BlocProvider(
    create: (_) => sl<RectificativaBloc>(),
    child: RectificativaPage(invoiceId: state.pathParameters['invoiceId']!),
  ),
),
```

Wire in `app_router.dart`.

- [ ] **Step 6: Register in DI**

Register `IssueRectificativaUseCase` and `RectificativaBloc` in `invoice_injection.dart`.

- [ ] **Step 7: Run tests**

Run: `melos run test`
Expected: All pass

- [ ] **Step 8: Commit**

```bash
git add features/feature_invoice/ app/lib/src/router/
git commit -m "feat(sp5-12): add rectificativa wizard page with 3-step flow and responsive layout"
```

---

## Task 13: Integration Tests

**Files:**
- Create: `features/feature_invoice/test/integration/sp5_integration_test.dart`

- [ ] **Step 1: Write end-to-end test: checkout with payment**

Cart items → ProcessSaleUseCase → invoice created with status `paid` + payment records stored.

- [ ] **Step 2: Write end-to-end test: void invoice**

Issue invoice → void → verify status `annulled` + anulación hash in chain.

- [ ] **Step 3: Write end-to-end test: rectificativa por sustitución**

Issue F2 → rectify with sustitución → verify R5 created + original marked `corrected` + hash chain intact.

- [ ] **Step 4: Write end-to-end test: rectificativa por diferencias**

Issue F2 → rectify with diferencias (negative line item) → verify R5 with negative total + hash chain intact.

- [ ] **Step 5: Write end-to-end test: R5 limit upgrade to R1**

Issue F2 near limit → rectify sustitución with total > 3,000€ → verify `RectificativaExceedsSimplifiedLimit` failure.

- [ ] **Step 6: Run all tests**

Run: `melos run test`
Expected: All pass, zero failures.

- [ ] **Step 7: Final commit**

```bash
git add features/feature_invoice/test/
git commit -m "test(sp5-13): add SP5 integration tests for payments, void, and rectificativa flows"
```

---

## Summary

| Task | Component | Commits |
|------|-----------|---------|
| 1 | Core enums + InvoiceType expansion | sp5-1 |
| 2 | PaymentEntry + Invoice entity changes | sp5-2 |
| 3 | Drift tables, DAO extensions, schema | sp5-3 |
| 4 | ProcessSaleUseCase | sp5-4 |
| 5 | VoidInvoiceUseCase rewrite | sp5-5 |
| 6 | IssueRectificativaUseCase | sp5-6 |
| 7 | Repository implementation | sp5-7 |
| 8 | PaymentBloc | sp5-8 |
| 9 | Payment bottom sheet widget | sp5-9 |
| 10 | Cart integration | sp5-10 |
| 11 | Invoice detail UI | sp5-11 |
| 12 | Rectificativa wizard page | sp5-12 |
| 13 | Integration tests | sp5-13 |
