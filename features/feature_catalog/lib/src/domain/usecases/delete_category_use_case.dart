import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Deletes a category by ID.
///
/// The [DeleteCategoryParams.deleteProducts] flag controls whether products
/// that belong to this category are also deleted (cascade) or orphaned
/// (categoryId set to null).
class DeleteCategoryUseCase extends UseCase<Unit, DeleteCategoryParams> {
  DeleteCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Unit>> execute(DeleteCategoryParams params) {
    return _repository.deleteCategory(
      params.id,
      deleteProducts: params.deleteProducts,
    );
  }
}

/// Parameters required to delete a category.
class DeleteCategoryParams {
  const DeleteCategoryParams({
    required this.id,
    required this.deleteProducts,
  });

  final String id;
  final bool deleteProducts;
}
