import 'package:drift/drift.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/repositories/invoice_hash_repository_impl.dart';
import 'package:feature_invoice/src/data/repositories/invoice_repository_impl.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_bloc.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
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

    // --- Use Cases ---
    ..registerLazySingleton(() => IssueInvoiceUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
        ))
    ..registerLazySingleton(() => ProcessSaleUseCase(
          issueInvoice: sl(),
        ))
    ..registerLazySingleton(() => GetInvoicesUseCase(sl()))
    ..registerLazySingleton(() => GetInvoiceUseCase(sl()))
    ..registerLazySingleton(() => VoidInvoiceUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
        ))
    ..registerLazySingleton(() => IssueRectificativaUseCase(
          invoiceRepository: sl(),
          businessConfigRepository: sl(),
        ))
    ..registerLazySingleton(() => ExportInvoiceUseCase(sl()))
    ..registerLazySingleton(() => VerifyHashChainUseCase(
          hashRepository: sl(),
          hashService: sl(),
        ))

    // --- Domain Services ---
    ..registerLazySingleton(
      () => const InvoiceHashService(),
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

    // --- DAO ---
    ..registerLazySingleton(() => InvoiceDao(sl<GeneratedDatabase>()));
}
