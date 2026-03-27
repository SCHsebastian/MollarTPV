import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/services/aeat_submission_service.dart';
import 'package:mollar_core/mollar_core.dart';

/// Manages the AEAT submission queue with connectivity awareness
/// and exponential backoff retry logic.
///
/// Think of this like Android's WorkManager — it processes queued
/// submissions in chronological order, pausing when offline and
/// resuming when connectivity is restored.
class SubmissionQueueManager {
  SubmissionQueueManager({
    required InvoiceDao invoiceDao,
    required AeatSubmissionService submissionService,
    required Connectivity connectivity,
  })  : _invoiceDao = invoiceDao,
        _submissionService = submissionService,
        _connectivity = connectivity;

  final InvoiceDao _invoiceDao;
  final AeatSubmissionService _submissionService;
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _processTimer;
  bool _isProcessing = false;
  bool _isOnline = false; // Start as offline so first check triggers processing
  bool _isStarted = false;

  /// Maximum retry attempts before marking as failed.
  static const int maxRetries = 10;

  static const List<Duration> _backoffDurations = [
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 15),
    Duration(hours: 1),
  ];

  final _statusController = StreamController<Map<String, int>>.broadcast();

  /// Stream of queue status updates (status -> count).
  Stream<Map<String, int>> get statusStream => _statusController.stream;

  /// Starts the queue manager. Listens for connectivity changes
  /// and begins processing pending submissions.
  void start() {
    if (_isStarted) return;
    _isStarted = true;

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );

    // Check initial connectivity and start processing
    _connectivity.checkConnectivity().then(_onConnectivityChanged);

    // Periodic drain: pick up newly queued submissions every 30 seconds
    _processTimer?.cancel();
    _processTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(_processQueue()),
    );
  }

  /// Stops the queue manager and cleans up resources.
  void dispose() {
    _isStarted = false;
    _connectivitySubscription?.cancel();
    _processTimer?.cancel();
    _statusController.close();
  }

  /// Triggers immediate queue processing (e.g., after a new invoice is queued).
  Future<void> processNow() async {
    if (_isOnline && !_isProcessing) {
      await _processQueue();
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final wasOnline = _isOnline;
    _isOnline = results.any((r) => r != ConnectivityResult.none);

    if (_isOnline && !wasOnline) {
      AppLogger.instance.info(
        'Connectivity restored, resuming submission queue',
        tag: 'SubmissionQueue',
      );
      unawaited(_processQueue());
    } else if (!_isOnline && wasOnline) {
      AppLogger.instance.info(
        'Connectivity lost, pausing submission queue',
        tag: 'SubmissionQueue',
      );
      _processTimer?.cancel();
    }
  }

  Future<void> _processQueue() async {
    if (_isProcessing || !_isOnline) return;
    _isProcessing = true;

    try {
      while (_isOnline) {
        final next = await _invoiceDao.getNextPendingSubmission();
        if (next == null) break; // Queue is empty

        // Check if we should wait (backoff)
        if (next.attempts > 0 && next.lastAttemptAt != null) {
          final backoffIndex =
              min(next.attempts - 1, _backoffDurations.length - 1);
          final backoff = _backoffDurations[backoffIndex];
          final nextAttemptAt = next.lastAttemptAt!.add(backoff);

          if (DateTime.now().isBefore(nextAttemptAt)) {
            // Schedule retry after backoff period
            final delay = nextAttemptAt.difference(DateTime.now());
            _processTimer?.cancel();
            _processTimer = Timer(delay, () => unawaited(_processQueue()));
            break;
          }
        }

        // Submit to AEAT
        final result = await _submissionService.submit(next.xmlContent);

        switch (result) {
          case AeatAccepted(:final csv):
            await _invoiceDao.updateSubmissionStatus(
              next.id,
              status: 'acknowledged',
              aeatCsv: csv,
            );
            AppLogger.instance.info(
              'Submission ${next.id} accepted, CSV: $csv',
              tag: 'SubmissionQueue',
            );

          case AeatRejected(:final errorCode, :final errorMessage):
            // Don't retry validation errors
            await _invoiceDao.updateSubmissionStatus(
              next.id,
              status: 'rejected',
              errorCode: errorCode,
            );
            AppLogger.instance.warning(
              'Submission ${next.id} rejected: $errorCode - $errorMessage',
              tag: 'SubmissionQueue',
            );

          case AeatTransientError(:final message):
            if (next.attempts + 1 >= maxRetries) {
              await _invoiceDao.incrementSubmissionAttempt(
                next.id,
                status: 'failed',
              );
              AppLogger.instance.warning(
                'Submission ${next.id} failed after $maxRetries attempts: '
                '$message',
                tag: 'SubmissionQueue',
              );
            } else {
              await _invoiceDao.incrementSubmissionAttempt(
                next.id,
                status: 'pending',
              );
              AppLogger.instance.info(
                'Submission ${next.id} attempt ${next.attempts + 1} failed: '
                '$message, will retry',
                tag: 'SubmissionQueue',
              );
              // Break to allow backoff
              _notifyStatusChange();
              break;
            }
        }

        _notifyStatusChange();
      }
    } finally {
      _isProcessing = false;
    }
  }

  void _notifyStatusChange() {
    if (!_statusController.isClosed) {
      _invoiceDao.getSubmissionCountsByStatus().then((counts) {
        if (!_statusController.isClosed) {
          _statusController.add(counts);
        }
      });
    }
  }
}
