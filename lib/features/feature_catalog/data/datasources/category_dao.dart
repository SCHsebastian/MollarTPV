import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';

part 'category_dao.g.dart';

/// DAO for category persistence operations.
@DriftAccessor(tables: [Categories, Products])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.attachedDatabase);

  Future<List<CategoryRecord>> getAllCategories() {
    return select(categories).get();
  }

  Future<CategoryRecord?> getCategoryById(String id) {
    return (select(categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertCategory(CategoriesCompanion category) {
    return into(categories).insert(category);
  }

  Future<void> updateCategory(CategoriesCompanion category) {
    return (update(categories)..where((t) => t.id.equals(category.id.value)))
        .write(category);
  }

  /// Deletes a category. If [deleteProducts] is true, also deletes all
  /// products with that categoryId. Otherwise, sets their categoryId to null.
  Future<void> deleteCategoryById(
    String id, {
    required bool deleteProducts,
  }) {
    return transaction(() async {
      if (deleteProducts) {
        await (delete(products)..where((t) => t.categoryId.equals(id))).go();
      } else {
        await (update(products)..where((t) => t.categoryId.equals(id)))
            .write(const ProductsCompanion(categoryId: Value(null)));
      }
      await (delete(categories)..where((t) => t.id.equals(id))).go();
    });
  }
}
