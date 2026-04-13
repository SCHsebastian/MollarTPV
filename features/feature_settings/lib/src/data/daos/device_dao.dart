import 'package:drift/drift.dart';
import 'package:feature_settings/src/data/datasources/settings_database.dart';

/// DAO for device registry persistence operations.
///
/// Follows the plain-class pattern (not a DatabaseAccessor) so it can accept
/// [GeneratedDatabase], keeping it decoupled from the app-layer AppDatabase.
class DeviceDao {
  DeviceDao(this._db);

  final GeneratedDatabase _db;

  late final $DevicesTable _devices = $DevicesTable(_db);

  Future<List<DeviceRecord>> getAllDevices() => _db.select(_devices).get();

  Future<DeviceRecord?> getById(String id) =>
      (_db.select(_devices)..where((t) => t.deviceId.equals(id)))
          .getSingleOrNull();

  Future<void> upsert(DevicesCompanion companion) =>
      _db.into(_devices).insertOnConflictUpdate(companion);

  Future<int> deleteById(String id) =>
      (_db.delete(_devices)..where((t) => t.deviceId.equals(id))).go();
}
