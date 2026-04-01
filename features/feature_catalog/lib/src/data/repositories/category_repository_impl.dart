import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';
import 'package:feature_catalog/src/data/datasources/category_dao.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({required CategoryDao categoryDao})
      : _categoryDao = categoryDao;

  final CategoryDao _categoryDao;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      final records = await _categoryDao.getAllCategories();
      return Right(records.map<Category>(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get categories: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> getCategoryById(String id) async {
    try {
      final record = await _categoryDao.getCategoryById(id);
      if (record == null) {
        return const Left(CacheFailure('Category not found'));
      }
      return Right(_toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get category: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> createCategory(Category category) async {
    try {
      await _categoryDao.insertCategory(
        CategoriesCompanion.insert(
          id: category.id,
          name: category.name.value,
          color: category.color,
          imagePath: Value(category.imagePath),
        ),
      );
      return Right(category);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to create category: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async {
    try {
      await _categoryDao.updateCategory(
        CategoriesCompanion(
          id: Value(category.id),
          name: Value(category.name.value),
          color: Value(category.color),
          imagePath: Value(category.imagePath),
        ),
      );
      return Right(category);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to update category: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCategory(
    String id, {
    required bool deleteProducts,
  }) async {
    try {
      await _categoryDao.deleteCategoryById(
        id,
        deleteProducts: deleteProducts,
      );
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to delete category: $e'));
    }
  }

  Category _toDomain(CategoryRecord record) {
    return Category(
      id: record.id,
      name: CategoryName.fromTrusted(record.name),
      color: record.color,
      imagePath: record.imagePath,
    );
  }
}
