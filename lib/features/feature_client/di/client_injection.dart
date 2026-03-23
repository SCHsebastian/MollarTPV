import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/features/feature_client/data/datasources/client_dao.dart';
import 'package:mollar_tpv/features/feature_client/data/repositories/client_repository_impl.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/create_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/delete_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/get_clients_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/search_clients_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/update_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_bloc.dart';

/// Registers all client feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories -> Use Cases -> BLoCs.
void registerClientFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => ClientDao(sl()))

    // --- Repositories (registered against core interface) ---
    ..registerLazySingleton<ClientRepository>(
      () => ClientRepositoryImpl(clientDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetClientsUseCase(sl()))
    ..registerLazySingleton(() => SearchClientsUseCase(sl()))
    ..registerLazySingleton(() => CreateClientUseCase(sl()))
    ..registerLazySingleton(() => UpdateClientUseCase(sl()))
    ..registerLazySingleton(() => DeleteClientUseCase(sl()))

    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => ClientBloc(
        getClientsUseCase: sl(),
        searchClientsUseCase: sl(),
        createClientUseCase: sl(),
        updateClientUseCase: sl(),
        deleteClientUseCase: sl(),
      ),
    );
}
