import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  late MockCategoryRepository mockRepo;

  setUp(() {
    mockRepo = MockCategoryRepository();
    registerFallbackValue(
      const Category(id: '', name: '', color: 0),
    );
  });

  group('CreateCategoryUseCase', () {
    late CreateCategoryUseCase useCase;
    setUp(() => useCase = CreateCategoryUseCase(mockRepo));

    test('returns ValidationFailure when name is empty', () async {
      final result = await useCase(
        const CreateCategoryParams(name: '', color: 0xFF000000),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when name is only whitespace', () async {
      final result = await useCase(
        const CreateCategoryParams(name: '   ', color: 0xFF000000),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('delegates to repository with generated UUID', () async {
      when(() => mockRepo.createCategory(any())).thenAnswer(
        (_) async => const Right(
          Category(id: 'id', name: 'Test', color: 0xFF000000),
        ),
      );
      final result = await useCase(
        const CreateCategoryParams(name: 'Test', color: 0xFF000000),
      );
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.createCategory(any())).called(1);
    });

    test('trims name before passing to repository', () async {
      when(() => mockRepo.createCategory(any())).thenAnswer(
        (_) async => const Right(
          Category(id: 'id', name: 'Cortes', color: 0xFF000000),
        ),
      );
      await useCase(
        const CreateCategoryParams(name: '  Cortes  ', color: 0xFF000000),
      );
      final captured =
          verify(() => mockRepo.createCategory(captureAny())).captured.single
              as Category;
      expect(captured.name, 'Cortes');
    });
  });

  group('GetCategoriesUseCase', () {
    late GetCategoriesUseCase useCase;
    setUp(() => useCase = GetCategoriesUseCase(mockRepo));

    test('returns list of categories from repository', () async {
      when(() => mockRepo.getCategories())
          .thenAnswer((_) async => const Right([]));
      final result = await useCase(const NoParams());
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.getCategories()).called(1);
    });

    test('propagates repository failure', () async {
      when(() => mockRepo.getCategories()).thenAnswer(
        (_) async => const Left(CacheFailure()),
      );
      final result = await useCase(const NoParams());
      result.fold(
        (f) => expect(f, isA<CacheFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('DeleteCategoryUseCase', () {
    late DeleteCategoryUseCase useCase;
    setUp(() => useCase = DeleteCategoryUseCase(mockRepo));

    test('passes deleteProducts: true flag to repository', () async {
      when(() => mockRepo.deleteCategory(any(), deleteProducts: true))
          .thenAnswer((_) async => const Right(unit));
      await useCase(
        const DeleteCategoryParams(id: 'cat-1', deleteProducts: true),
      );
      verify(() => mockRepo.deleteCategory('cat-1', deleteProducts: true))
          .called(1);
    });

    test('passes deleteProducts: false flag to repository', () async {
      when(() => mockRepo.deleteCategory(any(), deleteProducts: false))
          .thenAnswer((_) async => const Right(unit));
      await useCase(
        const DeleteCategoryParams(id: 'cat-1', deleteProducts: false),
      );
      verify(() => mockRepo.deleteCategory('cat-1', deleteProducts: false))
          .called(1);
    });
  });
}
