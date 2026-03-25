import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Returns the full list of categories from the repository.
///
/// Used by the catalog and POS sales grid to populate the category filter.
class GetCategoriesUseCase extends UseCase<List<Category>, NoParams> {
  GetCategoriesUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, List<Category>>> execute(NoParams params) {
    return _repository.getCategories();
  }
}
