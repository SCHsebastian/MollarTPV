import 'package:feature_catalog/src/presentation/bloc/category_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/category_event.dart';
import 'package:feature_catalog/src/presentation/bloc/product_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/product_event.dart';
import 'package:feature_catalog/src/presentation/pages/catalog_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

abstract final class CatalogRoutes {
  static const String basePath = '/catalog';
  static const String catalogName = 'catalog';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: catalogName,
          pageBuilder: (context, state) => NoTransitionPage<void>(
            key: state.pageKey,
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => GetIt.instance<CategoryBloc>()
                    ..add(const CategoriesLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<ProductBloc>()
                    ..add(const ProductsLoadRequested()),
                ),
              ],
              child: const CatalogPage(),
            ),
          ),
        ),
      ];
}
