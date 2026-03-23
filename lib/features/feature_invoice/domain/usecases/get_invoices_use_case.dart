import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Retrieves a filtered list of invoices.
class GetInvoicesUseCase extends UseCase<List<Invoice>, GetInvoicesParams> {
  GetInvoicesUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, List<Invoice>>> call(GetInvoicesParams params) {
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
