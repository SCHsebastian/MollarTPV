import 'dart:async';

import 'package:feature_invoice/src/presentation/bloc/sync_status_event.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// BLoC that manages the AEAT submission queue status and retries.
///
/// Think of this as the ViewModel for the sync indicator — it polls the
/// queue every 10 seconds and provides a reactive view of pending / failed
/// submissions.
class SyncStatusBloc extends Bloc<SyncStatusEvent, SyncStatusState> {
  SyncStatusBloc({
    required GetQueueStatusUseCase getQueueStatus,
    required GetSubmissionsUseCase getSubmissions,
    required RetrySubmissionUseCase retrySubmission,
  }) : _getQueueStatus = getQueueStatus,
       _getSubmissions = getSubmissions,
       _retrySubmission = retrySubmission,
       super(const SyncStatusState()) {
    on<SyncStatusStarted>(_onStarted);
    on<SyncStatusRefreshed>(_onRefreshed);
    on<RetrySubmissionEvent>(_onRetry);
  }

  final GetQueueStatusUseCase _getQueueStatus;
  final GetSubmissionsUseCase _getSubmissions;
  final RetrySubmissionUseCase _retrySubmission;
  Timer? _pollTimer;

  Future<void> _onStarted(
    SyncStatusStarted event,
    Emitter<SyncStatusState> emit,
  ) async {
    await _loadStatus(emit);

    // Poll every 10 seconds for background sync updates.
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      add(const SyncStatusRefreshed());
    });
  }

  Future<void> _onRefreshed(
    SyncStatusRefreshed event,
    Emitter<SyncStatusState> emit,
  ) async {
    await _loadStatus(emit);
  }

  Future<void> _onRetry(
    RetrySubmissionEvent event,
    Emitter<SyncStatusState> emit,
  ) async {
    await _retrySubmission(
      RetrySubmissionParams(submissionId: event.submissionId),
    );
    await _loadStatus(emit);
  }

  Future<void> _loadStatus(Emitter<SyncStatusState> emit) async {
    final statusResult = await _getQueueStatus(const NoParams());

    await statusResult.fold(
      (failure) async {
        emit(state.copyWith(status: SyncStatusStatus.failure, error: failure));
      },
      (queueStatus) async {
        // Also load failed/rejected submissions for the detail view.
        final failedResult = await _getSubmissions(
          const GetSubmissionsParams(
            statuses: [SubmissionStatus.failed, SubmissionStatus.rejected],
          ),
        );

        final failedList = failedResult.fold(
          (_) => <SubmissionEntry>[],
          (entries) => entries,
        );

        emit(
          state.copyWith(
            status: SyncStatusStatus.success,
            queueStatus: queueStatus,
            failedSubmissions: failedList,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
