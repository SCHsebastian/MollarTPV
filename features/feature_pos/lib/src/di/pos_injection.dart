import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:get_it/get_it.dart';

/// Registers POS feature dependencies.
///
/// CartBloc depends on ProcessSaleUseCase, which is registered by
/// the invoice feature. No new data-layer dependencies needed.
void registerPosFeature(GetIt sl) {
  sl.registerLazySingleton(
    () => CartBloc(processSaleUseCase: sl()),
  );
}
