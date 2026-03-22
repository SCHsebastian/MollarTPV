import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Updates an existing category after validating the name is not blank.
///
/// Takes the full updated [Category] entity as params, keeping the API
/// symmetric with the create use case.
class UpdateCategoryUseCase extends UseCase<Category, Category> {
  UpdateCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(Category params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Category name cannot be empty')),
      );
    }
    return _repository.updateCategory(params);
  }
}
