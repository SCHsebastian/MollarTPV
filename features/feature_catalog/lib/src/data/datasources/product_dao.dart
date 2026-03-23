import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';
import 'package:feature_catalog/src/data/tables/catalog_tables.dart';

part 'product_dao.g.dart';

/// DAO for product persistence operations.
///
/// Typed against [CatalogDatabase] — see [CategoryDao] for the full
/// rationale on the feature-local database pattern.
@DriftAccessor(tables: [Products])
class ProductDao extends DatabaseAccessor<CatalogDatabase>
    with _$ProductDaoMixin {
  ProductDao(super.attachedDatabase);

  /// Returns all products, optionally filtered by [categoryId].
  Future<List<ProductRecord>> getProducts({String? categoryId}) {
    final query = select(products);
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    return query.get();
  }

  Future<ProductRecord?> getProductById(String id) {
    return (select(products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<ProductRecord?> getProductByBarcode(String barcode) {
    return (select(products)..where((t) => t.barcode.equals(barcode)))
        .getSingleOrNull();
  }

  Future<void> insertProduct(ProductsCompanion product) {
    return into(products).insert(product);
  }

  Future<void> updateProduct(ProductsCompanion product) {
    return (update(products)..where((t) => t.id.equals(product.id.value)))
        .write(product);
  }

  Future<void> deleteProductById(String id) {
    return (delete(products)..where((t) => t.id.equals(id))).go();
  }
}
