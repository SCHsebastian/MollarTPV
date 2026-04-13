import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';

class InitialSyncPage extends StatefulWidget {
  const InitialSyncPage({super.key});

  @override
  State<InitialSyncPage> createState() => _InitialSyncPageState();
}

class _InitialSyncPageState extends State<InitialSyncPage> {
  static const _pollInterval = Duration(seconds: 2);
  static const _timeout = Duration(seconds: 90);

  Timer? _pollTimer;
  Timer? _timeoutTimer;
  bool _isTimedOut = false;

  @override
  void initState() {
    super.initState();
    _startSync();
  }

  void _startSync() {
    _pollTimer?.cancel();
    _timeoutTimer?.cancel();
    setState(() => _isTimedOut = false);

    // Trigger an immediate pull instead of waiting for the 15-second scheduler.
    sl<SyncEngine>().syncNow();

    _pollTimer = Timer.periodic(_pollInterval, (_) => _checkConfig());

    _timeoutTimer = Timer(_timeout, () {
      _pollTimer?.cancel();
      if (mounted) setState(() => _isTimedOut = true);
    });
  }

  Future<void> _checkConfig() async {
    final result = await sl<BusinessConfigRepository>().getConfig();
    result.fold(
      (_) {},
      (config) {
        if (config != null && mounted) {
          _pollTimer?.cancel();
          _timeoutTimer?.cancel();
          sl<OnboardingGuard>().markConfigured();
          sl<DeviceEnrollmentGuard>().markEnrolled();
          // Both guards are now satisfied — router sends to '/'.
        }
      },
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isTimedOut) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.wifi_off,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.initialSyncTimeout,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _startSync,
                  child: Text(context.l10n.initialSyncRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            Text(
              context.l10n.initialSyncTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.initialSyncMessage,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
