import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';

/// Voids (cancels) an invoice by its ID.
class VoidInvoiceUseCase extends UseCase<void, String> {
  VoidInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, void>> call(String invoiceId) {
    return _repository.voidInvoice(invoiceId);
  }
}
