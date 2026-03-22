import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Domain contract for category persistence.
///
/// Shared in core so multiple features (catalog, POS) can depend on it.
/// The data layer in feature_catalog provides the implementation.
abstract class CategoryRepository {
  Future<Either<Failure, List<Category>>> getCategories();
  Future<Either<Failure, Category>> getCategoryById(String id);
  Future<Either<Failure, Category>> createCategory(Category category);
  Future<Either<Failure, Category>> updateCategory(Category category);

  /// Deletes a category. If [deleteProducts] is true, cascade-deletes
  /// all products in the category. Otherwise, orphans them (sets
  /// categoryId = null).
  Future<Either<Failure, Unit>> deleteCategory(
    String id, {
    required bool deleteProducts,
  });
}
