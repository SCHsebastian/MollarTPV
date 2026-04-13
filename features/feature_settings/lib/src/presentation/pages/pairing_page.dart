import 'dart:async';
import 'dart:io';

import 'package:feature_settings/src/presentation/form/inputs/pairing_code_input.dart';
import 'package:flutter/material.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_sync/mollar_sync.dart';

/// "Unirse a la red" screen for client devices.
///
/// Discovers the hub automatically via mDNS, then asks for the 6-digit
/// code shown on the hub's Dispositivos screen.
class PairingPage extends StatefulWidget {
  const PairingPage({required this.onPaired, super.key});

  final void Function(DeviceInfo deviceInfo) onPaired;

  @override
  State<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends State<PairingPage> {
  final _codeController = TextEditingController();
  final _hubElector = HubElector();

  ({String host, int port})? _hub;
  bool _discovering = true;
  bool _pairing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_discoverHub());
  }

  Future<void> _discoverHub() async {
    setState(() {
      _discovering = true;
      _error = null;
    });
    final hub = await _hubElector.discoverHub();
    if (!mounted) return;
    setState(() {
      _hub = hub;
      _discovering = false;
      if (hub == null) _error = context.l10n.pairingHubNotFound;
    });
  }

  Future<void> _pair() async {
    final hub = _hub;
    if (hub == null) return;
    final code = _codeController.text.trim();
    if (PairingCodeInput.dirty(code).isNotValid) return;

    setState(() {
      _pairing = true;
      _error = null;
    });

    try {
      final client = SyncClient(
        // 'unassigned' is intentional: the hub assigns the real device ID during pairing.
        hubHost: hub.host,
        hubPort: hub.port,
        deviceId: 'unassigned',
      );
      final info = await client.pair(
        pairingCode: code,
        deviceName: _localDeviceName(),
        platform: _localPlatform(),
        appVersion: '1.0.0',
      );
      client.dispose();
      if (mounted) widget.onPaired(info);
    } on SyncPermissionException {
      if (mounted) {
        setState(() {
          _error = context.l10n.pairingInvalidCode;
          _pairing = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _pairing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.pairingTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_discovering) ...[
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              Text(
                context.l10n.pairingSearchingHub,
                textAlign: TextAlign.center,
              ),
            ] else if (_hub == null) ...[
              Icon(
                Icons.wifi_off,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                _error ?? context.l10n.pairingHubNotFound,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _discoverHub,
                child: Text(context.l10n.pairingRetry),
              ),
            ] else ...[
              Icon(
                Icons.wifi,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.pairingHubFound(_hub!.host),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: context.l10n.pairingCodeHint,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 32, letterSpacing: 12),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _pairing ? null : _pair,
                child: _pairing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.pairingConnect),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _localDeviceName() =>
      'Dispositivo ${DateTime.now().millisecondsSinceEpoch % 1000}';

  String _localPlatform() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    return 'unknown';
  }
}
