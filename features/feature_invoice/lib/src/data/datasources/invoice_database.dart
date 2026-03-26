import 'package:drift/drift.dart';
import 'package:feature_invoice/src/data/tables/invoice_tables.dart';

part 'invoice_database.g.dart';

/// Feature-local Drift database scoped to invoice tables only.
///
/// Used as the type parameter for [InvoiceDao], keeping the DAO independent
/// of the app-layer [AppDatabase].
///
/// **App layer contract:** In the `app/` package, `AppDatabase` must extend
/// this class so the concrete instance satisfies the `InvoiceDatabase` bound
/// required by the DI registrations:
/// ```dart
/// class AppDatabase extends InvoiceDatabase { ... }
/// ```
///
/// **Testing:** Instantiate directly with `NativeDatabase.memory()`:
/// ```dart
/// final db = InvoiceDatabase(NativeDatabase.memory());
/// ```
@DriftDatabase(
  tables: [
    Invoices,
    InvoiceLineItems,
    InvoiceTaxBreakdowns,
    InvoiceCounters,
    InvoiceHashes,
    InvoicePayments,
    PendingSubmissions,
  ],
)
class InvoiceDatabase extends _$InvoiceDatabase {
  InvoiceDatabase(super.e);

  @override
  int get schemaVersion => 3;
}
