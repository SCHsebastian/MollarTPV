import 'package:drift/drift.dart';
import 'package:feature_client/src/data/datasources/client_dao.dart';
import 'package:feature_client/src/data/repositories/client_repository_impl.dart';
import 'package:feature_client/src/domain/usecases/create_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/delete_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/get_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/search_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/form/client_form_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Registers all client feature dependencies in the service locator.
///
/// Registration order: DAOs → Repositories → Use Cases → BLoCs → Cubits.
///
/// The caller must ensure a [GeneratedDatabase] and [EventBus] are already
/// registered in [sl] before calling this function.
void registerClientFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => ClientDao(sl<GeneratedDatabase>()))

    // --- Repositories ---
    ..registerLazySingleton<ClientRepository>(
      () => ClientRepositoryImpl(clientDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetClientsUseCase(sl()))
    ..registerLazySingleton(() => SearchClientsUseCase(sl()))
    ..registerLazySingleton(
      () => CreateClientUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(
      () => UpdateClientUseCase(sl(), eventBus: sl<EventBus>()),
    )
    ..registerLazySingleton(
      () => DeleteClientUseCase(sl(), eventBus: sl<EventBus>()),
    )

    // --- Screen BLoC (factory: new instance per screen) ---
    ..registerFactory(
      () => ClientBloc(
        getClientsUseCase: sl(),
        searchClientsUseCase: sl(),
        deleteClientUseCase: sl(),
      ),
    )

    // --- Form Cubit (factory: new instance per dialog) ---
    ..registerFactory(
      () => ClientFormCubit(
        createClientUseCase: sl(),
        updateClientUseCase: sl(),
      ),
    );
}
