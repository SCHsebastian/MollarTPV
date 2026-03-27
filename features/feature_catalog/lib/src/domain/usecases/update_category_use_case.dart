import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum CategoryNameValidationError { empty }

/// Updates an existing category after validating the name is not blank.
///
/// Takes the full updated [Category] entity as params, keeping the API
/// symmetric with the create use case.
class UpdateCategoryUseCase extends UseCase<Category, Category> {
  UpdateCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> execute(Category params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure(CategoryNameValidationError.empty)),
      );
    }
    return _repository.updateCategory(params);
  }
}
