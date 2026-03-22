import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Deletes a product by its ID.
///
/// Takes a plain [String] as params (the product ID) because no additional
/// context is needed for deletion.
class DeleteProductUseCase extends UseCase<Unit, String> {
  DeleteProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) {
    return _repository.deleteProduct(id);
  }
}
