import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_event.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/pages/pos_page.dart';

abstract final class PosRoutes {
  static const String basePath = '/';
  static const String posName = 'pos';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: posName,
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => GetIt.instance<CategoryBloc>()
                    ..add(const CategoriesLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<ProductBloc>()
                    ..add(const ProductsLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<CartBloc>(),
                ),
              ],
              child: const PosPage(),
            );
          },
        ),
      ];
}
