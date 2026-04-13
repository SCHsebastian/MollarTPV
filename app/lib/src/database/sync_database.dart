import 'package:drift/drift.dart';
import 'package:mollar_tpv/src/database/sync_tables.dart';

part 'sync_database.g.dart';

/// Minimal Drift database stub whose sole purpose is to trigger build_runner
/// codegen for [SyncStates], producing the [$SyncStatesTable] companion class
/// consumed by [AppDatabase].
@DriftDatabase(tables: [SyncStates])
class SyncDatabase extends _$SyncDatabase {
  SyncDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
