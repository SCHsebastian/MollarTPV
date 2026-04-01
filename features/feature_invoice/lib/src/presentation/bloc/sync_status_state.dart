import 'package:equatable/equatable.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Status enum for [SyncStatusState].
enum SyncStatusStatus { initial, loading, success, failure }

/// Single Equatable data class state for [SyncStatusBloc].
///
/// Replaces the former sealed class hierarchy. All data fields are always
/// accessible, which enables the stale-data-while-reloading pattern.
class SyncStatusState extends Equatable {
  const SyncStatusState({
    this.status = SyncStatusStatus.initial,
    this.queueStatus,
    this.failedSubmissions = const [],
    this.error,
  });

  final SyncStatusStatus status;
  final SubmissionQueueStatus? queueStatus;
  final List<SubmissionEntry> failedSubmissions;
  final Failure? error;

  bool get isLoading => status == SyncStatusStatus.loading;

  SyncStatusState copyWith({
    SyncStatusStatus? status,
    SubmissionQueueStatus? queueStatus,
    List<SubmissionEntry>? failedSubmissions,
    Failure? error,
  }) => SyncStatusState(
    status: status ?? this.status,
    queueStatus: queueStatus ?? this.queueStatus,
    failedSubmissions: failedSubmissions ?? this.failedSubmissions,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, queueStatus, failedSubmissions, error];
}
