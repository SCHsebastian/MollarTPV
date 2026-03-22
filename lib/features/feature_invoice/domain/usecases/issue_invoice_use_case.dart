import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';

/// Issues (creates) a new invoice in the system.
///
/// Even though this currently just delegates to the repository, having
/// a dedicated Use Case ensures:
/// 1. A single entry point for this operation.
/// 2. A place to add validation or business rules later.
/// 3. Strict architectural consistency across the codebase.
class IssueInvoiceUseCase extends UseCase<Invoice, IssueInvoiceParams> {
  IssueInvoiceUseCase(this._repository);

  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Invoice>> call(IssueInvoiceParams params) {
    return _repository.issueInvoice(
      lineItems: params.lineItems,
    );
  }
}

/// Parameters required to issue a new invoice.
class IssueInvoiceParams {
  const IssueInvoiceParams({
    required this.lineItems,
  });

  final List<InvoiceLineItem> lineItems;
}
