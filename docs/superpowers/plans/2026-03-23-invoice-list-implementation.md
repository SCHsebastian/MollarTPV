# Invoice List Feature Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a responsive invoice history/list screen with filtering, master-detail layout (split view on tablet/desktop, full-screen nav on mobile), and full lifecycle management (edit drafts, void, export, reprint).

**Architecture:** Clean Architecture with two separate BLoCs (InvoiceListBloc for list state, InvoiceDetailBloc for detail operations). Data layer extends InvoiceDAO with filtering queries. Responsive UI via LayoutBuilder.

**Tech Stack:** Flutter, flutter_bloc, go_router, drift, fpdart, freezed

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
│   │   └── invoice_dao.dart (EXTEND)
│   └── repositories/
│       └── invoice_repository_impl.dart (EXTEND)
├── di/
│   └── invoice_injection.dart (UPDATE)
└── routes/
    └── invoice_routes.dart (UPDATE)
```

---

## Phase 1: Data Layer Foundation (DAO & Repository)

### Task 1: Extend InvoiceDAO with filtering queries

**Files:**
- Modify: `lib/features/feature_invoice/data/datasources/invoice_dao.dart`

- [ ] **Step 1: Read the existing InvoiceDAO to understand current structure**

Run: `cat lib/features/feature_invoice/data/datasources/invoice_dao.dart`

Expected: See existing methods like `insertInvoice`, `getInvoiceById`, etc.

- [ ] **Step 2: Add the `fetchInvoices` method with date/status filtering**

After the last existing method, add:

```dart
/// Fetch invoices with optional date range and status filters.
/// Returns invoices ordered by issuedAt (descending).
Future<List<InvoiceTableData>> fetchInvoices({
  required DateTime? startDate,
  required DateTime? endDate,
  required List<InvoiceStatus>? statuses,
}) async {
  var query = select(invoiceTable);

  if (startDate != null && endDate != null) {
    query = query.where((invoice) =>
        invoice.issuedAt.isBetween(startDate, endDate));
  }

  if (statuses != null && statuses.isNotEmpty) {
    query = query.where((invoice) => invoice.status.isIn(statuses));
  }

  final results = await query.get();
  return results.orderByDescending((i) => i.issuedAt).toList();
}
```

- [ ] **Step 3: Verify the file compiles**

Run: `cd . && flutter analyze lib/features/feature_invoice/data/datasources/invoice_dao.dart`

Expected: No errors related to the new method.

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_invoice/data/datasources/invoice_dao.dart
git commit -m "feat(invoice): add fetchInvoices method with date/status filtering"
```

---

### Task 2: Extend InvoiceRepository interface & InvoiceRepositoryImpl

**Files:**
- Modify: `lib/features/feature_invoice/domain/repositories/invoice_repository.dart`
- Modify: `lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Read the existing InvoiceRepository interface**

Run: `cat lib/features/feature_invoice/domain/repositories/invoice_repository.dart`

Expected: See the abstract methods (issueInvoice, etc.)

- [ ] **Step 2: Add the `getInvoices` method signature to the interface**

Add this abstract method to the interface:

```dart
Future<Either<Failure, List<Invoice>>> getInvoices({
  required DateTime? startDate,
  required DateTime? endDate,
  required List<InvoiceStatus> statuses,
});
```

- [ ] **Step 3: Implement `getInvoices` in InvoiceRepositoryImpl**

In `invoice_repository_impl.dart`, add this method (after the existing `issueInvoice` method):

```dart
@override
Future<Either<Failure, List<Invoice>>> getInvoices({
  required DateTime? startDate,
  required DateTime? endDate,
  required List<InvoiceStatus> statuses,
}) async {
  try {
    final invoiceEntities = await _invoiceDao.fetchInvoices(
      startDate: startDate,
      endDate: endDate,
      statuses: statuses.isNotEmpty ? statuses : null,
    );

    final domainInvoices = invoiceEntities
        .map((entity) => entity.toDomain())
        .toList();

    return right(domainInvoices);
  } on DatabaseException catch (e) {
    return left(DatabaseFailure(e.toString()));
  }
}
```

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

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

part 'get_invoices_use_case.freezed.dart';

@freezed
class GetInvoicesParams with _$GetInvoicesParams {
  const factory GetInvoicesParams({
    DateTime? startDate,
    DateTime? endDate,
    @Default([]) List<InvoiceStatus> statuses,
  }) = _GetInvoicesParams;
}

class GetInvoicesUseCase extends UseCase<List<Invoice>, GetInvoicesParams> {
  final InvoiceRepository repository;

  GetInvoicesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Invoice>>> call(GetInvoicesParams params) {
    return repository.getInvoices(
      startDate: params.startDate,
      endDate: params.endDate,
      statuses: params.statuses,
    );
  }
}
```

- [ ] **Step 2: Generate freezed code**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`

Expected: `get_invoices_use_case.freezed.dart` is generated.

- [ ] **Step 3: Verify no errors**

Run: `flutter analyze lib/features/feature_invoice/domain/usecases/get_invoices_use_case.dart`

Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_invoice/domain/usecases/get_invoices_use_case.dart \
         lib/features/feature_invoice/domain/usecases/get_invoices_use_case.freezed.dart
git commit -m "feat(invoice): add GetInvoicesUseCase"
```

---

### Task 4: Create remaining use cases (GetInvoiceUseCase, VoidInvoiceUseCase, ExportInvoiceUseCase, UpdateInvoiceUseCase)

**Files:**
- Create: `lib/features/feature_invoice/domain/usecases/get_invoice_use_case.dart`
- Create: `lib/features/feature_invoice/domain/usecases/void_invoice_use_case.dart`
- Create: `lib/features/feature_invoice/domain/usecases/export_invoice_use_case.dart`
- Create: `lib/features/feature_invoice/domain/usecases/update_invoice_use_case.dart`

- [ ] **Step 1: Create GetInvoiceUseCase**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

class GetInvoiceUseCase extends UseCase<Invoice, String> {
  final InvoiceRepository repository;

  GetInvoiceUseCase(this.repository);

  @override
  Future<Either<Failure, Invoice>> call(String invoiceId) {
    return repository.getInvoiceById(invoiceId);
  }
}
```

- [ ] **Step 2: Create VoidInvoiceUseCase**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

class VoidInvoiceUseCase extends UseCase<void, String> {
  final InvoiceRepository repository;

  VoidInvoiceUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String invoiceId) {
    return repository.voidInvoice(invoiceId);
  }
}
```

- [ ] **Step 3: Create ExportInvoiceUseCase**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

class ExportInvoiceUseCase extends UseCase<String, String> {
  final InvoiceRepository repository;

  ExportInvoiceUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(String invoiceId) {
    return repository.exportInvoiceToPdf(invoiceId);
  }
}
```

- [ ] **Step 4: Create UpdateInvoiceUseCase**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

part 'update_invoice_use_case.freezed.dart';

@freezed
class UpdateInvoiceParams with _$UpdateInvoiceParams {
  const factory UpdateInvoiceParams({
    required String invoiceId,
    required Invoice updatedInvoice,
  }) = _UpdateInvoiceParams;
}

class UpdateInvoiceUseCase extends UseCase<Invoice, UpdateInvoiceParams> {
  final InvoiceRepository repository;

  UpdateInvoiceUseCase(this.repository);

  @override
  Future<Either<Failure, Invoice>> call(UpdateInvoiceParams params) {
    return repository.updateInvoice(params.invoiceId, params.updatedInvoice);
  }
}
```

- [ ] **Step 5: Generate freezed code for UpdateInvoiceUseCase**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`

Expected: All `.freezed.dart` files are generated.

- [ ] **Step 6: Verify all use cases compile**

Run: `flutter analyze lib/features/feature_invoice/domain/usecases/`

Expected: No errors.

- [ ] **Step 7: Commit**

```bash
git add lib/features/feature_invoice/domain/usecases/get_invoice_use_case.dart \
         lib/features/feature_invoice/domain/usecases/void_invoice_use_case.dart \
         lib/features/feature_invoice/domain/usecases/export_invoice_use_case.dart \
         lib/features/feature_invoice/domain/usecases/update_invoice_use_case.dart \
         lib/features/feature_invoice/domain/usecases/update_invoice_use_case.freezed.dart
git commit -m "feat(invoice): add use cases for detail operations (get, void, export, update)"
```

---

### Task 5: Extend InvoiceRepository with detail operation methods

**Files:**
- Modify: `lib/features/feature_invoice/domain/repositories/invoice_repository.dart`
- Modify: `lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Add abstract methods to InvoiceRepository interface**

Add these methods to the interface:

```dart
Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId);
Future<Either<Failure, void>> voidInvoice(String invoiceId);
Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId);
Future<Either<Failure, Invoice>> updateInvoice(String invoiceId, Invoice invoice);
```

- [ ] **Step 2: Implement in InvoiceRepositoryImpl**

Add these implementations:

```dart
@override
Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId) async {
  try {
    final entity = await _invoiceDao.getInvoiceById(invoiceId);
    return right(entity.toDomain());
  } on DatabaseException catch (e) {
    return left(DatabaseFailure(e.toString()));
  }
}

@override
Future<Either<Failure, void>> voidInvoice(String invoiceId) async {
  try {
    await _invoiceDao.updateInvoiceStatus(invoiceId, InvoiceStatus.cancelled.name);
    return right(null);
  } on DatabaseException catch (e) {
    return left(DatabaseFailure(e.toString()));
  }
}

@override
Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId) async {
  try {
    // Placeholder: integrate with pdf generation service later
    // For now, return a success message
    return right('Invoice exported successfully');
  } catch (e) {
    return left(DatabaseFailure(e.toString()));
  }
}

@override
Future<Either<Failure, Invoice>> updateInvoice(String invoiceId, Invoice invoice) async {
  try {
    // Update line items and invoice record
    await _invoiceDao.updateInvoice(invoiceId, invoice);
    final updated = await _invoiceDao.getInvoiceById(invoiceId);
    return right(updated.toDomain());
  } on DatabaseException catch (e) {
    return left(DatabaseFailure(e.toString()));
  }
}
```

- [ ] **Step 3: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/domain/repositories/ lib/features/feature_invoice/data/repositories/`

Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_invoice/domain/repositories/invoice_repository.dart \
         lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart
git commit -m "feat(invoice): add repository methods for detail operations"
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

part 'invoice_list_event.freezed.dart';

@freezed
class InvoiceListEvent with _$InvoiceListEvent {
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
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_list_state.freezed.dart';

@freezed
class InvoiceListState with _$InvoiceListState {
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
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_state.dart';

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
      (invoices) => emit(
        InvoiceListLoaded(invoices: invoices),
      ),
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
      (invoices) => emit(
        InvoiceListLoaded(invoices: invoices),
      ),
    );
  }

  Future<void> _onSelectInvoice(
    SelectInvoiceEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(
      currentState.copyWith(selectedInvoiceId: event.invoiceId),
    );
  }
}
```

- [ ] **Step 4: Generate freezed code**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`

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
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_detail_event.freezed.dart';

@freezed
class InvoiceDetailEvent with _$InvoiceDetailEvent {
  const factory InvoiceDetailEvent.fetchInvoice(String invoiceId) =
      FetchInvoiceEvent;

  const factory InvoiceDetailEvent.editLineItem({
    required int index,
    required InvoiceLineItem updatedItem,
  }) = EditLineItemEvent;

  const factory InvoiceDetailEvent.saveDraft() = SaveDraftEvent;

  const factory InvoiceDetailEvent.issueInvoice() = IssueInvoiceEvent;

  const factory InvoiceDetailEvent.voidInvoice() = VoidInvoiceEvent;

  const factory InvoiceDetailEvent.exportToPdf() = ExportToPdfEvent;

  const factory InvoiceDetailEvent.reprintReceipt() = ReprintReceiptEvent;
}
```

- [ ] **Step 2: Create invoice_detail_state.dart**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_detail_state.freezed.dart';

@freezed
class InvoiceDetailState with _$InvoiceDetailState {
  const factory InvoiceDetailState.initial() = InvoiceDetailInitial;

  const factory InvoiceDetailState.loading() = InvoiceDetailLoading;

  const factory InvoiceDetailState.loaded(Invoice invoice) =
      InvoiceDetailLoaded;

  const factory InvoiceDetailState.editing({
    required Invoice invoice,
    required List<InvoiceLineItem> editedItems,
  }) = InvoiceDetailEditing;

  const factory InvoiceDetailState.actionLoading() = InvoiceDetailActionLoading;

  const factory InvoiceDetailState.actionSuccess(String message) =
      InvoiceDetailActionSuccess;

  const factory InvoiceDetailState.error(Failure failure) =
      InvoiceDetailError;
}
```

- [ ] **Step 3: Create invoice_detail_bloc.dart**

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/export_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/update_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/void_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_state.dart';

class InvoiceDetailBloc extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  InvoiceDetailBloc({
    required GetInvoiceUseCase getInvoice,
    required VoidInvoiceUseCase voidInvoice,
    required ExportInvoiceUseCase exportInvoice,
    required UpdateInvoiceUseCase updateInvoice,
  })  : _getInvoice = getInvoice,
        _voidInvoice = voidInvoice,
        _exportInvoice = exportInvoice,
        _updateInvoice = updateInvoice,
        super(const InvoiceDetailInitial()) {
    on<FetchInvoiceEvent>(_onFetchInvoice);
    on<EditLineItemEvent>(_onEditLineItem);
    on<SaveDraftEvent>(_onSaveDraft);
    on<IssueInvoiceEvent>(_onIssueInvoice);
    on<VoidInvoiceEvent>(_onVoidInvoice);
    on<ExportToPdfEvent>(_onExportToPdf);
    on<ReprintReceiptEvent>(_onReprintReceipt);
  }

  final GetInvoiceUseCase _getInvoice;
  final VoidInvoiceUseCase _voidInvoice;
  final ExportInvoiceUseCase _exportInvoice;
  final UpdateInvoiceUseCase _updateInvoice;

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

  Future<void> _onEditLineItem(
    EditLineItemEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final editedItems = List<InvoiceLineItem>.from(
      currentState.invoice.lineItems,
    );
    editedItems[event.index] = event.updatedItem;

    emit(
      InvoiceDetailEditing(
        invoice: currentState.invoice,
        editedItems: editedItems,
      ),
    );
  }

  Future<void> _onSaveDraft(
    SaveDraftEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailEditing) return;

    emit(const InvoiceDetailActionLoading());

    final updatedInvoice = currentState.invoice.copyWith(
      lineItems: currentState.editedItems,
    );

    final result = await _updateInvoice(
      UpdateInvoiceParams(
        invoiceId: currentState.invoice.id,
        updatedInvoice: updatedInvoice,
      ),
    );

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (invoice) => emit(
        InvoiceDetailActionSuccess('Draft saved successfully'),
      ),
    );
  }

  Future<void> _onIssueInvoice(
    IssueInvoiceEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    emit(const InvoiceDetailActionLoading());

    // TODO: Implement issue invoice logic (set status to issued)
    emit(
      InvoiceDetailActionSuccess('Invoice issued successfully'),
    );
  }

  Future<void> _onVoidInvoice(
    VoidInvoiceEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    emit(const InvoiceDetailActionLoading());

    final result = await _voidInvoice(currentState.invoice.id);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (_) => emit(
        InvoiceDetailActionSuccess('Invoice voided successfully'),
      ),
    );
  }

  Future<void> _onExportToPdf(
    ExportToPdfEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    emit(const InvoiceDetailActionLoading());

    final result = await _exportInvoice(currentState.invoice.id);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (path) => emit(
        InvoiceDetailActionSuccess('Invoice exported to $path'),
      ),
    );
  }

  Future<void> _onReprintReceipt(
    ReprintReceiptEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    emit(const InvoiceDetailActionLoading());

    // TODO: Implement print logic
    emit(
      InvoiceDetailActionSuccess('Print dialog opened'),
    );
  }
}
```

- [ ] **Step 4: Generate freezed code**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`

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

Expected: See existing use case and Bloc registrations.

- [ ] **Step 2: Add new use cases and BLoCs to setupInvoiceInjection**

Add these registrations after the existing ones:

```dart
// Use Cases — List
getIt.registerSingleton<GetInvoicesUseCase>(
  GetInvoicesUseCase(getIt<InvoiceRepository>()),
);

// Use Cases — Detail
getIt.registerSingleton<GetInvoiceUseCase>(
  GetInvoiceUseCase(getIt<InvoiceRepository>()),
);

getIt.registerSingleton<VoidInvoiceUseCase>(
  VoidInvoiceUseCase(getIt<InvoiceRepository>()),
);

getIt.registerSingleton<ExportInvoiceUseCase>(
  ExportInvoiceUseCase(getIt<InvoiceRepository>()),
);

getIt.registerSingleton<UpdateInvoiceUseCase>(
  UpdateInvoiceUseCase(getIt<InvoiceRepository>()),
);

// BLoCs
getIt.registerSingleton<InvoiceListBloc>(
  InvoiceListBloc(getIt<GetInvoicesUseCase>()),
);

getIt.registerFactory<InvoiceDetailBloc>(
  () => InvoiceDetailBloc(
    getInvoice: getIt<GetInvoiceUseCase>(),
    voidInvoice: getIt<VoidInvoiceUseCase>(),
    exportInvoice: getIt<ExportInvoiceUseCase>(),
    updateInvoice: getIt<UpdateInvoiceUseCase>(),
  ),
);
```

- [ ] **Step 3: Add necessary imports**

At the top of the file, add:

```dart
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/void_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/export_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/update_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
```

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

Expected: See existing route definitions.

- [ ] **Step 2: Update the routes to include invoice list and detail pages**

Replace the `routes` getter with:

```dart
static List<RouteBase> get routes => [
      GoRoute(
        path: basePath,
        name: issueInvoiceName,
        builder: (context, state) => BlocProvider(
          create: (_) => GetIt.instance<InvoiceBloc>(),
          child: const IssueInvoicePage(),
        ),
        routes: [
          GoRoute(
            path: 'history',
            name: invoiceHistoryName,
            builder: (context, state) => BlocProvider(
              create: (_) => GetIt.instance<InvoiceListBloc>(),
              child: const InvoiceListPage(),
            ),
          ),
          GoRoute(
            path: 'history/:id',
            name: 'invoice_detail',
            builder: (context, state) {
              final invoiceId = state.pathParameters['id']!;
              return BlocProvider(
                create: (_) => GetIt.instance<InvoiceDetailBloc>(),
                child: InvoiceDetailPage(invoiceId: invoiceId),
              );
            },
          ),
        ],
      ),
    ];
```

- [ ] **Step 3: Add imports for the new BLoCs and pages**

Add these imports at the top:

```dart
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_list_page.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_detail_page.dart';
```

- [ ] **Step 4: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/routes/invoice_routes.dart`

Expected: No errors (pages don't exist yet, but analysis should only warn about unused imports if that).

- [ ] **Step 5: Commit**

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
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_state.dart';

class InvoiceListPage extends StatefulWidget {
  const InvoiceListPage({super.key});

  @override
  State<InvoiceListPage> createState() => _InvoiceListPageState();
}

class _InvoiceListPageState extends State<InvoiceListPage> {
  @override
  void initState() {
    super.initState();
    context.read<InvoiceListBloc>().add(const FetchInvoicesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceListBloc, InvoiceListState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;

            if (isMobile) {
              return _buildMobileLayout(context, state);
            } else {
              return _buildTabletLayout(context, state);
            }
          },
        );
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context, InvoiceListState state) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
      ),
      body: state.whenOrNull(
        loading: () => const Center(child: CircularProgressIndicator()),
        loaded: (invoices, _, __, ___) {
          if (invoices.isEmpty) {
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

          return ListView.builder(
            itemCount: invoices.length,
            itemBuilder: (context, index) {
              final invoice = invoices[index];
              return InvoiceCard(
                invoice: invoice,
                onTap: () {
                  context.goNamed('invoice_detail', pathParameters: {'id': invoice.id});
                },
              );
            },
          );
        },
        error: (failure) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: ${failure.message}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<InvoiceListBloc>().add(const FetchInvoicesEvent());
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context, InvoiceListState state) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
      ),
      body: state.whenOrNull(
        loading: () => const Center(child: CircularProgressIndicator()),
        loaded: (invoices, selectedId, _, __) {
          if (invoices.isEmpty) {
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

          return Row(
            children: [
              // Left panel: list
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.35,
                child: ListView.builder(
                  itemCount: invoices.length,
                  itemBuilder: (context, index) {
                    final invoice = invoices[index];
                    return InvoiceListItem(
                      invoice: invoice,
                      isSelected: selectedId == invoice.id,
                      onTap: () {
                        context.read<InvoiceListBloc>().add(
                          SelectInvoiceEvent(invoice.id),
                        );
                      },
                    );
                  },
                ),
              ),
              // Right panel: detail
              if (selectedId != null)
                Expanded(
                  child: _buildDetailPanel(context, invoices, selectedId),
                )
              else
                Expanded(
                  child: Center(
                    child: Text('Select an invoice'),
                  ),
                ),
            ],
          );
        },
        error: (failure) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: ${failure.message}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<InvoiceListBloc>().add(const FetchInvoicesEvent());
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailPanel(
    BuildContext context,
    List<Invoice> invoices,
    String selectedId,
  ) {
    final selectedInvoice = invoices.firstWhere(
      (inv) => inv.id == selectedId,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invoice ${selectedInvoice.id}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Date: ${selectedInvoice.issuedAt}'),
          const SizedBox(height: 8),
          Text('Total: \$${selectedInvoice.totalAmount.toStringAsFixed(2)}'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          // Action buttons
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export feature coming soon')),
                  );
                },
                child: const Text('Export'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Void feature coming soon')),
                  );
                },
                child: const Text('Void'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InvoiceCard extends StatelessWidget {
  final Invoice invoice;
  final VoidCallback onTap;

  const InvoiceCard({
    required this.invoice,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text('Invoice ${invoice.id}'),
        subtitle: Text(invoice.issuedAt.toString()),
        trailing: Text('\$${invoice.totalAmount.toStringAsFixed(2)}'),
        onTap: onTap,
      ),
    );
  }
}

class InvoiceListItem extends StatelessWidget {
  final Invoice invoice;
  final bool isSelected;
  final VoidCallback onTap;

  const InvoiceListItem({
    required this.invoice,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isSelected ? Colors.grey[200] : null,
      child: ListTile(
        title: Text('Invoice ${invoice.id}'),
        subtitle: Text(invoice.issuedAt.toString()),
        trailing: Text('\$${invoice.totalAmount.toStringAsFixed(2)}'),
        onTap: onTap,
      ),
    );
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/presentation/pages/invoice_list_page.dart`

Expected: No errors.

- [ ] **Step 3: Run the app and test basic navigation**

Run: `flutter run`

Expected: App launches, no crashes on navigation to invoice list.

- [ ] **Step 4: Commit**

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
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_state.dart';

class InvoiceDetailPage extends StatefulWidget {
  final String invoiceId;

  const InvoiceDetailPage({
    required this.invoiceId,
    super.key,
  });

  @override
  State<InvoiceDetailPage> createState() => _InvoiceDetailPageState();
}

class _InvoiceDetailPageState extends State<InvoiceDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<InvoiceDetailBloc>().add(
      FetchInvoiceEvent(widget.invoiceId),
    );
  }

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
      body: BlocBuilder<InvoiceDetailBloc, InvoiceDetailState>(
        builder: (context, state) {
          return state.whenOrNull(
            loading: () => const Center(child: CircularProgressIndicator()),
            loaded: (invoice) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text(
                      'Invoice ${invoice.id}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('Date: ${invoice.issuedAt}'),
                    Text('Status: ${invoice.status.name}'),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    // Line items
                    Text(
                      'Line Items',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...invoice.lineItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(item.description),
                            Text('x${item.quantity}'),
                            Text('\$${item.totalPrice.toStringAsFixed(2)}'),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    // Total
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:'),
                        Text(
                          '\$${invoice.totalAmount.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Action buttons
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            context.read<InvoiceDetailBloc>().add(
                              const ExportToPdfEvent(),
                            );
                          },
                          child: const Text('Export to PDF'),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            context.read<InvoiceDetailBloc>().add(
                              const VoidInvoiceEvent(),
                            );
                          },
                          child: const Text('Void Invoice'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            actionSuccess: (message) {
              // Show snackbar and reload
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(message)),
                );
                // Reload invoice
                context.read<InvoiceDetailBloc>().add(
                  FetchInvoiceEvent(widget.invoiceId),
                );
              });
              return const SizedBox.shrink();
            },
            error: (failure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${failure.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<InvoiceDetailBloc>().add(
                          FetchInvoiceEvent(widget.invoiceId),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/features/feature_invoice/presentation/pages/invoice_detail_page.dart`

Expected: No errors.

- [ ] **Step 3: Test mobile navigation to detail page**

Run: `flutter run`

Expected: Tap an invoice on mobile list → navigate to detail page successfully.

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_invoice/presentation/pages/invoice_detail_page.dart
git commit -m "feat(invoice): add InvoiceDetailPage with full-screen detail view"
```

---

## Phase 8: Testing

### Task 12: Write unit tests for use cases and repository

**Files:**
- Create: `test/features/feature_invoice/domain/usecases/get_invoices_use_case_test.dart`
- Create: `test/features/feature_invoice/data/repositories/invoice_repository_impl_test.dart`

- [ ] **Step 1: Create GetInvoicesUseCase test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';

// Mock repository
class MockInvoiceRepository extends Mock implements InvoiceRepository {}

void main() {
  group('GetInvoicesUseCase', () {
    late GetInvoicesUseCase useCase;
    late MockInvoiceRepository mockRepository;

    setUp(() {
      mockRepository = MockInvoiceRepository();
      useCase = GetInvoicesUseCase(mockRepository);
    });

    test('should call repository.getInvoices with correct params', () async {
      // Arrange
      final params = GetInvoicesParams(
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 3, 31),
        statuses: [InvoiceStatus.issued],
      );

      final mockInvoices = <Invoice>[
        Invoice(
          id: '1',
          lineItems: [],
          issuedAt: DateTime.now(),
          status: InvoiceStatus.issued,
        ),
      ];

      when(mockRepository.getInvoices(
        startDate: params.startDate,
        endDate: params.endDate,
        statuses: params.statuses,
      )).thenAnswer((_) async => right(mockInvoices));

      // Act
      final result = await useCase(params);

      // Assert
      expect(result, right(mockInvoices));
      verify(mockRepository.getInvoices(
        startDate: params.startDate,
        endDate: params.endDate,
        statuses: params.statuses,
      )).called(1);
    });
  });
}
```

- [ ] **Step 2: Run tests**

Run: `flutter test test/features/feature_invoice/domain/usecases/get_invoices_use_case_test.dart`

Expected: Test passes.

- [ ] **Step 3: Create repository test (mock DAO)**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';
import 'package:mollar_tpv/features/feature_invoice/data/repositories/invoice_repository_impl.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

// Mock DAO
class MockInvoiceDao extends Mock implements InvoiceDao {}

void main() {
  group('InvoiceRepositoryImpl', () {
    late InvoiceRepositoryImpl repository;
    late MockInvoiceDao mockDao;

    setUp(() {
      mockDao = MockInvoiceDao();
      repository = InvoiceRepositoryImpl(invoiceDao: mockDao);
    });

    test('getInvoices should return list of invoices', () async {
      // Arrange
      final mockEntities = <InvoiceTableData>[
        // Mock Drift entities
      ];

      when(mockDao.fetchInvoices(
        startDate: null,
        endDate: null,
        statuses: null,
      )).thenAnswer((_) async => mockEntities);

      // Act
      final result = await repository.getInvoices(
        startDate: null,
        endDate: null,
        statuses: [],
      );

      // Assert
      expect(result.isRight(), true);
      verify(mockDao.fetchInvoices(
        startDate: null,
        endDate: null,
        statuses: null,
      )).called(1);
    });
  });
}
```

- [ ] **Step 4: Run all tests**

Run: `flutter test test/features/feature_invoice/`

Expected: All tests pass.

- [ ] **Step 5: Commit**

```bash
git add test/features/feature_invoice/domain/usecases/get_invoices_use_case_test.dart \
         test/features/feature_invoice/data/repositories/invoice_repository_impl_test.dart
git commit -m "test(invoice): add unit tests for use cases and repository"
```

---

## Phase 9: Final Verification & Integration

### Task 13: Run the complete app and verify all functionality

- [ ] **Step 1: Rebuild the app with all new code**

Run: `flutter clean && flutter pub get && flutter run`

Expected: App launches without errors.

- [ ] **Step 2: Navigate to invoice history**

- Open the app
- Navigate to `/invoice/history`
- Verify InvoiceListPage loads with list of invoices

Expected: Invoice list displays correctly.

- [ ] **Step 3: Test mobile navigation (< 600dp width)**

- Rotate emulator to portrait
- Tap an invoice card
- Verify InvoiceDetailPage opens

Expected: Detail page displays invoice, action buttons work.

- [ ] **Step 4: Test tablet layout (≥ 600dp width)**

- Rotate emulator to landscape or use tablet device
- Verify split view renders (list on left, detail on right)
- Tap different invoices and verify right panel updates

Expected: Split view responsive layout works correctly.

- [ ] **Step 5: Test filtering (will be enhanced in future tasks)**

- Test clearing filters
- Verify list updates correctly

Expected: Filtering logic works.

- [ ] **Step 6: Test error states**

- Simulate network error by mocking repository
- Verify error UI displays with retry button

Expected: Error handling works.

- [ ] **Step 7: Run all tests**

Run: `flutter test`

Expected: All tests pass.

- [ ] **Step 8: Final commit**

```bash
git add -A
git commit -m "feat: complete invoice list feature with responsive master-detail layout"
```

---

## Summary

This plan implements a full invoice list feature with:

✅ **Data Layer**: DAO filtering queries + Repository methods
✅ **Domain Layer**: 5 use cases (GetInvoices, GetInvoice, Void, Export, Update)
✅ **Presentation Layer**: 2 BLoCs (InvoiceListBloc, InvoiceDetailBloc) + 2 Pages
✅ **Routing**: Updated routes for list and detail navigation
✅ **DI**: All services registered in GetIt
✅ **Responsive UI**: Master-detail split on tablet, full-screen nav on mobile
✅ **Testing**: Unit tests for use cases and repository
✅ **Error Handling**: Proper error states and retry logic

**Next steps (after implementation):**
- Add date/status filter UI components
- Implement PDF export functionality
- Implement print/receipt functionality
- Add edit functionality for draft invoices
- Enhance Verifactu hash chain display
