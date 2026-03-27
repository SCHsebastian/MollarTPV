import 'package:drift/drift.dart';
import 'package:feature_settings/src/data/datasources/settings_database.dart';

/// DAO for business configuration persistence operations.
///
/// Operates as a singleton-row pattern: there is only ever one active
/// business configuration, identified by a fixed ID.
class BusinessConfigDao {
  BusinessConfigDao(this._db);

  final GeneratedDatabase _db;

  late final $BusinessConfigsTable businessConfigs =
      $BusinessConfigsTable(_db);

  static const _singletonId = 'default';

  /// Returns the current business configuration, or `null` if not set.
  Future<BusinessConfigRecord?> getConfig() {
    return (_db.select(businessConfigs)
          ..where((t) => t.id.equals(_singletonId)))
        .getSingleOrNull();
  }

  /// Inserts or replaces the business configuration (upsert).
  Future<void> saveConfig(BusinessConfigsCompanion config) {
    return _db.into(businessConfigs).insertOnConflictUpdate(
      config.copyWith(id: const Value(_singletonId)),
    );
  }
}
