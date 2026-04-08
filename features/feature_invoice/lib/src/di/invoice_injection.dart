import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/repositories/invoice_hash_repository_impl.dart';
import 'package:feature_invoice/src/data/repositories/invoice_repository_impl.dart';
import 'package:feature_invoice/src/data/repositories/submission_repository_impl.dart';
import 'package:feature_invoice/src/data/services/aeat_certificate_service.dart';
import 'package:feature_invoice/src/data/services/aeat_submission_service.dart';
import 'package:feature_invoice/src/data/services/submission_queue_manager.dart';
import 'package:feature_invoice/src/data/services/xml_generation_service.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_bloc.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_network/mollar_network.dart';

/// Registers all invoice feature dependencies in the service locator.
///
/// Called once during app initialization from the global DI setup.
/// Registration order: DAO -> Repository -> Use Cases -> BLoCs.
void registerInvoiceFeature(GetIt sl) {
  sl
    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => InvoiceListBloc(getInvoicesUseCase: sl()),
    )
    ..registerFactory(
      () => InvoiceDetailBloc(
        getInvoice: sl(),
        voidInvoice: sl(),
        exportInvoice: sl(),
        configRepository: sl<BusinessConfigRepository>(),
      ),
    )
    ..registerFactory(
      () => RectificativaBloc(
        getInvoice: sl(),
        issueRectificativa: sl(),
      ),
    )
    ..registerFactory(
      () => SyncStatusBloc(
        getQueueStatus: sl(),
        getSubmissions: sl(),
        retrySubmission: sl(),
      ),
    )
    ..registerFactoryParam<PaymentBloc, double, void>(
      (total, _) => PaymentBloc(total: total),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => IssueInvoiceUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
          eventBus: sl<EventBus>(),
        ))
    ..registerLazySingleton(() => ProcessSaleUseCase(
          issueInvoice: sl(),
          submitInvoice: sl(),
          eventBus: sl<EventBus>(),
        ))
    ..registerLazySingleton(() => GetInvoicesUseCase(sl()))
    ..registerLazySingleton(() => GetInvoiceUseCase(sl()))
    ..registerLazySingleton(() => VoidInvoiceUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
          eventBus: sl<EventBus>(),
        ))
    ..registerLazySingleton(() => IssueRectificativaUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
          eventBus: sl<EventBus>(),
        ))
    ..registerLazySingleton(() => ExportInvoiceUseCase(sl()))
    ..registerLazySingleton(() => VerifyHashChainUseCase(
          hashRepository: sl(),
          hashService: sl(),
        ))
    ..registerLazySingleton(() => VerifyAllHashChainsUseCase(
          hashRepository: sl(),
          verifyHashChain: sl(),
        ))
    ..registerLazySingleton(() => SubmitInvoiceUseCase(
          submissionRepository: sl(),
        ))
    ..registerLazySingleton(() => GetQueueStatusUseCase(
          submissionRepository: sl(),
        ))
    ..registerLazySingleton(() => GetSubmissionsUseCase(
          submissionRepository: sl(),
        ))
    ..registerLazySingleton(() => RetrySubmissionUseCase(
          submissionRepository: sl(),
        ))

    // --- Domain Services ---
    ..registerLazySingleton(
      () => const InvoiceHashService(),
    )
    ..registerLazySingleton(
      () => const XmlGenerationService(),
    )

    // --- Platform / Infra ---
    ..registerLazySingleton(Connectivity.new)
    ..registerLazySingleton(AeatEnvironment.fromDefine)

    // --- Data Services ---
    ..registerLazySingleton(
      () => AeatCertificateService(
        certAssetPath: 'assets/certs/aeat_client.p12',
        certPassword: const String.fromEnvironment(
          'AEAT_CERT_PASSWORD',
          defaultValue: '',
        ),
      ),
    )
    ..registerLazySingleton(
      () => AeatSubmissionService(
        dio: sl<MollarDio>().dio,
        submissionUrl: sl<AeatEnvironment>().soapEndpoint,
      ),
    )
    ..registerLazySingleton(
      () => SubmissionQueueManager(
        invoiceDao: sl(),
        submissionService: sl(),
        connectivity: sl(),
      ),
    )

    // --- Repositories ---
    ..registerLazySingleton(
      () => InvoiceQrService(
        baseUrl: sl<EnvironmentConfig>().aeatQrBaseUrl,
      ),
    )
    ..registerLazySingleton(() => const ReceiptPdfBuilder())
    ..registerLazySingleton<InvoiceRepository>(
      () => InvoiceRepositoryImpl(
        invoiceDao: sl(),
        hashService: sl(),
        configRepository: sl(),
        qrService: sl(),
        pdfBuilder: sl(),
      ),
    )
    ..registerLazySingleton<InvoiceHashRepository>(
      () => InvoiceHashRepositoryImpl(invoiceDao: sl()),
    )
    ..registerLazySingleton<SubmissionRepository>(
      () => SubmissionRepositoryImpl(
        invoiceDao: sl(),
        xmlService: sl(),
        configRepository: sl(),
        clientRepository: sl(),
        queueManager: sl(),
      ),
    )

    // --- DAO ---
    ..registerLazySingleton(() => InvoiceDao(sl<GeneratedDatabase>()));
}
