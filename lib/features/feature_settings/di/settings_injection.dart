import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/features/feature_settings/data/datasources/business_config_dao.dart';
import 'package:mollar_tpv/features/feature_settings/data/repositories/business_config_repository_impl.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/get_business_config_use_case.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/save_business_config_use_case.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_bloc.dart';

/// Registers all settings feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories -> Use Cases -> BLoCs.
void registerSettingsFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => BusinessConfigDao(sl()))

    // --- Repositories (registered against core interface) ---
    ..registerLazySingleton<BusinessConfigRepository>(
      () => BusinessConfigRepositoryImpl(businessConfigDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetBusinessConfigUseCase(sl()))
    ..registerLazySingleton(
      () => SaveBusinessConfigUseCase(sl()),
    )

    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => BusinessSettingsBloc(
        getBusinessConfigUseCase: sl(),
        saveBusinessConfigUseCase: sl(),
      ),
    );
}