import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Returns the full list of categories from the repository.
///
/// Used by the catalog and POS sales grid to populate the category filter.
class GetCategoriesUseCase extends UseCase<List<Category>, NoParams> {
  GetCategoriesUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, List<Category>>> call(NoParams params) {
    return _repository.getCategories();
  }
}
