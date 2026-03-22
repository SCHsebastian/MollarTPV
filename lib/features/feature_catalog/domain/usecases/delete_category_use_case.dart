import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Deletes a category by ID.
///
/// The [DeleteCategoryParams.deleteProducts] flag controls whether products
/// that belong to this category are also deleted (cascade) or orphaned
/// (categoryId set to null).
class DeleteCategoryUseCase extends UseCase<Unit, DeleteCategoryParams> {
  DeleteCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DeleteCategoryParams params) {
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
