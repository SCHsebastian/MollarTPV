import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_state.dart';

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
        super(const CategoryInitial()) {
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
    emit(const CategoryLoading());
    final result = await _getCategories(const NoParams());
    result.fold(
      (f) => emit(CategoryError(message: f.message)),
      (categories) => emit(CategorySuccess(categories: categories)),
    );
  }

  Future<void> _onCreate(
    CategoryCreateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _createCategory(
      CreateCategoryParams(
        name: event.name,
        color: event.color,
        imagePath: event.imagePath,
      ),
    );
    await result.fold(
      (f) async => emit(CategoryError(message: f.message)),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(CategoryError(message: f.message)),
          (categories) => emit(CategorySuccess(categories: categories)),
        );
      },
    );
  }

  Future<void> _onUpdate(
    CategoryUpdateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _updateCategory(
      Category(
        id: event.id,
        name: event.name,
        color: event.color,
        imagePath: event.imagePath,
      ),
    );
    await result.fold(
      (f) async => emit(CategoryError(message: f.message)),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(CategoryError(message: f.message)),
          (categories) => emit(CategorySuccess(categories: categories)),
        );
      },
    );
  }

  Future<void> _onDelete(
    CategoryDeleteRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _deleteCategory(
      DeleteCategoryParams(
        id: event.categoryId,
        deleteProducts: event.deleteProducts,
      ),
    );
    await result.fold(
      (f) async => emit(CategoryError(message: f.message)),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(CategoryError(message: f.message)),
          (categories) => emit(CategorySuccess(categories: categories)),
        );
      },
    );
  }
}
