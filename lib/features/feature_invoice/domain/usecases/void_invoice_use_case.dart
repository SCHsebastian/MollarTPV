import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Voids (cancels) an invoice by its ID.
class VoidInvoiceUseCase extends UseCase<void, String> {
  VoidInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, void>> call(String invoiceId) {
    return _repository.voidInvoice(invoiceId);
  }
}
