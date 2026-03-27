import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Deletes a complement by its ID.
///
/// Takes a plain [String] as params (the complement ID) because no additional
/// context is needed for deletion.
class DeleteComplementUseCase extends UseCase<Unit, String> {
  DeleteComplementUseCase(this._repository);
  final ComplementRepository _repository;

  @override
  Future<Either<Failure, Unit>> execute(String id) {
    return _repository.deleteComplement(id);
  }
}
