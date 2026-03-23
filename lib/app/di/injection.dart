import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/app/router/onboarding_guard.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/di/catalog_injection.dart';
import 'package:mollar_tpv/features/feature_client/di/client_injection.dart';
import 'package:mollar_tpv/features/feature_invoice/di/invoice_injection.dart';
import 'package:mollar_tpv/features/feature_pos/di/pos_injection.dart';
import 'package:mollar_tpv/features/feature_settings/di/settings_injection.dart';

/// Global service locator instance.
final GetIt sl = GetIt.instance;

/// Initializes all dependency injection registrations.
///
/// Called once at app startup before `runApp`.
/// Each feature provides its own registration function,
/// keeping the global setup clean and modular.
Future<void> initDependencies() async {
  // --- Core: Database ---
  sl.registerLazySingleton(AppDatabase.new);

  // --- Feature: Invoice ---
  registerInvoiceFeature(sl);

  // --- Feature: Catalog ---
  registerCatalogFeature(sl);

  // --- Feature: POS ---
  registerPosFeature(sl);

  // --- Feature: Settings ---
  registerSettingsFeature(sl);

  // --- Feature: Client ---
  registerClientFeature(sl);

  // --- App: Onboarding Guard ---
  sl.registerLazySingleton(
    () => OnboardingGuard(repository: sl<BusinessConfigRepository>()),
  );
}
