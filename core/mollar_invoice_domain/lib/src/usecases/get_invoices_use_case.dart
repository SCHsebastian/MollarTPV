import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';

/// Retrieves a filtered list of invoices.
class GetInvoicesUseCase extends UseCase<List<Invoice>, GetInvoicesParams> {
  GetInvoicesUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, List<Invoice>>> execute(GetInvoicesParams params) {
    return _repository.getInvoices(
      startDate: params.startDate,
      endDate: params.endDate,
      statuses: params.statuses,
    );
  }
}

/// Parameters for [GetInvoicesUseCase].
class GetInvoicesParams {
  const GetInvoicesParams({
    this.startDate,
    this.endDate,
    this.statuses = const [],
  });

  final DateTime? startDate;
  final DateTime? endDate;
  final List<InvoiceStatus> statuses;
}
