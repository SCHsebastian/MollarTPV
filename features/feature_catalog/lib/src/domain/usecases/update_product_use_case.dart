import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Updates an existing product.
///
/// Validation is handled by [ProductName] and [Money] value objects.
/// Ensures [Product.ticketName] is never blank by defaulting it to
/// [Product.name.value] when the caller supplies an empty string.
class UpdateProductUseCase extends UseCase<Product, Product> {
  UpdateProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> execute(Product product) {
    final resolved = product.ticketName.trim().isEmpty
        ? product.copyWith(ticketName: product.name.value)
        : product;

    return _repository.updateProduct(resolved);
  }
}
