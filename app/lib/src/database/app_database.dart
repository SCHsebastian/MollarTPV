import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_settings/feature_settings.dart';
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

  // --- Client tables ---
  late final $ClientsTable clients = $ClientsTable(this);

  // --- Invoice tables ---
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $InvoiceLineItemsTable invoiceLineItems =
      $InvoiceLineItemsTable(this);

  // --- Settings tables ---
  late final $BusinessConfigsTable businessConfigs =
      $BusinessConfigsTable(this);

  @override
  int get schemaVersion => 3;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        categories,
        products,
        clients,
        invoices,
        invoiceLineItems,
        businessConfigs,
      ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.deleteTable('invoice_line_items');
            await migrator.deleteTable('invoices');
            await migrator.createAll();
          } else if (from < 3) {
            await migrator.createTable(businessConfigs);
            await migrator.createTable(clients);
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
