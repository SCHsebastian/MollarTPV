import 'dart:async';

import 'package:mollar_core/mollar_core.dart';

class SyncScheduler {
  SyncScheduler({
    required Future<void> Function() onSync,
    this.interval = const Duration(seconds: 15),
  }) : _onSync = onSync;

  final Future<void> Function() _onSync;
  final Duration interval;
  Timer? _timer;
  int _consecutiveFailures = 0;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _tick());
    AppLogger.instance.info(
      'Sync scheduler started (every ${interval.inSeconds}s)',
      tag: 'SyncScheduler',
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> syncNow() async => _tick();

  Future<void> _tick() async {
    try {
      await _onSync();
      _consecutiveFailures = 0;
    } on Exception catch (e) {
      _consecutiveFailures++;
      AppLogger.instance.warning(
        'Sync failed (attempt $_consecutiveFailures): $e',
        tag: 'SyncScheduler',
      );
      if (_consecutiveFailures >= 5) {
        stop();
        final backoff = Duration(seconds: interval.inSeconds * 4);
        _timer = Timer(backoff, () {
          _consecutiveFailures = 0;
          start();
        });
        AppLogger.instance.info(
          'Backing off for ${backoff.inSeconds}s',
          tag: 'SyncScheduler',
        );
      }
    }
  }
}
