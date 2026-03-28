import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum CategoryNameValidationError { empty }

/// Updates an existing category after validating the name is not blank.
class UpdateCategoryUseCase extends UseCase<Category, Category> {
  UpdateCategoryUseCase(this._repository, {required EventBus eventBus})
      : _eventBus = eventBus;
  final CategoryRepository _repository;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, Category>> execute(Category params) async {
    if (params.name.trim().isEmpty) {
      return const Left(
        ValidationFailure(CategoryNameValidationError.empty),
      );
    }
    final result = await _repository.updateCategory(params);
    await result.fold(
      (_) async {},
      (updated) async => _eventBus.publish(
        CategoryUpdated(
          categoryId: updated.id,
          categoryName: updated.name,
        ),
      ),
    );
    return result;
  }
}
