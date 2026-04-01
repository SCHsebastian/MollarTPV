import 'package:bloc_test/bloc_test.dart';
import 'package:feature_catalog/src/domain/usecases/create_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_categories_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_category_use_case.dart';
import 'package:feature_catalog/src/presentation/bloc/category_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/category_event.dart';
import 'package:feature_catalog/src/presentation/bloc/category_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockGetCategories extends Mock implements GetCategoriesUseCase {}

class MockCreateCategory extends Mock implements CreateCategoryUseCase {}

class MockUpdateCategory extends Mock implements UpdateCategoryUseCase {}

class MockDeleteCategory extends Mock implements DeleteCategoryUseCase {}

void main() {
  late MockGetCategories mockGet;
  late MockCreateCategory mockCreate;
  late MockUpdateCategory mockUpdate;
  late MockDeleteCategory mockDelete;

  final testCategory = Category(
    id: '1',
    name: CategoryName.fromTrusted('Cortes'),
    color: 0xFF000000,
  );

  setUp(() {
    mockGet = MockGetCategories();
    mockCreate = MockCreateCategory();
    mockUpdate = MockUpdateCategory();
    mockDelete = MockDeleteCategory();

    registerFallbackValue(const NoParams());
    registerFallbackValue(const CreateCategoryParams(name: '', color: 0));
    registerFallbackValue(testCategory);
    registerFallbackValue(
      const DeleteCategoryParams(id: '', deleteProducts: false),
    );
  });

  CategoryBloc buildBloc() => CategoryBloc(
        getCategoriesUseCase: mockGet,
        createCategoryUseCase: mockCreate,
        updateCategoryUseCase: mockUpdate,
        deleteCategoryUseCase: mockDelete,
      );

  group('CategoriesLoadRequested', () {
    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, success] when getCategories succeeds',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => Right([testCategory]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CategoriesLoadRequested()),
      expect: () => [
        const CategoryState(status: CategoryStatus.loading),
        const CategoryState(
          status: CategoryStatus.success,
          categories: [testCategory],
        ),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, failure] when getCategories fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CategoriesLoadRequested()),
      expect: () => [
        const CategoryState(status: CategoryStatus.loading),
        const CategoryState(
          status: CategoryStatus.failure,
          failure: CacheFailure('db error'),
        ),
      ],
    );
  });
}
