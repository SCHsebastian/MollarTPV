import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/submission_repository.dart';

/// Returns submissions filtered by status.
class GetSubmissionsUseCase
    extends UseCase<List<SubmissionEntry>, GetSubmissionsParams> {
  GetSubmissionsUseCase({required SubmissionRepository submissionRepository})
      : _submissionRepository = submissionRepository;

  final SubmissionRepository _submissionRepository;

  @override
  Future<Either<Failure, List<SubmissionEntry>>> execute(
    GetSubmissionsParams params,
  ) {
    return _submissionRepository.getSubmissions(params.statuses);
  }
}

class GetSubmissionsParams {
  const GetSubmissionsParams({required this.statuses});
  final List<SubmissionStatus> statuses;
}
