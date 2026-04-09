import 'dart:async';

import 'package:bonsoir/bonsoir.dart';
import 'package:mollar_core/mollar_core.dart';

/// Discovers and advertises the hub device via mDNS (Bonjour/Avahi).
///
/// On startup, each device calls [discoverHub]. If a hub is found,
/// the device joins as a client. If none is found within the timeout,
/// it calls [advertiseHub] to announce itself as the hub.
class HubElector {
  HubElector({
    this.serviceType = '_mollar-hub._tcp',
    this.serviceName = 'MollarTPV Hub',
  });

  final String serviceType;
  final String serviceName;

  BonsoirBroadcast? _broadcast;

  /// Scans the LAN for an existing hub.
  ///
  /// Returns `(host, port)` if found within [timeout], otherwise null.
  Future<({String host, int port})?> discoverHub({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final discovery = BonsoirDiscovery(type: serviceType);
    try {
      await discovery.ready;
      final completer = Completer<({String host, int port})?>();

      discovery.eventStream!.listen((event) {
        if (event.type == BonsoirDiscoveryEventType.discoveryServiceFound) {
          // In bonsoir 5.x, found services must be explicitly resolved
          // to obtain host and port.
          discovery.serviceResolver.resolveService(event.service!);
        } else if (event.type ==
            BonsoirDiscoveryEventType.discoveryServiceResolved) {
          final service = event.service as ResolvedBonsoirService?;
          if (service != null &&
              service.host != null &&
              !completer.isCompleted) {
            completer.complete((host: service.host!, port: service.port));
          }
        }
      });

      await discovery.start();
      Timer(timeout, () {
        if (!completer.isCompleted) completer.complete(null);
      });

      final result = await completer.future;
      await discovery.stop();
      return result;
    } on Exception catch (e) {
      await discovery.stop();
      AppLogger.instance.warning(
        'mDNS discovery failed: $e',
        tag: 'HubElector',
      );
      return null;
    }
  }

  /// Broadcasts this device as the hub via mDNS.
  ///
  /// Call this when no existing hub was found. Keeps broadcasting until
  /// [stopAdvertising] is called.
  Future<void> advertiseHub({required int port}) async {
    final service = BonsoirService(
      name: serviceName,
      type: serviceType,
      port: port,
    );
    _broadcast = BonsoirBroadcast(service: service);
    await _broadcast!.ready;
    await _broadcast!.start();
    AppLogger.instance.info(
      'Hub advertised on port $port via mDNS',
      tag: 'HubElector',
    );
  }

  Future<void> stopAdvertising() async {
    await _broadcast?.stop();
    _broadcast = null;
  }
}
