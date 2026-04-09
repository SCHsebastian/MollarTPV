import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/src/database/app_database.dart';
import 'package:mollar_tpv/src/sync/app_table_sync_adapter.dart';

void main() {
  late AppDatabase db;
  late AppTableSyncAdapter adapter;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    adapter = AppTableSyncAdapter(db);
  });

  tearDown(() => db.close());

  test('readTable returns empty list for empty table', () async {
    final rows = await adapter.readTable('categories');
    expect(rows, isEmpty);
  });

  test('writeTable inserts rows readable by readTable', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await adapter.writeTable('categories', [
      {
        'id': 'cat-1',
        'name': 'Bebidas',
        'color': 0xFF2196F3,
        'image_path': null,
        'updated_at': now,
        'device_origin': 'D01',
      },
    ]);
    final rows = await adapter.readTable('categories');
    expect(rows.length, 1);
    expect(rows.first['id'], 'cat-1');
  });

  test('readAllSyncableTables returns map with all syncable table names',
      () async {
    final all = await adapter.readAllSyncableTables();
    expect(all.keys, containsAll(['categories', 'products', 'clients']));
  });
}
