import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';

/// DAO for complement persistence operations.
///
/// Follows the same pattern as CategoryDao / ProductDao:
/// typed against [GeneratedDatabase] with manual table construction.
class ComplementDao {
  ComplementDao(this._db);

  final GeneratedDatabase _db;

  late final $ComplementsTable complements = $ComplementsTable(_db);
  late final $CategoriesTable categories = $CategoriesTable(_db);

  Future<List<ComplementRecord>> getComplementsByCategory(String categoryId) {
    return (_db.select(complements)
          ..where((t) => t.categoryId.equals(categoryId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<ComplementRecord?> getComplementById(String id) {
    return (_db.select(complements)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertComplement(ComplementsCompanion companion) {
    return _db.into(complements).insert(companion);
  }

  Future<void> updateComplement(ComplementsCompanion companion) {
    return (_db.update(complements)
          ..where((t) => t.id.equals(companion.id.value)))
        .write(companion);
  }

  Future<void> deleteComplementById(String id) {
    return (_db.delete(complements)..where((t) => t.id.equals(id))).go();
  }

  /// Deletes all complements for a category (used when deleting a category).
  Future<void> deleteComplementsByCategory(String categoryId) {
    return (_db.delete(complements)
          ..where((t) => t.categoryId.equals(categoryId)))
        .go();
  }
}
