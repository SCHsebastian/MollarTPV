# Invoice List Feature Design

**Date:** 2026-03-23
**Feature:** Invoice History / List with Master-Detail View
**Scope:** List all invoices with filtering, responsive master-detail layout (split view on tablet/desktop, full-screen navigation on mobile), and full lifecycle management (view, edit drafts, void, export, reprint).

---

## 1. Overview

The Invoice List feature allows businesses to:
- **Search & filter** invoices by date range and status
- **View invoice details** with full line items and totals
- **Manage lifecycle**: edit drafts, void/cancel issued invoices, export to PDF, reprint receipts
- **Responsive UX**: Master-detail split view on tablet/desktop; full-screen navigation on mobile

---

## 2. Architecture

### Data Flow

```
Presentation Layer (InvoiceListPage + InvoiceListBloc)
    ↓ (calls use case)
Domain Layer (GetInvoicesUseCase)
    ↓ (calls repository)
Data Layer (InvoiceRepositoryImpl)
    ↓ (calls DAO)
Drift Database (InvoiceDAO)
```

### Component Structure

```
lib/features/feature_invoice/
├── presentation/
│   ├── bloc/
│   │   ├── invoice_list_bloc.dart (NEW)
│   │   ├── invoice_list_event.dart (NEW)
│   │   └── invoice_list_state.dart (NEW)
│   └── pages/
│       ├── invoice_list_page.dart (NEW) — responsive master-detail
│       └── invoice_detail_page.dart (NEW) — mobile full-screen detail
├── domain/
│   ├── usecases/
│   │   └── get_invoices_use_case.dart (NEW)
│   └── entities/
│       └── invoice.dart (EXISTS)
├── data/
│   ├── datasources/
│   │   └── invoice_dao.dart (EXTEND with filtering queries)
│   └── repositories/
│       └── invoice_repository_impl.dart (EXTEND getInvoices method)
└── routes/
    └── invoice_routes.dart (UPDATE routes)
```

---

## 3. Domain Layer

### GetInvoicesUseCase

**File:** `lib/features/feature_invoice/domain/usecases/get_invoices_use_case.dart`

```dart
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

---

## 4. Data Layer

### InvoiceDAO (Extend Existing)

**File:** `lib/features/feature_invoice/data/datasources/invoice_dao.dart`

Add method to filter invoices:

```dart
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

### InvoiceRepositoryImpl (Extend Existing)

**File:** `lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart`

Add method that wires DAO → domain mapping:

```dart
@override
Future<Either<Failure, List<Invoice>>> getInvoices({
  required DateTime? startDate,
  required DateTime? endDate,
  required List<InvoiceStatus>? statuses,
}) async {
  try {
    final invoiceEntities = await _invoiceDao.fetchInvoices(
      startDate: startDate,
      endDate: endDate,
      statuses: statuses,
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

---

## 5. Presentation Layer

### InvoiceListBloc

**File:** `lib/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart`

**Events:**
- `FetchInvoicesEvent()` — Load all invoices without filters
- `FilterByDateEvent(DateTimeRange range)` — Filter by date range
- `FilterByStatusEvent(List<InvoiceStatus> statuses)` — Filter by status
- `ClearFiltersEvent()` — Reset all filters
- `SelectInvoiceEvent(String invoiceId)` — Select invoice for detail panel (tablet/desktop)

**States:**
- `InvoiceListInitial` — Initial state
- `InvoiceListLoading` — Fetching invoices
- `InvoiceListLoaded(List<Invoice> invoices, String? selectedInvoiceId, DateTimeRange? dateFilter, List<InvoiceStatus> statusFilter)` — Success
- `InvoiceListError(Failure failure)` — Error

### InvoiceListPage

**File:** `lib/features/feature_invoice/presentation/pages/invoice_list_page.dart`

Responsive layout using `LayoutBuilder`:

**Mobile Layout (< 600dp width):**
- **Top section**: Collapsible filter controls (date range, status checkboxes)
- **List section**: Cards showing invoices (ID, date, total, status)
- **Tap behavior**: Navigate to `InvoiceDetailPage` with invoice ID

**Tablet/Desktop Layout (≥ 600dp width):**
- **Left panel (30-40% width)**:
  - Collapsible filter controls
  - List of invoices (cards or compact list)
  - Selected invoice highlighted
- **Right panel (60-70% width)**:
  - Detail view of selected invoice
  - Read-only section: ID, date, line items, totals, Verifactu hash
  - Editable section (only if `status == draft`): edit line items
  - Action buttons: Edit, Void, Export PDF, Reprint (visibility based on status)

**Common Features:**
- Empty state: "No invoices yet" placeholder with CTA to create invoice
- Error state: Show error message + Retry button
- Loading state: Skeleton or progress indicator

### InvoiceDetailPage

**File:** `lib/features/feature_invoice/presentation/pages/invoice_detail_page.dart`

Full-screen detail view (mobile only). Shows:
- Invoice header (ID, date, status)
- Line items table
- Totals and tax breakdown
- Verifactu hash chain proof
- Action buttons (Edit, Void, Export, Reprint)
- Back button → returns to `InvoiceListPage`

**State Management:**
- Receives invoice from route params or BLoC state
- Updates Bloc when user performs actions (void, export, etc.)

---

## 6. Routing

**File:** `lib/features/feature_invoice/routes/invoice_routes.dart`

Update route definitions:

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
              final invoiceId = state.pathParameters['id'];
              return BlocProvider(
                create: (_) => GetIt.instance<InvoiceListBloc>(),
                child: InvoiceDetailPage(invoiceId: invoiceId!),
              );
            },
          ),
        ],
      ),
    ];
```

---

## 7. State Management & Dependency Injection

### InvoiceListBloc Registration

**File:** `lib/features/feature_invoice/di/invoice_injection.dart`

```dart
void setupInvoiceInjection(GetIt getIt) {
  // Use Cases
  getIt.registerSingleton<GetInvoicesUseCase>(
    GetInvoicesUseCase(getIt<InvoiceRepository>()),
  );

  // BLoCs
  getIt.registerSingleton<InvoiceListBloc>(
    InvoiceListBloc(getIt<GetInvoicesUseCase>()),
  );

  // Existing registrations...
}
```

---

## 8. Error Handling

| Scenario | State | User Feedback |
|----------|-------|---------------|
| Database unavailable | `InvoiceListError` | Snackbar: "Failed to load invoices" + Retry button |
| No invoices found | `InvoiceListLoaded([])` | Placeholder: "No invoices yet. Create your first invoice." |
| Filter returns no results | `InvoiceListLoaded([])` | Placeholder: "No invoices match your filters. Try adjusting." |
| Void/Export fails | Snackbar | "Action failed. Please try again." + Retry option |
| Invoice not found (detail) | Pop + Snackbar | "Invoice not found." |

---

## 9. Testing Strategy

### Unit Tests

- **GetInvoicesUseCase**: Mock repository, test filter params correctly passed
- **InvoiceDAO**: Test filtering logic (date range, status list)
- **InvoiceRepositoryImpl**: Mock DAO, test entity mapping

### Bloc Tests

- `FetchInvoicesEvent` → `InvoiceListLoading` → `InvoiceListLoaded`
- `FilterByDateEvent` → re-fetch with date params
- `FilterByStatusEvent` → re-fetch with status params
- `ClearFiltersEvent` → reset and re-fetch all
- `SelectInvoiceEvent` → update selected invoice ID
- Error cases → `InvoiceListError`

### Widget Tests

- **InvoiceListPage**:
  - Mobile: List visible, tap navigates to detail
  - Tablet: Split view renders correctly, selection updates detail panel
- **InvoiceDetailPage**: Actions render based on invoice status

---

## 10. Future Enhancements

- Advanced search: by invoice number, customer name, amount range
- Bulk actions: select multiple, void/export in batch
- Export formats: CSV, JSON in addition to PDF
- Print settings: customize receipt format
- Verifactu compliance dashboard: view hash chain, verify blockchain proof

---

## 11. Dependencies

- `flutter_bloc` (already in project)
- `go_router` (already in project)
- `freezed` (already in project)
- `fpdart` (already in project)
- `drift` (already in project)

No new external dependencies required.
