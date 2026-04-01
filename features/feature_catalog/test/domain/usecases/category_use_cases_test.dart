import 'package:feature_catalog/src/domain/usecases/create_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_categories_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_category_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

class MockEventBus extends Mock implements EventBus {}

void main() {
  late MockCategoryRepository mockRepo;
  late MockEventBus mockEventBus;

  setUp(() {
    mockRepo = MockCategoryRepository();
    mockEventBus = MockEventBus();
    registerFallbackValue(
      Category(
        id: '',
        name: CategoryName.fromTrusted('fallback'),
        color: 0,
      ),
    );
    registerFallbackValue(
      CategoryCreated(categoryId: '', categoryName: ''),
    );
  });

  group('CreateCategoryUseCase', () {
    late CreateCategoryUseCase useCase;
    setUp(() {
      useCase = CreateCategoryUseCase(mockRepo, eventBus: mockEventBus);
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    });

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
        (_) async => Right(
          Category(
            id: 'id',
            name: CategoryName.fromTrusted('Test'),
            color: 0xFF000000,
          ),
        ),
      );
      final result = await useCase(
        const CreateCategoryParams(name: 'Test', color: 0xFF000000),
      );
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.createCategory(any())).called(1);
    });

    test('publishes CategoryCreated event on success', () async {
      when(() => mockRepo.createCategory(any())).thenAnswer(
        (_) async => Right(
          Category(
            id: 'cat-1',
            name: CategoryName.fromTrusted('Servicios'),
            color: 0xFF000000,
          ),
        ),
      );
      await useCase(
        const CreateCategoryParams(name: 'Servicios', color: 0xFF000000),
      );
      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured.single;
      expect(captured, isA<CategoryCreated>());
      final event = captured as CategoryCreated;
      expect(event.categoryName, 'Servicios');
    });

    test('trims name before passing to repository', () async {
      when(() => mockRepo.createCategory(any())).thenAnswer(
        (_) async => Right(
          Category(
            id: 'id',
            name: CategoryName.fromTrusted('Cortes'),
            color: 0xFF000000,
          ),
        ),
      );
      await useCase(
        const CreateCategoryParams(name: '  Cortes  ', color: 0xFF000000),
      );
      final captured =
          verify(() => mockRepo.createCategory(captureAny())).captured.single
              as Category;
      expect(captured.name.value, 'Cortes');
    });
  });

  group('UpdateCategoryUseCase', () {
    late UpdateCategoryUseCase useCase;
    setUp(() {
      useCase = UpdateCategoryUseCase(mockRepo, eventBus: mockEventBus);
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    });

    test('publishes CategoryUpdated event on success', () async {
      final category = Category(
        id: 'cat-1',
        name: CategoryName.fromTrusted('Updated'),
        color: 0xFF000000,
      );
      when(() => mockRepo.updateCategory(any()))
          .thenAnswer((_) async => Right(category));
      await useCase(category);
      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured.single;
      expect(captured, isA<CategoryUpdated>());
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
    setUp(() {
      useCase = DeleteCategoryUseCase(mockRepo, eventBus: mockEventBus);
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    });

    test('passes deleteProducts: true flag to repository', () async {
      when(() => mockRepo.deleteCategory(any(), deleteProducts: true))
          .thenAnswer((_) async => const Right(unit));
      await useCase(
        const DeleteCategoryParams(id: 'cat-1', deleteProducts: true),
      );
      verify(() => mockRepo.deleteCategory('cat-1', deleteProducts: true))
          .called(1);
    });

    test('publishes CategoryDeleted event on success', () async {
      when(() => mockRepo.deleteCategory(any(), deleteProducts: false))
          .thenAnswer((_) async => const Right(unit));
      await useCase(
        const DeleteCategoryParams(id: 'cat-1', deleteProducts: false),
      );
      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured.single;
      expect(captured, isA<CategoryDeleted>());
      expect((captured as CategoryDeleted).categoryId, 'cat-1');
    });
  });
}
