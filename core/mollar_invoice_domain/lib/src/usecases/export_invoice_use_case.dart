import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';

/// Exports an invoice to PDF.
class ExportInvoiceUseCase extends UseCase<String, String> {
  ExportInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, String>> execute(String invoiceId) {
    return _repository.exportInvoiceToPdf(invoiceId);
  }
}
