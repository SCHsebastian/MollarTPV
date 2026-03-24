import 'package:drift/drift.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_pos/feature_pos.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_tpv/src/database/app_database.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:mollar_tpv/src/services/startup_chain_verifier.dart';

/// Global service locator instance.
final GetIt sl = GetIt.instance;

/// Initializes all dependency injection registrations.
///
/// Called once at app startup before `runApp`.
/// Each feature provides its own registration function,
/// keeping the global setup clean and modular.
///
/// [config] provides environment-specific URLs and settings.
Future<void> initDependencies({
  required EnvironmentConfig config,
}) async {
  // --- Core: Environment & Network ---
  sl
    ..registerSingleton<EnvironmentConfig>(config)
    ..registerLazySingleton(() => MollarDio(config));

  // --- Core: Database ---
  final db = AppDatabase();
  sl
    ..registerLazySingleton<GeneratedDatabase>(() => db)
    ..registerLazySingleton(() => db);

  // --- Feature: Settings ---
  // Must be registered before Invoice: provides BusinessConfigRepository.
  registerSettingsFeature(sl);

  // --- Feature: Client ---
  registerClientFeature(sl);

  // --- Feature: Invoice ---
  registerInvoiceFeature(sl);

  // --- Feature: Catalog ---
  registerCatalogFeature(sl);

  // --- Feature: POS ---
  registerPosFeature(sl);

  // --- App: Onboarding Guard ---
  sl
    ..registerLazySingleton(
      () => OnboardingGuard(
        repository: sl<BusinessConfigRepository>(),
      ),
    )

    // --- App: Startup Chain Verifier ---
    ..registerLazySingleton(
      () => StartupChainVerifier(
        verifyHashChain: sl<VerifyHashChainUseCase>(),
      ),
    );
}
