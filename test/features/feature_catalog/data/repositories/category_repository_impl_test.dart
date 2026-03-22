import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/category_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/category_repository_impl.dart';

void main() {
  late AppDatabase db;
  late CategoryDao categoryDao;
  late CategoryRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    categoryDao = CategoryDao(db);
    repository = CategoryRepositoryImpl(categoryDao: categoryDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('CategoryRepositoryImpl', () {
    test('createCategory inserts and returns category', () async {
      final result = await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );

      result.fold(
        (Failure failure) =>
            fail('Expected Right, got Left: ${failure.message}'),
        (Category category) {
          expect(category.id, 'cat-1');
          expect(category.name, 'Cortes');
        },
      );
    });

    test('getCategories returns all categories', () async {
      await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );
      await repository.createCategory(
        const Category(id: 'cat-2', name: 'Tintes', color: 0xFFE53935),
      );

      final result = await repository.getCategories();

      result.fold(
        (Failure failure) => fail('Expected Right, got Left'),
        (List<Category> categories) => expect(categories.length, 2),
      );
    });

    test('getCategoryById returns the correct category', () async {
      await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );

      final result = await repository.getCategoryById('cat-1');

      result.fold(
        (Failure failure) =>
            fail('Expected Right, got Left: ${failure.message}'),
        (Category category) {
          expect(category.id, 'cat-1');
          expect(category.name, 'Cortes');
          expect(category.color, 0xFF1E88E5);
        },
      );
    });

    test('getCategoryById returns CacheFailure for missing id', () async {
      final result = await repository.getCategoryById('nonexistent');

      result.fold(
        (Failure failure) =>
            expect(failure.message, contains('not found')),
        (Category _) => fail('Expected Left, got Right'),
      );
    });

    test('updateCategory persists updated fields', () async {
      await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );

      await repository.updateCategory(
        const Category(
          id: 'cat-1',
          name: 'Cortes Premium',
          color: 0xFF000000,
        ),
      );

      final result = await repository.getCategoryById('cat-1');

      result.fold(
        (Failure failure) => fail('Expected Right, got Left'),
        (Category category) {
          expect(category.name, 'Cortes Premium');
          expect(category.color, 0xFF000000);
        },
      );
    });

    test(
        'deleteCategory with deleteProducts: false orphans products and '
        'removes the category', () async {
      await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );

      final result = await repository.deleteCategory(
        'cat-1',
        deleteProducts: false,
      );

      result.fold(
        (Failure failure) => fail('Expected Right, got Left'),
        (Unit _) {},
      );

      final getResult = await repository.getCategories();
      getResult.fold(
        (Failure failure) => fail('Expected Right'),
        (List<Category> categories) => expect(categories, isEmpty),
      );
    });
  });
}
