import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Exports an invoice to PDF.
class ExportInvoiceUseCase extends UseCase<String, String> {
  ExportInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, String>> call(String invoiceId) {
    return _repository.exportInvoiceToPdf(invoiceId);
  }
}
