import 'package:feature_catalog/src/domain/usecases/create_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_categories_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_category_use_case.dart';
import 'package:feature_catalog/src/presentation/bloc/category_event.dart';
import 'package:feature_catalog/src/presentation/bloc/category_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc({
    required GetCategoriesUseCase getCategoriesUseCase,
    required CreateCategoryUseCase createCategoryUseCase,
    required UpdateCategoryUseCase updateCategoryUseCase,
    required DeleteCategoryUseCase deleteCategoryUseCase,
  })  : _getCategories = getCategoriesUseCase,
        _createCategory = createCategoryUseCase,
        _updateCategory = updateCategoryUseCase,
        _deleteCategory = deleteCategoryUseCase,
        super(const CategoryState()) {
    on<CategoriesLoadRequested>(_onLoad);
    on<CategoryCreateRequested>(_onCreate);
    on<CategoryUpdateRequested>(_onUpdate);
    on<CategoryDeleteRequested>(_onDelete);
  }

  final GetCategoriesUseCase _getCategories;
  final CreateCategoryUseCase _createCategory;
  final UpdateCategoryUseCase _updateCategory;
  final DeleteCategoryUseCase _deleteCategory;

  Future<void> _onLoad(
    CategoriesLoadRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading, lastAction: () => null));
    final result = await _getCategories(const NoParams());
    result.fold(
      (f) => emit(
        state.copyWith(status: CategoryStatus.failure, failure: () => f),
      ),
      (categories) => emit(
        state.copyWith(
          status: CategoryStatus.success,
          categories: categories,
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _onCreate(
    CategoryCreateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading));
    final result = await _createCategory(
      CreateCategoryParams(
        name: event.name,
        color: event.color,
        imagePath: event.imagePath,
      ),
    );
    await result.fold(
      (f) async => emit(
        state.copyWith(status: CategoryStatus.failure, failure: () => f),
      ),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(
            state.copyWith(status: CategoryStatus.failure, failure: () => f),
          ),
          (categories) => emit(
            state.copyWith(
              status: CategoryStatus.success,
              categories: categories,
              failure: () => null,
              lastAction: () => CatalogAction.created,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onUpdate(
    CategoryUpdateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading));
    final result = await _updateCategory(
      Category(
        id: event.id,
        name: CategoryName.fromTrusted(event.name),
        color: event.color,
        imagePath: event.imagePath,
      ),
    );
    await result.fold(
      (f) async => emit(
        state.copyWith(status: CategoryStatus.failure, failure: () => f),
      ),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(
            state.copyWith(status: CategoryStatus.failure, failure: () => f),
          ),
          (categories) => emit(
            state.copyWith(
              status: CategoryStatus.success,
              categories: categories,
              failure: () => null,
              lastAction: () => CatalogAction.updated,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    CategoryDeleteRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading));
    final result = await _deleteCategory(
      DeleteCategoryParams(
        id: event.categoryId,
        deleteProducts: event.deleteProducts,
      ),
    );
    await result.fold(
      (f) async => emit(
        state.copyWith(status: CategoryStatus.failure, failure: () => f),
      ),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(
            state.copyWith(status: CategoryStatus.failure, failure: () => f),
          ),
          (categories) => emit(
            state.copyWith(
              status: CategoryStatus.success,
              categories: categories,
              failure: () => null,
              lastAction: () => CatalogAction.deleted,
            ),
          ),
        );
      },
    );
  }
}
