import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/tables/catalog_tables.dart';

part 'catalog_database.g.dart';

/// Feature-local Drift database scoped to catalog tables only.
///
/// Used as the type parameter for [CategoryDao] and [ProductDao], keeping
/// the DAOs independent of the app-layer [AppDatabase].
///
/// **App layer contract:** In the `app/` package, `AppDatabase` must extend
/// this class so the concrete instance satisfies the `CatalogDatabase` bound
/// required by the DI registrations:
/// ```dart
/// class AppDatabase extends CatalogDatabase { ... }
/// ```
///
/// **Testing:** Instantiate directly with `NativeDatabase.memory()`:
/// ```dart
/// final db = CatalogDatabase(NativeDatabase.memory());
/// ```
@DriftDatabase(tables: [Categories, Products, Complements])
class CatalogDatabase extends _$CatalogDatabase {
  CatalogDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
