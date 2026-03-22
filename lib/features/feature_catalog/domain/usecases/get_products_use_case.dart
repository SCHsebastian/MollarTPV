import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Returns all products, optionally filtered by a category ID.
///
/// Passing a null category ID returns the full catalog, which is used
/// by the "All" tab in the POS sales grid.
class GetProductsUseCase extends UseCase<List<Product>, GetProductsParams> {
  GetProductsUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<Product>>> call(GetProductsParams params) {
    return _repository.getProducts(categoryId: params.categoryId);
  }
}

/// Parameters for [GetProductsUseCase].
class GetProductsParams {
  const GetProductsParams({this.categoryId});
  final String? categoryId;
}
