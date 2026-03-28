import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Deletes a product by its ID.
class DeleteProductUseCase extends UseCase<Unit, String> {
  DeleteProductUseCase(this._repository, {required EventBus eventBus})
      : _eventBus = eventBus;
  final ProductRepository _repository;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, Unit>> execute(String id) async {
    final result = await _repository.deleteProduct(id);
    await result.fold(
      (_) async {},
      (_) async => _eventBus.publish(ProductDeleted(productId: id)),
    );
    return result;
  }
}
