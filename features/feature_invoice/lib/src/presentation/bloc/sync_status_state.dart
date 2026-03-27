import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

part 'sync_status_state.freezed.dart';

/// Immutable states emitted by [SyncStatusBloc].
@freezed
sealed class SyncStatusState with _$SyncStatusState {
  const factory SyncStatusState.initial() = SyncStatusInitial;

  const factory SyncStatusState.loading() = SyncStatusLoading;

  const factory SyncStatusState.loaded({
    required SubmissionQueueStatus queueStatus,
    @Default([]) List<SubmissionEntry> failedSubmissions,
  }) = SyncStatusLoaded;

  const factory SyncStatusState.error(String message) = SyncStatusError;
}
