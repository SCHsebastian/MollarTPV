import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/category_dao.dart';
import 'package:feature_catalog/src/data/datasources/complement_dao.dart';
import 'package:feature_catalog/src/data/datasources/product_dao.dart';
import 'package:feature_catalog/src/data/repositories/category_repository_impl.dart';
import 'package:feature_catalog/src/data/repositories/complement_repository_impl.dart';
import 'package:feature_catalog/src/data/repositories/product_repository_impl.dart';
import 'package:feature_catalog/src/domain/usecases/create_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/create_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/create_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_categories_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_complements_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_product_by_barcode_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_products_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_category_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_product_use_case.dart';
import 'package:feature_catalog/src/presentation/bloc/category_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/product_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Registers all catalog feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories -> Use Cases -> BLoCs.
///
/// **Prerequisite:** The caller must have registered a [GeneratedDatabase]
/// instance before calling this.
void registerCatalogFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => CategoryDao(sl<GeneratedDatabase>()))
    ..registerLazySingleton(() => ProductDao(sl<GeneratedDatabase>()))
    ..registerLazySingleton(() => ComplementDao(sl<GeneratedDatabase>()))

    // --- Repositories (registered against domain interfaces) ---
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl(categoryDao: sl()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(productDao: sl()),
    )
    ..registerLazySingleton<ComplementRepository>(
      () => ComplementRepositoryImpl(complementDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetCategoriesUseCase(sl()))
    ..registerLazySingleton(
      () => CreateCategoryUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(
      () => UpdateCategoryUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(
      () => DeleteCategoryUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(() => GetProductsUseCase(sl()))
    ..registerLazySingleton(
      () => CreateProductUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(
      () => UpdateProductUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(
      () => DeleteProductUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(() => GetProductByBarcodeUseCase(sl()))
    ..registerLazySingleton(() => GetComplementsUseCase(sl()))
    ..registerLazySingleton(() => CreateComplementUseCase(sl()))
    ..registerLazySingleton(() => UpdateComplementUseCase(sl()))
    ..registerLazySingleton(() => DeleteComplementUseCase(sl()))

    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => CategoryBloc(
        getCategoriesUseCase: sl(),
        createCategoryUseCase: sl(),
        updateCategoryUseCase: sl(),
        deleteCategoryUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => ProductBloc(
        getProductsUseCase: sl(),
        createProductUseCase: sl(),
        updateProductUseCase: sl(),
        deleteProductUseCase: sl(),
      ),
    );
}
