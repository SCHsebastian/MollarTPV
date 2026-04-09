import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:mollar_event_store/mollar_event_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Unified Drift database that composes ALL tables from every feature.
///
/// Written manually (no codegen) because Drift's default builder cannot
/// resolve table classes across package boundaries. Each feature's
/// generated `$XTable` classes are imported via their barrel exports and
/// instantiated here.
///
/// Feature DAOs accept [GeneratedDatabase], so this instance satisfies
/// them all at runtime.
class AppDatabase extends GeneratedDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for tests — pass `NativeDatabase.memory()`.
  AppDatabase.forTesting(super.executor);

  // --- Catalog tables ---
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ComplementsTable complements = $ComplementsTable(this);

  // --- Client tables ---
  late final $ClientsTable clients = $ClientsTable(this);

  // --- Invoice tables ---
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $InvoiceLineItemsTable invoiceLineItems =
      $InvoiceLineItemsTable(this);
  late final $InvoiceTaxBreakdownsTable invoiceTaxBreakdowns =
      $InvoiceTaxBreakdownsTable(this);
  late final $InvoiceCountersTable invoiceCounters =
      $InvoiceCountersTable(this);
  late final $InvoiceHashesTable invoiceHashes = $InvoiceHashesTable(this);
  late final $InvoicePaymentsTable invoicePayments =
      $InvoicePaymentsTable(this);

  // --- Settings tables ---
  late final $BusinessConfigsTable businessConfigs =
      $BusinessConfigsTable(this);
  late final $DevicesTable registeredDevices = $DevicesTable(this);

  // --- Invoice: Submission queue ---
  late final $PendingSubmissionsTable pendingSubmissions =
      $PendingSubmissionsTable(this);

  // --- Domain Events ---
  late final $DomainEventsTable domainEvents = $DomainEventsTable(this);

  @override
  int get schemaVersion => 8;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        categories,
        products,
        complements,
        clients,
        invoices,
        invoiceLineItems,
        invoiceTaxBreakdowns,
        invoiceCounters,
        invoiceHashes,
        invoicePayments,
        businessConfigs,
        registeredDevices,
        pendingSubmissions,
        domainEvents,
      ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) => migrator.createAll(),
        onUpgrade: (migrator, from, to) async {
          // Dev-only: destructive recreation on schema bump.
          await migrator.recreateAllViews();
          for (final table in allTables) {
            await migrator.createTable(table);
          }
        },
      );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'mollar_tpv.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
