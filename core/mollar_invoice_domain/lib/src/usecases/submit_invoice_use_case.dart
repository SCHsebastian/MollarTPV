import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/submission_repository.dart';

/// Queues an invoice for AEAT submission after issuance.
class SubmitInvoiceUseCase extends UseCase<void, SubmitInvoiceParams> {
  SubmitInvoiceUseCase({required SubmissionRepository submissionRepository})
      : _submissionRepository = submissionRepository;

  final SubmissionRepository _submissionRepository;

  @override
  Future<Either<Failure, void>> execute(SubmitInvoiceParams params) {
    return _submissionRepository.queueInvoiceForSubmission(params.invoiceId);
  }
}

class SubmitInvoiceParams {
  const SubmitInvoiceParams({required this.invoiceId});
  final String invoiceId;
}
