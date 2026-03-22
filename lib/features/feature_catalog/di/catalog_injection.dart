import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/category_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/product_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/category_repository_impl.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/product_repository_impl.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_product_by_barcode_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_products_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';

/// Registers all catalog feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories -> Use Cases -> BLoCs.
void registerCatalogFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => CategoryDao(sl()))
    ..registerLazySingleton(() => ProductDao(sl()))

    // --- Repositories (registered against core interfaces) ---
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl(categoryDao: sl()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(productDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetCategoriesUseCase(sl()))
    ..registerLazySingleton(() => CreateCategoryUseCase(sl()))
    ..registerLazySingleton(() => UpdateCategoryUseCase(sl()))
    ..registerLazySingleton(() => DeleteCategoryUseCase(sl()))
    ..registerLazySingleton(() => GetProductsUseCase(sl()))
    ..registerLazySingleton(() => CreateProductUseCase(sl()))
    ..registerLazySingleton(() => UpdateProductUseCase(sl()))
    ..registerLazySingleton(() => DeleteProductUseCase(sl()))
    ..registerLazySingleton(() => GetProductByBarcodeUseCase(sl()))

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
