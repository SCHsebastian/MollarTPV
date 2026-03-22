import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/product_dao.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({required ProductDao productDao})
      : _productDao = productDao;

  final ProductDao _productDao;

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    String? categoryId,
  }) async {
    try {
      final records = await _productDao.getProducts(categoryId: categoryId);
      return Right(records.map<Product>(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get products: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    try {
      final record = await _productDao.getProductById(id);
      if (record == null) {
        return const Left(CacheFailure('Product not found'));
      }
      return Right(_toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get product: $e'));
    }
  }

  @override
  Future<Either<Failure, Product?>> getProductByBarcode(
    String barcode,
  ) async {
    try {
      final record = await _productDao.getProductByBarcode(barcode);
      return Right(record == null ? null : _toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get product by barcode: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> createProduct(Product product) async {
    try {
      await _productDao.insertProduct(
        ProductsCompanion.insert(
          id: product.id,
          name: product.name,
          ticketName: product.ticketName,
          pvp: product.pvp,
          ivaType: product.ivaType.name,
          categoryId: Value(product.categoryId),
          imagePath: Value(product.imagePath),
          barcode: Value(product.barcode),
        ),
      );
      return Right(product);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to create product: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> updateProduct(Product product) async {
    try {
      await _productDao.updateProduct(
        ProductsCompanion(
          id: Value(product.id),
          name: Value(product.name),
          ticketName: Value(product.ticketName),
          pvp: Value(product.pvp),
          ivaType: Value(product.ivaType.name),
          categoryId: Value(product.categoryId),
          imagePath: Value(product.imagePath),
          barcode: Value(product.barcode),
        ),
      );
      return Right(product);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to update product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      await _productDao.deleteProductById(id);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to delete product: $e'));
    }
  }

  Product _toDomain(ProductRecord record) {
    return Product(
      id: record.id,
      name: record.name,
      ticketName: record.ticketName,
      pvp: record.pvp,
      ivaType: IvaType.values.byName(record.ivaType),
      categoryId: record.categoryId,
      imagePath: record.imagePath,
      barcode: record.barcode,
    );
  }
}
