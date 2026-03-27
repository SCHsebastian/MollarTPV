import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Returns all complements for a given category from the repository.
class GetComplementsUseCase
    extends UseCase<List<Complement>, GetComplementsParams> {
  GetComplementsUseCase(this._repository);
  final ComplementRepository _repository;

  @override
  Future<Either<Failure, List<Complement>>> execute(
    GetComplementsParams params,
  ) {
    return _repository.getComplementsByCategory(params.categoryId);
  }
}

/// Parameters required to fetch complements by category.
class GetComplementsParams {
  const GetComplementsParams({required this.categoryId});

  final String categoryId;
}
