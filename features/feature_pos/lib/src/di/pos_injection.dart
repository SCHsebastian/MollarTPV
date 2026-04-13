import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:get_it/get_it.dart';

/// Registers POS feature dependencies.
///
/// CartBloc depends on ProcessSaleUseCase, which is registered by
/// the invoice feature. No new data-layer dependencies needed.
void registerPosFeature(GetIt sl) {
  // CartBloc is session-level state (cart persists across navigation).
  // BlocProvider.value usage in app_router implies singleton semantics —
  // registerFactory would create a new empty instance on every GoRouter
  // page rebuild, losing cart items mid-flow (e.g. after client picker push).
  sl.registerLazySingleton(
    () => CartBloc(processSaleUseCase: sl()),
  );
}
