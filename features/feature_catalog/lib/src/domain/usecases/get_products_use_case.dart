import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Returns all products, optionally filtered by a category ID.
///
/// Passing a null category ID returns the full catalog, which is used
/// by the "All" tab in the POS sales grid.
class GetProductsUseCase extends UseCase<List<Product>, GetProductsParams> {
  GetProductsUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<Product>>> execute(GetProductsParams params) {
    return _repository.getProducts(categoryId: params.categoryId);
  }
}

/// Parameters for [GetProductsUseCase].
class GetProductsParams {
  const GetProductsParams({this.categoryId});
  final String? categoryId;
}
