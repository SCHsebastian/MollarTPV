import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/features/feature_settings/data/tables/business_config_tables.dart';

part 'business_config_dao.g.dart';

/// DAO for business configuration persistence operations.
///
/// Operates as a singleton-row pattern: there is only ever one active
/// business configuration, identified by a fixed ID.
@DriftAccessor(tables: [BusinessConfigs])
class BusinessConfigDao extends DatabaseAccessor<AppDatabase>
    with _$BusinessConfigDaoMixin {
  BusinessConfigDao(super.attachedDatabase);

  static const _singletonId = 'default';

  /// Returns the current business configuration, or `null` if not set.
  Future<BusinessConfigRecord?> getConfig() {
    return (select(businessConfigs)
          ..where((t) => t.id.equals(_singletonId)))
        .getSingleOrNull();
  }

  /// Inserts or replaces the business configuration (upsert).
  Future<void> saveConfig(BusinessConfigsCompanion config) {
    return into(businessConfigs).insertOnConflictUpdate(
      config.copyWith(id: const Value(_singletonId)),
    );
  }
}
