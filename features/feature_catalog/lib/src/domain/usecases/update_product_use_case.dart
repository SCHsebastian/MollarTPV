import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ProductNameValidationError { empty }

enum ProductPriceValidationError { notPositive }

/// Updates an existing product after applying the same business rules as
/// creation: name must not be blank, PVP must be positive.
///
/// Also ensures [Product.ticketName] is never blank by defaulting it to
/// [Product.name] when the caller supplies an empty string.
class UpdateProductUseCase extends UseCase<Product, Product> {
  UpdateProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> execute(Product product) {
    if (product.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure(ProductNameValidationError.empty)),
      );
    }
    if (product.pvp <= 0) {
      return Future.value(
        const Left(ValidationFailure(ProductPriceValidationError.notPositive)),
      );
    }

    final resolved = product.ticketName.trim().isEmpty
        ? product.copyWith(ticketName: product.name.trim())
        : product;

    return _repository.updateProduct(resolved);
  }
}
