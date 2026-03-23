import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/features/feature_invoice/data/datasources/invoice_dao.dart';
import 'package:mollar_tpv/features/feature_invoice/data/repositories/invoice_repository_impl.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/export_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/void_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';

/// Registers all invoice feature dependencies in the service locator.
///
/// Called once during app initialization from the global DI setup.
/// Registration order: DAO -> Repository -> Use Cases -> BLoCs.
void registerInvoiceFeature(GetIt sl) {
  sl
    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => InvoiceBloc(issueInvoiceUseCase: sl()),
    )
    ..registerFactory(
      () => InvoiceListBloc(getInvoicesUseCase: sl()),
    )
    ..registerFactory(
      () => InvoiceDetailBloc(
        getInvoice: sl(),
        voidInvoice: sl(),
        exportInvoice: sl(),
      ),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => IssueInvoiceUseCase(sl()))
    ..registerLazySingleton(() => GetInvoicesUseCase(sl()))
    ..registerLazySingleton(() => GetInvoiceUseCase(sl()))
    ..registerLazySingleton(() => VoidInvoiceUseCase(sl()))
    ..registerLazySingleton(() => ExportInvoiceUseCase(sl()))

    // --- Repository ---
    ..registerLazySingleton<InvoiceRepository>(
      () => InvoiceRepositoryImpl(invoiceDao: sl()),
    )

    // --- DAO ---
    ..registerLazySingleton(() => InvoiceDao(sl()));
}
