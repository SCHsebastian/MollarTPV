import 'package:drift/drift.dart';

@DataClassName('DeviceRecord')
class Devices extends Table {
  TextColumn get deviceId => text()();
  TextColumn get deviceName => text()();
  TextColumn get role => text().withDefault(const Constant('terminal'))();
  TextColumn get platform => text()();
  TextColumn get appVersion => text()();
  DateTimeColumn get lastSeenAt => dateTime()();
  DateTimeColumn get registeredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {deviceId};
}

@DataClassName('SyncStateRecord')
class SyncStates extends Table {
  TextColumn get deviceId => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {deviceId};
}
