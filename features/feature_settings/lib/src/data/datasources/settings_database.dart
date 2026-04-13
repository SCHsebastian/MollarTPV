import 'package:drift/drift.dart';
import 'package:feature_settings/src/data/tables/business_config_tables.dart';
import 'package:feature_settings/src/data/tables/devices_table.dart';

part 'settings_database.g.dart';

/// Feature-local Drift database scoped to settings tables only.
///
/// Used as the type parameter for [BusinessConfigDao], keeping the DAO
/// independent of the app-layer [AppDatabase].
///
/// **App layer contract:** In the `app/` package, `AppDatabase` must extend
/// this class so the concrete instance satisfies the `SettingsDatabase` bound
/// required by the DI registrations:
/// ```dart
/// class AppDatabase extends SettingsDatabase { ... }
/// ```
///
/// **Testing:** Instantiate directly with `NativeDatabase.memory()`:
/// ```dart
/// final db = SettingsDatabase(NativeDatabase.memory());
/// ```
@DriftDatabase(tables: [BusinessConfigs, Devices])
class SettingsDatabase extends _$SettingsDatabase {
  SettingsDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
