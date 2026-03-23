import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/features/feature_client/data/datasources/client_dao.dart';
import 'package:mollar_tpv/features/feature_client/data/repositories/client_repository_impl.dart';

/// Registers all client feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories.
/// Use cases and BLoCs will be added when the client UI is built (SP1-8).
void registerClientFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => ClientDao(sl()))

    // --- Repositories (registered against core interface) ---
    ..registerLazySingleton<ClientRepository>(
      () => ClientRepositoryImpl(clientDao: sl()),
    );
}