import 'package:drift/drift.dart';
import 'package:feature_settings/src/data/daos/device_dao.dart';
import 'package:feature_settings/src/data/datasources/business_config_dao.dart';
import 'package:feature_settings/src/data/repositories/business_config_repository_impl.dart';
import 'package:feature_settings/src/data/repositories/device_repository_impl.dart';
import 'package:feature_settings/src/domain/usecases/get_business_config_use_case.dart';
import 'package:feature_settings/src/domain/usecases/save_business_config_use_case.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';

/// Registers all settings feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories -> Use Cases -> BLoCs.
///
/// The caller must ensure a [GeneratedDatabase] instance is already registered
/// in [sl] before calling this function (handled by the app-level DI setup).
/// [deviceRegistry] is provided by the app-level DI.
void registerSettingsFeature(
  GetIt sl, {
  required DeviceRegistry deviceRegistry,
}) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(
      () => BusinessConfigDao(sl<GeneratedDatabase>()),
    )
    ..registerLazySingleton(() => DeviceDao(sl<GeneratedDatabase>()))

    // --- Repositories (registered against core interface) ---
    ..registerLazySingleton<BusinessConfigRepository>(
      () => BusinessConfigRepositoryImpl(businessConfigDao: sl()),
    )
    ..registerLazySingleton<DeviceRepository>(
      () => DeviceRepositoryImpl(dao: sl<DeviceDao>()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetBusinessConfigUseCase(sl()))
    ..registerLazySingleton(
      () => SaveBusinessConfigUseCase(sl(), eventBus: sl<EventBus>()),
    )

    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => BusinessSettingsBloc(
        getBusinessConfigUseCase: sl(),
        saveBusinessConfigUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => DeviceManagementBloc(
        deviceRepository: sl<DeviceRepository>(),
        deviceRegistry: deviceRegistry,
      ),
    );
}
