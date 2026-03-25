import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Deletes a product by its ID.
///
/// Takes a plain [String] as params (the product ID) because no additional
/// context is needed for deletion.
class DeleteProductUseCase extends UseCase<Unit, String> {
  DeleteProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Unit>> execute(String id) {
    return _repository.deleteProduct(id);
  }
}
