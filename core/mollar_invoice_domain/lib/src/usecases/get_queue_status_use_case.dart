import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/submission_repository.dart';

/// Returns the current AEAT submission queue status.
class GetQueueStatusUseCase extends UseCase<SubmissionQueueStatus, NoParams> {
  GetQueueStatusUseCase({required SubmissionRepository submissionRepository})
      : _submissionRepository = submissionRepository;

  final SubmissionRepository _submissionRepository;

  @override
  Future<Either<Failure, SubmissionQueueStatus>> execute(NoParams params) {
    return _submissionRepository.getQueueStatus();
  }
}
