import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Updates an existing product after applying the same business rules as
/// creation: name must not be blank, PVP must be positive.
///
/// Also ensures [Product.ticketName] is never blank by defaulting it to
/// [Product.name] when the caller supplies an empty string.
class UpdateProductUseCase extends UseCase<Product, Product> {
  UpdateProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(Product product) {
    if (product.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Product name cannot be empty')),
      );
    }
    if (product.pvp <= 0) {
      return Future.value(
        const Left(ValidationFailure('Price must be greater than zero')),
      );
    }

    final resolved = product.ticketName.trim().isEmpty
        ? product.copyWith(ticketName: product.name.trim())
        : product;

    return _repository.updateProduct(resolved);
  }
}
