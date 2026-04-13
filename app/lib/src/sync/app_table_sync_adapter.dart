import 'package:drift/drift.dart';
import 'package:mollar_tpv/src/database/app_database.dart';

/// Bridges [AppDatabase] to the raw-map I/O expected by [SyncEngine].
///
/// [SyncEngine] operates on `Map<String, dynamic>` rows so it stays
/// independent of Drift. This adapter provides the read/write surface
/// by executing raw SQL against the unified AppDatabase.
class AppTableSyncAdapter {
  const AppTableSyncAdapter(this._db);

  final AppDatabase _db;

  /// Syncable table names (matches SyncServer.syncableTables).
  static const syncableTables = [
    'categories',
    'products',
    'complements',
    'clients',
    'business_configs',
    'invoices',
    'invoice_line_items',
    'invoice_tax_breakdowns',
    'invoice_counters',
    'invoice_hashes',
    'invoice_payments',
  ];

  /// Reads all rows from [tableName] as raw maps.
  Future<List<Map<String, dynamic>>> readTable(String tableName) async {
    final result = await _db.customSelect('SELECT * FROM $tableName').get();
    return result.map((row) => row.data).toList();
  }

  /// Reads all syncable tables as a single map.
  Future<Map<String, List<Map<String, dynamic>>>> readAllSyncableTables() async {
    final result = <String, List<Map<String, dynamic>>>{};
    for (final table in syncableTables) {
      result[table] = await readTable(table);
    }
    return result;
  }

  /// Upserts [rows] into [tableName] using INSERT OR REPLACE.
  Future<void> writeTable(
    String tableName,
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty) return;
    final cols = rows.first.keys.toList();
    final colList = cols.join(', ');
    final placeholders = cols.map((_) => '?').join(', ');
    final sql =
        'INSERT OR REPLACE INTO $tableName ($colList) VALUES ($placeholders)';

    await _db.batch((batch) {
      for (final row in rows) {
        batch.customStatement(sql, cols.map((c) => row[c]).toList());
      }
    });
  }
}
