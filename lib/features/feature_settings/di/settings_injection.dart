import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/features/feature_settings/data/datasources/business_config_dao.dart';
import 'package:mollar_tpv/features/feature_settings/data/repositories/business_config_repository_impl.dart';

/// Registers all settings feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories.
/// Use cases and BLoCs will be added when the settings UI is built (SP1-6).
void registerSettingsFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => BusinessConfigDao(sl()))

    // --- Repositories (registered against core interface) ---
    ..registerLazySingleton<BusinessConfigRepository>(
      () => BusinessConfigRepositoryImpl(businessConfigDao: sl()),
    );
}