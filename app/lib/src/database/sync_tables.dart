import 'package:drift/drift.dart';

@DataClassName('SyncStateRecord')
class SyncStates extends Table {
  TextColumn get deviceId => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {deviceId};
}
