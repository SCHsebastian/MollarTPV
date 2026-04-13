import 'package:drift/drift.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_pos/feature_pos.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_event_store/mollar_event_store.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/database/app_database.dart';
import 'package:mollar_tpv/src/dev/dev_seed_bloc.dart';
import 'package:mollar_tpv/src/dev/seed_service.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/register_hub_use_case.dart';
import 'package:mollar_tpv/src/events/persistent_event_bus.dart';
import 'package:mollar_tpv/src/events/register_domain_events.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:mollar_tpv/src/services/startup_chain_verifier.dart';
import 'package:mollar_tpv/src/sync/app_table_sync_adapter.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';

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
  // --- Core: Event Store & Event Bus ---
  // NOTE: DeviceRegistry is registered here early because Settings feature
  // DI requires it at registration time.
  sl
    ..registerLazySingleton<GeneratedDatabase>(() => db)
    ..registerLazySingleton(() => db)
    ..registerLazySingleton<EventStore>(() => DriftEventStore(db))
    ..registerLazySingleton<EventDeserializer>(
      buildEventDeserializerRegistry,
    )
    ..registerLazySingleton<EventBus>(
      () => PersistentEventBus(
        eventStore: sl<EventStore>(),
        eventDeserializer: sl<EventDeserializer>(),
      ),
      dispose: (bus) => (bus as PersistentEventBus).dispose(),
    )

    // --- Sync (partial — DeviceRegistry required by Settings feature) ---
    ..registerLazySingleton<DeviceRegistry>(DeviceRegistry.new);

  // --- Feature: Settings ---
  // Must be registered before Invoice: provides BusinessConfigRepository.
  registerSettingsFeature(sl, deviceRegistry: sl<DeviceRegistry>());

  // --- Feature: Client ---
  registerClientFeature(sl);

  // --- Feature: Invoice ---
  registerInvoiceFeature(sl);

  // --- Feature: Catalog ---
  registerCatalogFeature(sl);

  // --- Feature: POS ---
  registerPosFeature(sl);

  // --- App: Onboarding Guard, Startup Chain Verifier ---
  // --- Sync (remainder): HubElector, DeviceIdService, AppTableSyncAdapter ---
  // NOTE: SyncEngine is NOT registered here.
  // It is built and registered in SyncEngineInitializer.initialize()
  // after the real deviceId is loaded from DeviceIdService.
  sl
    ..registerLazySingleton(
      () => OnboardingGuard(
        repository: sl<BusinessConfigRepository>(),
      ),
    )
    ..registerLazySingleton(
      () => StartupChainVerifier(
        verifyAllHashChains: sl<VerifyAllHashChainsUseCase>(),
      ),
    )
    ..registerLazySingleton<HubElector>(HubElector.new)
    ..registerLazySingleton<DeviceIdService>(DeviceIdService.new)
    ..registerLazySingleton<AppTableSyncAdapter>(
      () => AppTableSyncAdapter(sl<AppDatabase>()),
    )
    ..registerLazySingleton<SyncEngineInitializer>(
      () => SyncEngineInitializer(
        adapter: sl<AppTableSyncAdapter>(),
        deviceRegistry: sl<DeviceRegistry>(),
        deviceRepository: sl<DeviceRepository>(),
        sl: sl,
      ),
    )
    ..registerLazySingleton<RegisterHubUseCase>(
      () => RegisterHubUseCase(
        deviceRepository: sl<DeviceRepository>(),
        deviceIdService: sl<DeviceIdService>(),
        eventBus: sl<EventBus>(),
      ),
    )
    ..registerLazySingleton<EnrollAsTerminalUseCase>(
      () => EnrollAsTerminalUseCase(
        deviceIdService: sl<DeviceIdService>(),
        eventBus: sl<EventBus>(),
      ),
    )
    ..registerSingleton<DeviceEnrollmentGuard>(
      DeviceEnrollmentGuard(deviceIdService: sl<DeviceIdService>()),
    );

  // --- Dev: Seed Service (dev mode only) ---
  if (config.environment == AppEnvironment.dev) {
    sl
      ..registerLazySingleton(
        () => SeedService(
          businessConfigRepository: sl<BusinessConfigRepository>(),
          categoryRepository: sl<CategoryRepository>(),
          productRepository: sl<ProductRepository>(),
          complementRepository: sl<ComplementRepository>(),
          clientRepository: sl<ClientRepository>(),
        ),
      )
      ..registerFactory(
        () => DevSeedBloc(seedService: sl<SeedService>()),
      );
  }
}
