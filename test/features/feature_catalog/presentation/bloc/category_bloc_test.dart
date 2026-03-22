import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_state.dart';

class MockGetCategories extends Mock implements GetCategoriesUseCase {}

class MockCreateCategory extends Mock implements CreateCategoryUseCase {}

class MockUpdateCategory extends Mock implements UpdateCategoryUseCase {}

class MockDeleteCategory extends Mock implements DeleteCategoryUseCase {}

void main() {
  late MockGetCategories mockGet;
  late MockCreateCategory mockCreate;
  late MockUpdateCategory mockUpdate;
  late MockDeleteCategory mockDelete;

  const testCategory = Category(id: '1', name: 'Cortes', color: 0xFF000000);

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
            .thenAnswer((_) async => const Right([testCategory]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CategoriesLoadRequested()),
      expect: () => [
        const CategoryLoading(),
        const CategorySuccess(categories: [testCategory]),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, error] when getCategories fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CategoriesLoadRequested()),
      expect: () => [
        const CategoryLoading(),
        const CategoryError(message: 'db error'),
      ],
    );
  });
}
