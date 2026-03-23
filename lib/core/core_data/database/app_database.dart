import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';
import 'package:mollar_tpv/features/feature_client/data/tables/client_tables.dart';
import 'package:mollar_tpv/features/feature_invoice/data/tables/invoice_tables.dart';
import 'package:mollar_tpv/features/feature_settings/data/tables/business_config_tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Central drift database for the Mollar TPV application.
///
/// All feature tables are registered here. Each feature defines its
/// tables independently; this class only assembles them.
@DriftDatabase(
  tables: [
    Invoices,
    InvoiceLineItems,
    Categories,
    Products,
    BusinessConfigs,
    Clients,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For testing — allows injecting a custom executor.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            // Destructive migration during development — no production users.
            await migrator.deleteTable('invoice_line_items');
            await migrator.deleteTable('invoices');
            await migrator.createAll();
          } else if (from < 3) {
            // Additive migration: introduce BusinessConfigs and Clients tables.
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
