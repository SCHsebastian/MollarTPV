import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_status_event.freezed.dart';

/// Events dispatched to [SyncStatusBloc].
@freezed
sealed class SyncStatusEvent with _$SyncStatusEvent {
  const factory SyncStatusEvent.started() = SyncStatusStarted;

  const factory SyncStatusEvent.refreshed() = SyncStatusRefreshed;

  const factory SyncStatusEvent.retrySubmission(String submissionId) =
      RetrySubmissionEvent;
}
