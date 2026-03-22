import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Domain contract for product persistence.
///
/// Shared in core so multiple features (catalog, POS, invoicing) can
/// depend on it.
abstract class ProductRepository {
  /// Returns all products, optionally filtered by [categoryId].
  Future<Either<Failure, List<Product>>> getProducts({String? categoryId});
  Future<Either<Failure, Product>> getProductById(String id);
  Future<Either<Failure, Product?>> getProductByBarcode(String barcode);
  Future<Either<Failure, Product>> createProduct(Product product);
  Future<Either<Failure, Product>> updateProduct(Product product);
  Future<Either<Failure, Unit>> deleteProduct(String id);
}
