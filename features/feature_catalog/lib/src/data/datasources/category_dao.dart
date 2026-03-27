import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';

/// DAO for category persistence operations.
///
/// Typed against [GeneratedDatabase] so the app-layer [AppDatabase] can be
/// injected without features importing the app package. Table instances are
/// constructed directly, avoiding Drift's codegen mixin (which cannot resolve
/// table getters on the abstract [GeneratedDatabase] type).
class CategoryDao {
  CategoryDao(this._db);

  final GeneratedDatabase _db;

  late final $CategoriesTable categories = $CategoriesTable(_db);
  late final $ProductsTable products = $ProductsTable(_db);

  Future<List<CategoryRecord>> getAllCategories() {
    return _db.select(categories).get();
  }

  Future<CategoryRecord?> getCategoryById(String id) {
    return (_db.select(categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertCategory(CategoriesCompanion category) {
    return _db.into(categories).insert(category);
  }

  Future<void> updateCategory(CategoriesCompanion category) {
    return (_db.update(categories)
          ..where((t) => t.id.equals(category.id.value)))
        .write(category);
  }

  /// Deletes a category. If [deleteProducts] is true, also deletes all
  /// products with that categoryId. Otherwise, sets their categoryId to null.
  Future<void> deleteCategoryById(
    String id, {
    required bool deleteProducts,
  }) {
    return _db.transaction(() async {
      if (deleteProducts) {
        await (_db.delete(products)..where((t) => t.categoryId.equals(id)))
            .go();
      } else {
        await (_db.update(products)..where((t) => t.categoryId.equals(id)))
            .write(const ProductsCompanion(categoryId: Value(null)));
      }
      await (_db.delete(categories)..where((t) => t.id.equals(id))).go();
    });
  }
}
