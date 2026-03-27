import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';

/// DAO for product persistence operations.
///
/// Typed against [GeneratedDatabase] — see [CategoryDao] for rationale.
class ProductDao {
  ProductDao(this._db);

  final GeneratedDatabase _db;

  late final $ProductsTable products = $ProductsTable(_db);

  /// Returns all products, optionally filtered by [categoryId].
  Future<List<ProductRecord>> getProducts({String? categoryId}) {
    final query = _db.select(products);
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    return query.get();
  }

  Future<ProductRecord?> getProductById(String id) {
    return (_db.select(products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<ProductRecord?> getProductByBarcode(String barcode) {
    return (_db.select(products)..where((t) => t.barcode.equals(barcode)))
        .getSingleOrNull();
  }

  Future<void> insertProduct(ProductsCompanion product) {
    return _db.into(products).insert(product);
  }

  Future<void> updateProduct(ProductsCompanion product) {
    return (_db.update(products)..where((t) => t.id.equals(product.id.value)))
        .write(product);
  }

  Future<void> deleteProductById(String id) {
    return (_db.delete(products)..where((t) => t.id.equals(id))).go();
  }
}
