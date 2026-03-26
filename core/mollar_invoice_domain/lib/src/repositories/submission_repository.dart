import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';

/// Submission status for AEAT queue entries.
enum SubmissionStatus {
  pending,
  sent,
  failed,
  acknowledged,
  rejected,
}

/// Summary of the current submission queue state.
class SubmissionQueueStatus {
  const SubmissionQueueStatus({
    required this.pendingCount,
    required this.failedCount,
    required this.rejectedCount,
  });

  final int pendingCount;
  final int failedCount;
  final int rejectedCount;

  bool get hasIssues => failedCount > 0 || rejectedCount > 0;
  bool get allSynced => pendingCount == 0 && failedCount == 0;
  int get totalPending => pendingCount + failedCount;
}

/// A single submission queue entry for UI display.
class SubmissionEntry {
  const SubmissionEntry({
    required this.id,
    required this.invoiceId,
    required this.status,
    required this.attempts,
    required this.createdAt,
    this.lastAttemptAt,
    this.errorCode,
    this.aeatCsv,
  });

  final String id;
  final String invoiceId;
  final SubmissionStatus status;
  final int attempts;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final String? errorCode;
  final String? aeatCsv;
}

/// Domain contract for AEAT submission operations.
abstract class SubmissionRepository {
  /// Queues an invoice for AEAT submission.
  /// Generates XML and adds to the pending_submissions table.
  Future<Either<Failure, void>> queueInvoiceForSubmission(String invoiceId);

  /// Returns the current queue status summary.
  Future<Either<Failure, SubmissionQueueStatus>> getQueueStatus();

  /// Returns all submissions matching the given statuses.
  Future<Either<Failure, List<SubmissionEntry>>> getSubmissions(
    List<SubmissionStatus> statuses,
  );

  /// Retries a failed or rejected submission.
  Future<Either<Failure, void>> retrySubmission(String submissionId);

  /// Returns a stream of queue status updates for real-time UI.
  Stream<SubmissionQueueStatus> watchQueueStatus();
}
