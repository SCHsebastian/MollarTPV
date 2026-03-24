import 'package:drift/drift.dart';
import 'package:feature_client/src/data/tables/client_tables.dart';

part 'client_database.g.dart';

/// Feature-local Drift database scoped to client tables only.
///
/// Used as the type parameter for [ClientDao], keeping the DAO independent
/// of the app-layer [AppDatabase].
///
/// **App layer contract:** In the `app/` package, `AppDatabase` must extend
/// this class so the concrete instance satisfies the `ClientDatabase` bound
/// required by the DI registrations:
/// ```dart
/// class AppDatabase extends ClientDatabase { ... }
/// ```
///
/// **Testing:** Instantiate directly with `NativeDatabase.memory()`:
/// ```dart
/// final db = ClientDatabase(NativeDatabase.memory());
/// ```
@DriftDatabase(tables: [Clients])
class ClientDatabase extends _$ClientDatabase {
  ClientDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
