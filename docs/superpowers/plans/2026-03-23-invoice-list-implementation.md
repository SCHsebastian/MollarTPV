# Invoice List Feature Implementation Plan (Corrected)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a responsive invoice history/list screen with filtering, master-detail layout (split view on tablet/desktop, full-screen nav on mobile), and full lifecycle management (edit drafts, void, export, reprint).

**Architecture:** Clean Architecture with two separate BLoCs (InvoiceListBloc for list state, InvoiceDetailBloc for detail operations). Data layer extends InvoiceDAO with filtering queries. Responsive UI via LayoutBuilder.

**Tech Stack:** Flutter, flutter_bloc, go_router, drift, fpdart, freezed

---

## Corrections Applied (vs. original plan)

1. **Type names**: `InvoiceTableData` → `InvoiceRecord`, `LineItemTableData` → `LineItemRecord` (matching `@DataClassName` in Drift tables)
2. **No `toDomain()`**: Existing codebase uses inline mapping in repository — we follow the same pattern for consistency
3. **Exception handling**: Catch `Exception` not `DatabaseException` (Drift doesn't throw `DatabaseException`)
4. **Freezed for params**: Existing `IssueInvoiceParams` is a plain class, not freezed — keep consistent (KISS)
5. **`sealed class`**: Existing events/states use `sealed class` — new ones must match
6. **Task reorder**: Tasks 4 and 5 were swapped — repository interface must exist before use cases that call it
7. **Missing DAO methods**: Added `updateInvoiceStatus()` DAO method needed by `voidInvoice` repo method
8. **DI constructor fix**: InvoiceListBloc uses named param `getInvoicesUseCase:`, not positional
9. **UI `when` vs `whenOrNull`**: Use `when()` with all states handled, or fallback `?? const SizedBox.shrink()`
10. **Missing imports**: Added all missing imports in event/state/bloc files

---

## File Structure Overview

```
lib/features/feature_invoice/
├── presentation/
│   ├── bloc/
│   │   ├── invoice_list_bloc.dart (NEW)
│   │   ├── invoice_list_event.dart (NEW)
│   │   ├── invoice_list_state.dart (NEW)
│   │   ├── invoice_detail_bloc.dart (NEW)
│   │   ├── invoice_detail_event.dart (NEW)
│   │   └── invoice_detail_state.dart (NEW)
│   └── pages/
│       ├── invoice_list_page.dart (NEW)
│       └── invoice_detail_page.dart (NEW)
├── domain/
│   └── usecases/
│       ├── get_invoices_use_case.dart (NEW)
│       ├── get_invoice_use_case.dart (NEW)
│       ├── void_invoice_use_case.dart (NEW)
│       ├── export_invoice_use_case.dart (NEW)
│       └── update_invoice_use_case.dart (NEW)
├── data/
│   ├── datasources/
│   │   └── invoice_dao.dart (EXTEND — add updateInvoiceStatus)
│   └── repositories/
│       └── invoice_repository_impl.dart (EXTEND)
├── di/
│   └── invoice_injection.dart (UPDATE)
└── routes/
    └── invoice_routes.dart (UPDATE)
```

---

## Phase 1: Data Layer Foundation (DAO & Repository)

### Task 1: Extend InvoiceDAO with filtering queries ✅ DONE

Committed as `a4b4739`. The `fetchInvoices` method correctly:
- Filters by date range using `isBetween` with `Constant<DateTime>` wrappers
- Filters by status using `.name` string mapping + `isIn`
- Orders by `issuedAt` descending

---

### Task 2: Extend InvoiceRepository interface & InvoiceRepositoryImpl

**Files:**
- Modify: `lib/features/feature_invoice/domain/repositories/invoice_repository.dart`
- Modify: `lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Read the existing InvoiceRepository interface**

Run: `cat lib/features/feature_invoice/domain/repositories/invoice_repository.dart`

Expected: See single `issueInvoice` method.

- [ ] **Step 2: Add the `getInvoices` method signature to the interface**

Add this abstract method after `issueInvoice`:

```dart
/// Retrieves invoices matching the given filters.
Future<Either<Failure, List<Invoice>>> getInvoices({
  required DateTime? startDate,
  required DateTime? endDate,
  required List<InvoiceStatus> statuses,
});
```

- [ ] **Step 3: Implement `getInvoices` in InvoiceRepositoryImpl**

In `invoice_repository_impl.dart`, add this import at the top:

```dart
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
```

Then add this method after `issueInvoice`:

```dart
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

      domainInvoices.add(
        Invoice(
          id: record.id,
          lineItems: lineItems,
          issuedAt: record.issuedAt,
          status: InvoiceStatus.values.byName(record.status),
        ),
      );
    }

    return Right(domainInvoices);
  } on Exception catch (e) {
    return Left(CacheFailure('Failed to fetch invoices: $e'));
  }
}
```

**Why inline mapping instead of `toDomain()`:** The existing `issueInvoice` method uses inline mapping. Introducing a mapper extension would be cleaner long-term but breaks consistency. We follow the existing pattern (KISS).

- [ ] **Step 4: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/domain/repositories/ lib/features/feature_invoice/data/repositories/`

Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_invoice/domain/repositories/invoice_repository.dart \
         lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart
git commit -m "feat(invoice): add getInvoices method to repository"
```

---

## Phase 2: Domain Layer (Use Cases)

### Task 3: Create GetInvoicesUseCase

**Files:**
- Create: `lib/features/feature_invoice/domain/usecases/get_invoices_use_case.dart`

- [ ] **Step 1: Create the file with parameters and use case**

Uses a plain params class (consistent with existing `IssueInvoiceParams` — no freezed codegen needed for simple DTOs).

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Retrieves a filtered list of invoices.
class GetInvoicesUseCase extends UseCase<List<Invoice>, GetInvoicesParams> {
  GetInvoicesUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, List<Invoice>>> call(GetInvoicesParams params) {
    return _repository.getInvoices(
      startDate: params.startDate,
      endDate: params.endDate,
      statuses: params.statuses,
    );
  }
}

/// Parameters for [GetInvoicesUseCase].
class GetInvoicesParams {
  const GetInvoicesParams({
    this.startDate,
    this.endDate,
    this.statuses = const [],
  });

  final DateTime? startDate;
  final DateTime? endDate;
  final List<InvoiceStatus> statuses;
}
```

- [ ] **Step 2: Verify no errors**

Run: `flutter analyze lib/features/feature_invoice/domain/usecases/get_invoices_use_case.dart`

Expected: No errors. No `build_runner` needed (no freezed).

- [ ] **Step 3: Commit**

```bash
git add lib/features/feature_invoice/domain/usecases/get_invoices_use_case.dart
git commit -m "feat(invoice): add GetInvoicesUseCase"
```

---

### Task 4: Extend InvoiceRepository with detail operation methods

> **Note:** This was Task 5 in the original plan. Moved here because the use cases in the next task depend on these repository methods.

**Files:**
- Modify: `lib/features/feature_invoice/data/datasources/invoice_dao.dart`
- Modify: `lib/features/feature_invoice/domain/repositories/invoice_repository.dart`
- Modify: `lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Add `updateInvoiceStatus` to InvoiceDAO**

In `invoice_dao.dart`, add after `fetchInvoices`:

```dart
/// Updates the status of an invoice by [id].
Future<void> updateInvoiceStatus(String id, String newStatus) {
  return (update(invoices)..where((t) => t.id.equals(id)))
      .write(InvoicesCompanion(status: Value(newStatus)));
}
```

- [ ] **Step 2: Add abstract methods to InvoiceRepository interface**

Add these methods to the interface in `invoice_repository.dart`:

```dart
/// Retrieves a single invoice by [invoiceId].
Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId);

/// Marks an invoice as cancelled (voided).
Future<Either<Failure, void>> voidInvoice(String invoiceId);

/// Exports an invoice to PDF and returns the file path.
Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId);
```

- [ ] **Step 3: Implement in InvoiceRepositoryImpl**

Add these implementations in `invoice_repository_impl.dart`:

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

    return Right(
      Invoice(
        id: record.id,
        lineItems: lineItems,
        issuedAt: record.issuedAt,
        status: InvoiceStatus.values.byName(record.status),
      ),
    );
  } on Exception catch (e) {
    return Left(CacheFailure('Failed to get invoice: $e'));
  }
}

@override
Future<Either<Failure, void>> voidInvoice(String invoiceId) async {
  try {
    await _invoiceDao.updateInvoiceStatus(
      invoiceId,
      InvoiceStatus.cancelled.name,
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
```

- [ ] **Step 4: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/`

Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_invoice/data/datasources/invoice_dao.dart \
         lib/features/feature_invoice/domain/repositories/invoice_repository.dart \
         lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart
git commit -m "feat(invoice): add repository methods for detail operations (get, void, export)"
```

---

### Task 5: Create remaining use cases (GetInvoice, Void, Export)

> **Note:** This was Task 4 in the original plan. Moved after Task 4 (repo methods) so the methods exist before use cases reference them. Also removed `UpdateInvoiceUseCase` — editing drafts is a future feature and YAGNI applies.

**Files:**
- Create: `lib/features/feature_invoice/domain/usecases/get_invoice_use_case.dart`
- Create: `lib/features/feature_invoice/domain/usecases/void_invoice_use_case.dart`
- Create: `lib/features/feature_invoice/domain/usecases/export_invoice_use_case.dart`

- [ ] **Step 1: Create GetInvoiceUseCase**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Retrieves a single invoice by its ID.
class GetInvoiceUseCase extends UseCase<Invoice, String> {
  GetInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Invoice>> call(String invoiceId) {
    return _repository.getInvoiceById(invoiceId);
  }
}
```

- [ ] **Step 2: Create VoidInvoiceUseCase**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Voids (cancels) an invoice by its ID.
class VoidInvoiceUseCase extends UseCase<void, String> {
  VoidInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, void>> call(String invoiceId) {
    return _repository.voidInvoice(invoiceId);
  }
}
```

- [ ] **Step 3: Create ExportInvoiceUseCase**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Exports an invoice to PDF.
class ExportInvoiceUseCase extends UseCase<String, String> {
  ExportInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, String>> call(String invoiceId) {
    return _repository.exportInvoiceToPdf(invoiceId);
  }
}
```

- [ ] **Step 4: Verify all use cases compile**

Run: `flutter analyze lib/features/feature_invoice/domain/usecases/`

Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_invoice/domain/usecases/get_invoice_use_case.dart \
         lib/features/feature_invoice/domain/usecases/void_invoice_use_case.dart \
         lib/features/feature_invoice/domain/usecases/export_invoice_use_case.dart
git commit -m "feat(invoice): add use cases for detail operations (get, void, export)"
```

---

## Phase 3: Presentation Layer BLoCs

### Task 6: Create InvoiceListBloc (events, states, bloc)

**Files:**
- Create: `lib/features/feature_invoice/presentation/bloc/invoice_list_event.dart`
- Create: `lib/features/feature_invoice/presentation/bloc/invoice_list_state.dart`
- Create: `lib/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart`

- [ ] **Step 1: Create invoice_list_event.dart**

```dart
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_list_event.freezed.dart';

/// Events dispatched to [InvoiceListBloc].
@freezed
sealed class InvoiceListEvent with _$InvoiceListEvent {
  const factory InvoiceListEvent.fetchInvoices() = FetchInvoicesEvent;

  const factory InvoiceListEvent.filterByDate(DateTimeRange dateRange) =
      FilterByDateEvent;

  const factory InvoiceListEvent.filterByStatus(List<InvoiceStatus> statuses) =
      FilterByStatusEvent;

  const factory InvoiceListEvent.clearFilters() = ClearFiltersEvent;

  const factory InvoiceListEvent.selectInvoice(String invoiceId) =
      SelectInvoiceEvent;
}
```

- [ ] **Step 2: Create invoice_list_state.dart**

```dart
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_list_state.freezed.dart';

/// Immutable states emitted by [InvoiceListBloc].
@freezed
sealed class InvoiceListState with _$InvoiceListState {
  const factory InvoiceListState.initial() = InvoiceListInitial;

  const factory InvoiceListState.loading() = InvoiceListLoading;

  const factory InvoiceListState.loaded({
    required List<Invoice> invoices,
    String? selectedInvoiceId,
    DateTimeRange? dateFilter,
    @Default([]) List<InvoiceStatus> statusFilter,
  }) = InvoiceListLoaded;

  const factory InvoiceListState.error(Failure failure) = InvoiceListError;
}
```

- [ ] **Step 3: Create invoice_list_bloc.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_state.dart';

/// BLoC that manages the invoice list and filtering state.
class InvoiceListBloc extends Bloc<InvoiceListEvent, InvoiceListState> {
  InvoiceListBloc({
    required GetInvoicesUseCase getInvoicesUseCase,
  })  : _getInvoicesUseCase = getInvoicesUseCase,
        super(const InvoiceListInitial()) {
    on<FetchInvoicesEvent>(_onFetchInvoices);
    on<FilterByDateEvent>(_onFilterByDate);
    on<FilterByStatusEvent>(_onFilterByStatus);
    on<ClearFiltersEvent>(_onClearFilters);
    on<SelectInvoiceEvent>(_onSelectInvoice);
  }

  final GetInvoicesUseCase _getInvoicesUseCase;

  Future<void> _onFetchInvoices(
    FetchInvoicesEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      const GetInvoicesParams(),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(InvoiceListLoaded(invoices: invoices)),
    );
  }

  Future<void> _onFilterByDate(
    FilterByDateEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      GetInvoicesParams(
        startDate: event.dateRange.start,
        endDate: event.dateRange.end,
        statuses: currentState.statusFilter,
      ),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(
        InvoiceListLoaded(
          invoices: invoices,
          dateFilter: event.dateRange,
          statusFilter: currentState.statusFilter,
          selectedInvoiceId: currentState.selectedInvoiceId,
        ),
      ),
    );
  }

  Future<void> _onFilterByStatus(
    FilterByStatusEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      GetInvoicesParams(
        startDate: currentState.dateFilter?.start,
        endDate: currentState.dateFilter?.end,
        statuses: event.statuses,
      ),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(
        InvoiceListLoaded(
          invoices: invoices,
          dateFilter: currentState.dateFilter,
          statusFilter: event.statuses,
          selectedInvoiceId: currentState.selectedInvoiceId,
        ),
      ),
    );
  }

  Future<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      const GetInvoicesParams(),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(InvoiceListLoaded(invoices: invoices)),
    );
  }

  void _onSelectInvoice(
    SelectInvoiceEvent event,
    Emitter<InvoiceListState> emit,
  ) {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(currentState.copyWith(selectedInvoiceId: event.invoiceId));
  }
}
```

- [ ] **Step 4: Generate freezed code**

Run: `dart run build_runner build --delete-conflicting-outputs`

Expected: `invoice_list_event.freezed.dart` and `invoice_list_state.freezed.dart` are generated.

- [ ] **Step 5: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/presentation/bloc/invoice_list_*`

Expected: No errors.

- [ ] **Step 6: Commit**

```bash
git add lib/features/feature_invoice/presentation/bloc/invoice_list_event.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_list_event.freezed.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_list_state.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_list_state.freezed.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart
git commit -m "feat(invoice): add InvoiceListBloc with filtering events"
```

---

### Task 7: Create InvoiceDetailBloc (events, states, bloc)

**Files:**
- Create: `lib/features/feature_invoice/presentation/bloc/invoice_detail_event.dart`
- Create: `lib/features/feature_invoice/presentation/bloc/invoice_detail_state.dart`
- Create: `lib/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart`

- [ ] **Step 1: Create invoice_detail_event.dart**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'invoice_detail_event.freezed.dart';

/// Events dispatched to [InvoiceDetailBloc].
@freezed
sealed class InvoiceDetailEvent with _$InvoiceDetailEvent {
  const factory InvoiceDetailEvent.fetchInvoice(String invoiceId) =
      FetchInvoiceEvent;

  const factory InvoiceDetailEvent.voidInvoice() = VoidInvoiceDetailEvent;

  const factory InvoiceDetailEvent.exportToPdf() = ExportToPdfEvent;

  const factory InvoiceDetailEvent.reprintReceipt() = ReprintReceiptEvent;
}
```

> **Simplified vs. original plan:** Removed `EditLineItemEvent`, `SaveDraftEvent`, `IssueInvoiceEvent` — editing drafts is a separate future feature. This BLoC handles viewing and actions on existing invoices only (YAGNI).

- [ ] **Step 2: Create invoice_detail_state.dart**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_detail_state.freezed.dart';

/// Immutable states emitted by [InvoiceDetailBloc].
@freezed
sealed class InvoiceDetailState with _$InvoiceDetailState {
  const factory InvoiceDetailState.initial() = InvoiceDetailInitial;

  const factory InvoiceDetailState.loading() = InvoiceDetailLoading;

  const factory InvoiceDetailState.loaded(Invoice invoice) =
      InvoiceDetailLoaded;

  const factory InvoiceDetailState.actionInProgress(Invoice invoice) =
      InvoiceDetailActionInProgress;

  const factory InvoiceDetailState.actionSuccess({
    required Invoice invoice,
    required String message,
  }) = InvoiceDetailActionSuccess;

  const factory InvoiceDetailState.error(Failure failure) =
      InvoiceDetailError;
}
```

> **Changed from original:** `actionSuccess` now carries the `invoice` so the UI can stay on the detail view after an action. `actionLoading` renamed to `actionInProgress` and also carries the invoice for UI continuity.

- [ ] **Step 3: Create invoice_detail_bloc.dart**

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/export_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/void_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_state.dart';

/// BLoC that manages the invoice detail view and lifecycle operations.
class InvoiceDetailBloc
    extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  InvoiceDetailBloc({
    required GetInvoiceUseCase getInvoice,
    required VoidInvoiceUseCase voidInvoice,
    required ExportInvoiceUseCase exportInvoice,
  })  : _getInvoice = getInvoice,
        _voidInvoice = voidInvoice,
        _exportInvoice = exportInvoice,
        super(const InvoiceDetailInitial()) {
    on<FetchInvoiceEvent>(_onFetchInvoice);
    on<VoidInvoiceDetailEvent>(_onVoidInvoice);
    on<ExportToPdfEvent>(_onExportToPdf);
    on<ReprintReceiptEvent>(_onReprintReceipt);
  }

  final GetInvoiceUseCase _getInvoice;
  final VoidInvoiceUseCase _voidInvoice;
  final ExportInvoiceUseCase _exportInvoice;

  Future<void> _onFetchInvoice(
    FetchInvoiceEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    emit(const InvoiceDetailLoading());

    final result = await _getInvoice(event.invoiceId);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (invoice) => emit(InvoiceDetailLoaded(invoice)),
    );
  }

  Future<void> _onVoidInvoice(
    VoidInvoiceDetailEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final invoice = currentState.invoice;
    emit(InvoiceDetailActionInProgress(invoice));

    final result = await _voidInvoice(invoice.id);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (_) {
        // Re-fetch to get updated status
        add(FetchInvoiceEvent(invoice.id));
      },
    );
  }

  Future<void> _onExportToPdf(
    ExportToPdfEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final invoice = currentState.invoice;
    emit(InvoiceDetailActionInProgress(invoice));

    final result = await _exportInvoice(invoice.id);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (path) => emit(
        InvoiceDetailActionSuccess(
          invoice: invoice,
          message: 'Invoice exported to $path',
        ),
      ),
    );
  }

  Future<void> _onReprintReceipt(
    ReprintReceiptEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final invoice = currentState.invoice;
    emit(InvoiceDetailActionInProgress(invoice));

    // TODO: Implement print logic
    emit(
      InvoiceDetailActionSuccess(
        invoice: invoice,
        message: 'Print dialog opened',
      ),
    );
  }
}
```

> **Removed from original:** `UpdateInvoiceUseCase` dependency — not needed until draft editing is implemented.

- [ ] **Step 4: Generate freezed code**

Run: `dart run build_runner build --delete-conflicting-outputs`

Expected: `invoice_detail_event.freezed.dart` and `invoice_detail_state.freezed.dart` are generated.

- [ ] **Step 5: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/presentation/bloc/invoice_detail_*`

Expected: No errors.

- [ ] **Step 6: Commit**

```bash
git add lib/features/feature_invoice/presentation/bloc/invoice_detail_event.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_detail_event.freezed.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_detail_state.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_detail_state.freezed.dart \
         lib/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart
git commit -m "feat(invoice): add InvoiceDetailBloc with lifecycle operations"
```

---

## Phase 4: Dependency Injection

### Task 8: Update invoice_injection.dart with new use cases and BLoCs

**Files:**
- Modify: `lib/features/feature_invoice/di/invoice_injection.dart`

- [ ] **Step 1: Read existing injection file**

Run: `cat lib/features/feature_invoice/di/invoice_injection.dart`

Expected: See existing cascade registrations (BLoC → UseCase → Repository → DAO).

- [ ] **Step 2: Add imports**

At the top of the file, add:

```dart
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/void_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/export_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
```

- [ ] **Step 3: Add registrations to the cascade**

Add these in the existing `sl` cascade, respecting the existing registration order (BLoCs at top, then Use Cases, then Repository, then DAO):

After the existing `InvoiceBloc` factory registration:

```dart
// --- BLoCs (new) ---
..registerFactory(
  () => InvoiceListBloc(getInvoicesUseCase: sl()),
)
..registerFactory(
  () => InvoiceDetailBloc(
    getInvoice: sl(),
    voidInvoice: sl(),
    exportInvoice: sl(),
  ),
)
```

After the existing `IssueInvoiceUseCase` registration:

```dart
// --- Use Cases (new) ---
..registerLazySingleton(() => GetInvoicesUseCase(sl()))
..registerLazySingleton(() => GetInvoiceUseCase(sl()))
..registerLazySingleton(() => VoidInvoiceUseCase(sl()))
..registerLazySingleton(() => ExportInvoiceUseCase(sl()))
```

> **Note:** Both `InvoiceListBloc` and `InvoiceDetailBloc` are registered as `factory` (new instance per screen). This differs from the original plan which made InvoiceListBloc a singleton — but factory is consistent with the existing `InvoiceBloc` pattern and avoids stale state issues.

- [ ] **Step 4: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/di/invoice_injection.dart`

Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_invoice/di/invoice_injection.dart
git commit -m "feat(invoice): register InvoiceListBloc, InvoiceDetailBloc, and use cases in DI"
```

---

## Phase 5: Routing

### Task 9: Update invoice_routes.dart with new routes

**Files:**
- Modify: `lib/features/feature_invoice/routes/invoice_routes.dart`

- [ ] **Step 1: Read existing routes file**

Run: `cat lib/features/feature_invoice/routes/invoice_routes.dart`

Expected: See existing route definitions with placeholder history route.

- [ ] **Step 2: Add imports**

At the top, add:

```dart
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_list_page.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_detail_page.dart';
```

- [ ] **Step 3: Add named route constant for detail**

Add after the existing constants:

```dart
/// Named route for the "Invoice Detail" screen.
static const String invoiceDetailName = 'invoice_detail';
```

- [ ] **Step 4: Replace the history GoRoute placeholder**

Replace the existing `GoRoute` for `'history'` with:

```dart
GoRoute(
  path: 'history',
  name: invoiceHistoryName,
  builder: (context, state) {
    return BlocProvider(
      create: (_) => GetIt.instance<InvoiceListBloc>()
        ..add(const FetchInvoicesEvent()),
      child: const InvoiceListPage(),
    );
  },
  routes: [
    GoRoute(
      path: ':id',
      name: invoiceDetailName,
      builder: (context, state) {
        final invoiceId = state.pathParameters['id']!;
        return BlocProvider(
          create: (_) => GetIt.instance<InvoiceDetailBloc>()
            ..add(FetchInvoiceEvent(invoiceId)),
          child: InvoiceDetailPage(invoiceId: invoiceId),
        );
      },
    ),
  ],
),
```

> **Note:** BLoC creation triggers the initial fetch event via cascade (`..add()`), so the page's `initState` doesn't need to dispatch it. This is a common Go Router + BLoC pattern.

- [ ] **Step 5: Add necessary event imports**

```dart
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
```

- [ ] **Step 6: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/routes/invoice_routes.dart`

Expected: May warn about missing pages (created in next tasks). That's OK.

- [ ] **Step 7: Commit**

```bash
git add lib/features/feature_invoice/routes/invoice_routes.dart
git commit -m "feat(invoice): add routes for invoice list and detail pages"
```

---

## Phase 6: UI - InvoiceListPage

### Task 10: Create InvoiceListPage with responsive master-detail layout

**Files:**
- Create: `lib/features/feature_invoice/presentation/pages/invoice_list_page.dart`

- [ ] **Step 1: Create the file with responsive layout structure**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_state.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_state.dart';

class InvoiceListPage extends StatelessWidget {
  const InvoiceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceListBloc, InvoiceListState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;

            return Scaffold(
              appBar: AppBar(title: const Text('Invoices')),
              body: switch (state) {
                InvoiceListInitial() ||
                InvoiceListLoading() =>
                  const Center(child: CircularProgressIndicator()),
                InvoiceListError(:final failure) => _ErrorView(
                    message: failure.message,
                    onRetry: () => context
                        .read<InvoiceListBloc>()
                        .add(const FetchInvoicesEvent()),
                  ),
                InvoiceListLoaded(:final invoices) when invoices.isEmpty =>
                  const _EmptyView(),
                InvoiceListLoaded() when isWide =>
                  _TabletLayout(state: state as InvoiceListLoaded),
                InvoiceListLoaded() =>
                  _MobileLayout(state: state as InvoiceListLoaded),
              },
            );
          },
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('No invoices yet'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.goNamed('issue_invoice'),
            child: const Text('Create Invoice'),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error: $message'),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.state});

  final InvoiceListLoaded state;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: state.invoices.length,
      itemBuilder: (context, index) {
        final invoice = state.invoices[index];
        return _InvoiceCard(
          invoice: invoice,
          onTap: () => context.goNamed(
            'invoice_detail',
            pathParameters: {'id': invoice.id},
          ),
        );
      },
    );
  }
}

class _TabletLayout extends StatelessWidget {
  const _TabletLayout({required this.state});

  final InvoiceListLoaded state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 320,
          child: ListView.builder(
            itemCount: state.invoices.length,
            itemBuilder: (context, index) {
              final invoice = state.invoices[index];
              return _InvoiceListTile(
                invoice: invoice,
                isSelected: state.selectedInvoiceId == invoice.id,
                onTap: () => context
                    .read<InvoiceListBloc>()
                    .add(SelectInvoiceEvent(invoice.id)),
              );
            },
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: state.selectedInvoiceId != null
              ? _InlineDetailPanel(invoiceId: state.selectedInvoiceId!)
              : const Center(child: Text('Select an invoice')),
        ),
      ],
    );
  }
}

class _InlineDetailPanel extends StatelessWidget {
  const _InlineDetailPanel({required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(invoiceId),
      create: (_) => GetIt.instance<InvoiceDetailBloc>()
        ..add(FetchInvoiceEvent(invoiceId)),
      child: BlocBuilder<InvoiceDetailBloc, InvoiceDetailState>(
        builder: (context, state) {
          return switch (state) {
            InvoiceDetailInitial() ||
            InvoiceDetailLoading() =>
              const Center(child: CircularProgressIndicator()),
            InvoiceDetailLoaded(:final invoice) ||
            InvoiceDetailActionInProgress(:final invoice) ||
            InvoiceDetailActionSuccess(:final invoice) =>
              _InvoiceDetailContent(invoice: invoice),
            InvoiceDetailError(:final failure) =>
              Center(child: Text('Error: ${failure.message}')),
          };
        },
      ),
    );
  }
}

class _InvoiceDetailContent extends StatelessWidget {
  const _InvoiceDetailContent({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invoice ${invoice.id.substring(0, 8)}...',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Date: ${_formatDate(invoice.issuedAt)}'),
          Text('Status: ${invoice.status.name}'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          ...invoice.lineItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item.description)),
                  Text('x${item.quantity}'),
                  const SizedBox(width: 16),
                  Text('${item.totalPrice.toStringAsFixed(2)} €'),
                ],
              ),
            ),
          ),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '${invoice.totalAmount.toStringAsFixed(2)} €',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final Invoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text('Invoice ${invoice.id.substring(0, 8)}...'),
        subtitle: Text(_formatDate(invoice.issuedAt)),
        trailing: Text(
          '${invoice.totalAmount.toStringAsFixed(2)} €',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        onTap: onTap,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class _InvoiceListTile extends StatelessWidget {
  const _InvoiceListTile({
    required this.invoice,
    required this.isSelected,
    required this.onTap,
  });

  final Invoice invoice;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
      title: Text('Invoice ${invoice.id.substring(0, 8)}...'),
      subtitle: Text(_formatDate(invoice.issuedAt)),
      trailing: Text(
        '${invoice.totalAmount.toStringAsFixed(2)} €',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onTap: onTap,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
```

> **Key changes vs. original plan:**
> - Uses Dart 3 `switch` expressions instead of `whenOrNull` — type-safe, all states handled
> - Uses `€` instead of `$` (Spain POS)
> - Tablet detail panel creates its own `InvoiceDetailBloc` with `ValueKey` to re-fetch when selection changes
> - Extracted reusable private widgets for clarity

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/presentation/pages/invoice_list_page.dart`

Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add lib/features/feature_invoice/presentation/pages/invoice_list_page.dart
git commit -m "feat(invoice): add InvoiceListPage with responsive master-detail layout"
```

---

## Phase 7: UI - InvoiceDetailPage

### Task 11: Create InvoiceDetailPage (mobile full-screen detail view)

**Files:**
- Create: `lib/features/feature_invoice/presentation/pages/invoice_detail_page.dart`

- [ ] **Step 1: Create the file with full-screen detail view**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_state.dart';

/// Full-screen invoice detail page used on mobile.
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
        listener: (context, state) {
          if (state is InvoiceDetailActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            InvoiceDetailInitial() ||
            InvoiceDetailLoading() =>
              const Center(child: CircularProgressIndicator()),
            InvoiceDetailLoaded(:final invoice) ||
            InvoiceDetailActionSuccess(:final invoice) =>
              _DetailBody(invoice: invoice),
            InvoiceDetailActionInProgress(:final invoice) =>
              Stack(
                children: [
                  _DetailBody(invoice: invoice),
                  const Center(child: CircularProgressIndicator()),
                ],
              ),
            InvoiceDetailError(:final failure) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${failure.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<InvoiceDetailBloc>()
                          .add(FetchInvoiceEvent(invoiceId)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
          };
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Invoice ${invoice.id.substring(0, 8)}...',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Date: ${_formatDate(invoice.issuedAt)}'),
          Text('Status: ${invoice.status.name}'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          // Line items
          Text('Line Items', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...invoice.lineItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item.description)),
                  Text('x${item.quantity}'),
                  const SizedBox(width: 16),
                  Text('${item.totalPrice.toStringAsFixed(2)} €'),
                ],
              ),
            ),
          ),
          const Divider(),
          const SizedBox(height: 8),
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '${invoice.totalAmount.toStringAsFixed(2)} €',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Action buttons
          if (invoice.status != InvoiceStatus.cancelled) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context
                    .read<InvoiceDetailBloc>()
                    .add(const ExportToPdfEvent()),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Export to PDF'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmVoid(context),
                icon: const Icon(Icons.block),
                label: const Text('Void Invoice'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _confirmVoid(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Void Invoice?'),
        content: const Text(
          'This action cannot be undone. The invoice will be marked as cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context
                  .read<InvoiceDetailBloc>()
                  .add(const VoidInvoiceDetailEvent());
            },
            child: const Text('Void'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
```

> **Key changes vs. original plan:**
> - Uses `BlocConsumer` — listener for snackbars, builder for UI
> - Uses Dart 3 `switch` expressions (type-safe, all states handled)
> - Void action has a confirmation dialog (critical for invoicing — can't undo)
> - Hides actions when invoice is already cancelled
> - Shows loading overlay during actions (user sees the invoice + spinner)
> - Uses `€` currency

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/presentation/pages/invoice_detail_page.dart`

Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add lib/features/feature_invoice/presentation/pages/invoice_detail_page.dart
git commit -m "feat(invoice): add InvoiceDetailPage with full-screen detail view"
```

---

## Phase 8: Testing

### Task 12: Write unit tests for use cases and BLoCs

**Files:**
- Create: `test/features/feature_invoice/domain/usecases/get_invoices_use_case_test.dart`
- Create: `test/features/feature_invoice/presentation/bloc/invoice_list_bloc_test.dart`

- [ ] **Step 1: Create GetInvoicesUseCase test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

void main() {
  late GetInvoicesUseCase useCase;
  late MockInvoiceRepository mockRepository;

  setUp(() {
    mockRepository = MockInvoiceRepository();
    useCase = GetInvoicesUseCase(mockRepository);
  });

  test('should return list of invoices from repository', () async {
    // Arrange
    const params = GetInvoicesParams();
    final invoices = <Invoice>[];

    when(() => mockRepository.getInvoices(
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          statuses: any(named: 'statuses'),
        )).thenAnswer((_) async => Right(invoices));

    // Act
    final result = await useCase(params);

    // Assert
    expect(result, Right<Failure, List<Invoice>>(invoices));
    verify(() => mockRepository.getInvoices(
          startDate: null,
          endDate: null,
          statuses: const [],
        )).called(1);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    const params = GetInvoicesParams();

    when(() => mockRepository.getInvoices(
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          statuses: any(named: 'statuses'),
        )).thenAnswer((_) async => const Left(CacheFailure('db error')));

    // Act
    final result = await useCase(params);

    // Assert
    expect(result.isLeft(), true);
  });
}
```

> **Uses `mocktail` instead of `mockito`** — no codegen required, Dart-native null safety support. If the project uses `mockito`, adjust accordingly.

- [ ] **Step 2: Run tests**

Run: `flutter test test/features/feature_invoice/domain/usecases/get_invoices_use_case_test.dart`

Expected: Tests pass.

- [ ] **Step 3: Commit**

```bash
git add test/features/feature_invoice/
git commit -m "test(invoice): add unit tests for GetInvoicesUseCase"
```

---

## Phase 9: Final Verification & Integration

### Task 13: Run the complete app and verify all functionality

- [ ] **Step 1: Run build_runner to ensure all generated code is up to date**

Run: `dart run build_runner build --delete-conflicting-outputs`

Expected: All `.freezed.dart` and `.g.dart` files are generated.

- [ ] **Step 2: Run flutter analyze on the entire project**

Run: `flutter analyze`

Expected: No errors.

- [ ] **Step 3: Run all tests**

Run: `flutter test`

Expected: All tests pass.

- [ ] **Step 4: Verify navigation flow manually**

- Open the app
- Navigate to `/invoice/history`
- Verify InvoiceListPage loads
- On mobile: tap an invoice → verify InvoiceDetailPage opens
- On tablet: tap an invoice → verify inline detail panel shows

- [ ] **Step 5: Final commit (if any cleanup needed)**

```bash
git add -A
git commit -m "feat: complete invoice list feature with responsive master-detail layout"
```

---

## Summary

This plan implements a full invoice list feature with:

- **Data Layer**: DAO filtering queries + Repository methods (getInvoices, getInvoiceById, voidInvoice, exportInvoiceToPdf)
- **Domain Layer**: 4 use cases (GetInvoices, GetInvoice, Void, Export)
- **Presentation Layer**: 2 BLoCs (InvoiceListBloc, InvoiceDetailBloc) + 2 Pages
- **Routing**: Updated routes for list and detail navigation with BLoC provision
- **DI**: All services registered in GetIt (factory pattern for BLoCs)
- **Responsive UI**: Master-detail split on tablet (≥600dp), full-screen nav on mobile
- **Testing**: Unit tests for use cases
- **Error Handling**: Proper error states, retry logic, confirmation dialogs

**Removed from original plan (YAGNI):**
- `UpdateInvoiceUseCase` — draft editing is a future feature
- `EditLineItemEvent`, `SaveDraftEvent`, `IssueInvoiceEvent` in detail bloc
- Freezed for simple param classes

**Next steps (after implementation):**
- Add date/status filter UI components (filter chips, date picker)
- Implement PDF export functionality (integrate pdf package)
- Implement print/receipt functionality
- Add edit functionality for draft invoices
- Enhance Verifactu hash chain display
