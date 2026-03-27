import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ComplementNameValidationError { empty }

enum ComplementPriceValidationError { notPositive }

/// Updates an existing complement after applying the same business rules as
/// creation: name must not be blank, price must be positive.
class UpdateComplementUseCase extends UseCase<Complement, Complement> {
  UpdateComplementUseCase(this._repository);
  final ComplementRepository _repository;

  @override
  Future<Either<Failure, Complement>> execute(Complement complement) {
    if (complement.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure(ComplementNameValidationError.empty)),
      );
    }
    if (complement.price <= 0) {
      return Future.value(
        const Left(ValidationFailure(ComplementPriceValidationError.notPositive)),
      );
    }

    return _repository.updateComplement(complement);
  }
}
