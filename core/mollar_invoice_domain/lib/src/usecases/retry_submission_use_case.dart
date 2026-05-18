import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/submission_repository.dart';

/// Retries a failed or rejected AEAT submission.
class RetrySubmissionUseCase extends UseCase<void, RetrySubmissionParams> {
  RetrySubmissionUseCase({required SubmissionRepository submissionRepository})
      : _submissionRepository = submissionRepository;

  final SubmissionRepository _submissionRepository;

  @override
  Future<Either<Failure, void>> execute(RetrySubmissionParams params) {
    return _submissionRepository.retrySubmission(params.submissionId);
  }
}

class RetrySubmissionParams {
  const RetrySubmissionParams({required this.submissionId});
  final String submissionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetrySubmissionParams && other.submissionId == submissionId;

  @override
  int get hashCode => submissionId.hashCode;
}
