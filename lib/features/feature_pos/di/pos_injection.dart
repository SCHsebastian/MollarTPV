import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';

/// Registers POS feature dependencies.
///
/// CartBloc depends on IssueInvoiceUseCase, which is already registered
/// by the invoice feature. No new data-layer dependencies needed.
void registerPosFeature(GetIt sl) {
  sl.registerLazySingleton(
    () => CartBloc(issueInvoiceUseCase: sl()),
  );
}
