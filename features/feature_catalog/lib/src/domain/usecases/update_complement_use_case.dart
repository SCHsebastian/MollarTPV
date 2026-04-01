import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Updates an existing complement.
///
/// Name validation is enforced by the [ComplementName] value object and
/// price validation by [Money] at construction time, so the use case no
/// longer performs inline checks.
class UpdateComplementUseCase extends UseCase<Complement, Complement> {
  UpdateComplementUseCase(this._repository);
  final ComplementRepository _repository;

  @override
  Future<Either<Failure, Complement>> execute(Complement complement) {
    return _repository.updateComplement(complement);
  }
}
