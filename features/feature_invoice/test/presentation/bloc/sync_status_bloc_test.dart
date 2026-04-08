import 'package:bloc_test/bloc_test.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_event.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockGetQueueStatusUseCase extends Mock
    implements GetQueueStatusUseCase {}

class MockGetSubmissionsUseCase extends Mock implements GetSubmissionsUseCase {}

class MockRetrySubmissionUseCase extends Mock
    implements RetrySubmissionUseCase {}

void main() {
  late MockGetQueueStatusUseCase mockQueueStatus;
  late MockGetSubmissionsUseCase mockGetSubmissions;
  late MockRetrySubmissionUseCase mockRetry;

  const emptyQueueStatus = SubmissionQueueStatus(
    pendingCount: 0,
    failedCount: 0,
    rejectedCount: 0,
  );

  final failedEntry = SubmissionEntry(
    id: 'sub-1',
    invoiceId: 'inv-1',
    status: SubmissionStatus.failed,
    attempts: 3,
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockQueueStatus = MockGetQueueStatusUseCase();
    mockGetSubmissions = MockGetSubmissionsUseCase();
    mockRetry = MockRetrySubmissionUseCase();
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const GetSubmissionsParams(statuses: []),
    );
    registerFallbackValue(
      const RetrySubmissionParams(submissionId: ''),
    );
  });

  SyncStatusBloc buildBloc() => SyncStatusBloc(
        getQueueStatus: mockQueueStatus,
        getSubmissions: mockGetSubmissions,
        retrySubmission: mockRetry,
      );

  // ---------------------------------------------------------------------------
  // SyncStatusStarted
  // ---------------------------------------------------------------------------
  group('SyncStatusStarted', () {
    blocTest<SyncStatusBloc, SyncStatusState>(
      'emits success state with queue status and empty failed list',
      setUp: () {
        when(() => mockQueueStatus(any()))
            .thenAnswer((_) async => const Right(emptyQueueStatus));
        when(() => mockGetSubmissions(any()))
            .thenAnswer((_) async => const Right([]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const SyncStatusEvent.started()),
      expect: () => [
        const SyncStatusState(
          status: SyncStatusStatus.success,
          queueStatus: emptyQueueStatus,
        ),
      ],
    );

    blocTest<SyncStatusBloc, SyncStatusState>(
      'emits success with failed submissions when present',
      setUp: () {
        when(() => mockQueueStatus(any())).thenAnswer(
          (_) async => const Right(
            SubmissionQueueStatus(
              pendingCount: 0,
              failedCount: 1,
              rejectedCount: 0,
            ),
          ),
        );
        when(() => mockGetSubmissions(any()))
            .thenAnswer((_) async => Right([failedEntry]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const SyncStatusEvent.started()),
      expect: () => [
        SyncStatusState(
          status: SyncStatusStatus.success,
          queueStatus: const SubmissionQueueStatus(
            pendingCount: 0,
            failedCount: 1,
            rejectedCount: 0,
          ),
          failedSubmissions: [failedEntry],
        ),
      ],
    );

    blocTest<SyncStatusBloc, SyncStatusState>(
      'emits failure when getQueueStatus fails',
      setUp: () {
        when(() => mockQueueStatus(any())).thenAnswer(
          (_) async => const Left(CacheFailure('db error')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const SyncStatusEvent.started()),
      expect: () => [
        const SyncStatusState(
          status: SyncStatusStatus.failure,
          error: CacheFailure('db error'),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // SyncStatusRefreshed
  // ---------------------------------------------------------------------------
  group('SyncStatusRefreshed', () {
    blocTest<SyncStatusBloc, SyncStatusState>(
      'reloads the queue status',
      setUp: () {
        when(() => mockQueueStatus(any()))
            .thenAnswer((_) async => const Right(emptyQueueStatus));
        when(() => mockGetSubmissions(any()))
            .thenAnswer((_) async => const Right([]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const SyncStatusEvent.refreshed()),
      expect: () => [
        const SyncStatusState(
          status: SyncStatusStatus.success,
          queueStatus: emptyQueueStatus,
        ),
      ],
      verify: (_) =>
          verify(() => mockQueueStatus(const NoParams())).called(1),
    );
  });

  // ---------------------------------------------------------------------------
  // RetrySubmissionEvent
  // ---------------------------------------------------------------------------
  group('RetrySubmissionEvent', () {
    blocTest<SyncStatusBloc, SyncStatusState>(
      'calls retry use case then reloads status',
      setUp: () {
        when(() => mockRetry(any()))
            .thenAnswer((_) async => const Right(null));
        when(() => mockQueueStatus(any()))
            .thenAnswer((_) async => const Right(emptyQueueStatus));
        when(() => mockGetSubmissions(any()))
            .thenAnswer((_) async => const Right([]));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const SyncStatusEvent.retrySubmission('sub-1')),
      verify: (_) {
        verify(
          () => mockRetry(
            const RetrySubmissionParams(submissionId: 'sub-1'),
          ),
        ).called(1);
        verify(() => mockQueueStatus(const NoParams())).called(1);
      },
    );
  });
}
