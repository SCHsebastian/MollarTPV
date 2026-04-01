import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Updates an existing category.
///
/// Name validation is enforced by the [CategoryName] value object at
/// construction time, so the use case no longer performs inline checks.
class UpdateCategoryUseCase extends UseCase<Category, Category> {
  UpdateCategoryUseCase(this._repository, {required EventBus eventBus})
      : _eventBus = eventBus;
  final CategoryRepository _repository;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, Category>> execute(Category params) async {
    final result = await _repository.updateCategory(params);
    await result.fold(
      (_) async {},
      (updated) async => _eventBus.publish(
        CategoryUpdated(
          categoryId: updated.id,
          categoryName: updated.name.value,
        ),
      ),
    );
    return result;
  }
}
