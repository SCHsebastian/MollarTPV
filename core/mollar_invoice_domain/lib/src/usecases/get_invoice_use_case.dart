import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';

/// Retrieves a single invoice by its ID.
class GetInvoiceUseCase extends UseCase<Invoice, String> {
  GetInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Invoice>> execute(String invoiceId) {
    return _repository.getInvoiceById(invoiceId);
  }
}
