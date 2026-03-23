import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Retrieves a single invoice by its ID.
class GetInvoiceUseCase extends UseCase<Invoice, String> {
  GetInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Invoice>> call(String invoiceId) {
    return _repository.getInvoiceById(invoiceId);
  }
}
