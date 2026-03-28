import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Updates an existing product.
///
/// Validation is handled by [ProductName] and [Money] value objects.
/// Ensures [Product.ticketName] is never blank by defaulting it to
/// [Product.name.value] when the caller supplies an empty string.
class UpdateProductUseCase extends UseCase<Product, Product> {
  UpdateProductUseCase(this._repository, {required EventBus eventBus})
      : _eventBus = eventBus;
  final ProductRepository _repository;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, Product>> execute(Product product) async {
    final resolved = product.ticketName.trim().isEmpty
        ? product.copyWith(ticketName: product.name.value)
        : product;

    final result = await _repository.updateProduct(resolved);
    await result.fold(
      (_) async {},
      (updated) async => _eventBus.publish(
        ProductUpdated(
          productId: updated.id,
          productName: updated.name.value,
        ),
      ),
    );
    return result;
  }
}
