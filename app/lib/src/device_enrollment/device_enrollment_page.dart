import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/register_hub_use_case.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';

class DeviceEnrollmentPage extends StatefulWidget {
  const DeviceEnrollmentPage({super.key});

  @override
  State<DeviceEnrollmentPage> createState() => _DeviceEnrollmentPageState();
}

class _DeviceEnrollmentPageState extends State<DeviceEnrollmentPage> {
  bool _isLoading = false;

  Future<void> _enrollAsHub() async {
    setState(() => _isLoading = true);

    final result = await sl<RegisterHubUseCase>()(
      RegisterHubParams(
        platform: _currentPlatform(),
        appVersion: '1.0.0',
      ),
    );

    if (!mounted) return;

    await result.fold(
      (failure) async {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
      (deviceId) async {
        await sl<SyncEngineInitializer>().initialize(deviceId);
        if (!mounted) return;
        sl<DeviceEnrollmentGuard>().markEnrolled();
        // Router re-evaluates and sends to /settings/business (OnboardingGuard check).
      },
    );
  }

  String _currentPlatform() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    return 'unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.enrollmentTitle,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _RoleCard(
                icon: Icons.computer,
                title: context.l10n.enrollmentHubTitle,
                subtitle: context.l10n.enrollmentHubSubtitle,
                isLoading: _isLoading,
                onTap: _enrollAsHub,
              ),
              const SizedBox(height: 16),
              _RoleCard(
                icon: Icons.tablet_android,
                title: context.l10n.enrollmentTerminalTitle,
                subtitle: context.l10n.enrollmentTerminalSubtitle,
                isLoading: false,
                onTap: _isLoading
                    ? null
                    : () => context.push('/device-enrollment/pairing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isLoading,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Icon(icon, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(subtitle),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
