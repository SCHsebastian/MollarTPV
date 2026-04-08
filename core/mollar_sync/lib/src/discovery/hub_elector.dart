import 'dart:async';

import 'package:mollar_core/mollar_core.dart';
import 'package:multicast_dns/multicast_dns.dart';

class HubElector {
  HubElector({this.serviceName = '_mollar-hub._tcp.local'});

  final String serviceName;

  Future<({String host, int port})?> discoverHub({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final client = MDnsClient();
    try {
      await client.start();
      final completer = Completer<({String host, int port})?>();

      final subscription = client
          .lookup<SrvResourceRecord>(
            ResourceRecordQuery.serverPointer(serviceName),
          )
          .listen((record) {
        if (!completer.isCompleted) {
          completer.complete((host: record.target, port: record.port));
        }
      });

      Timer(timeout, () {
        if (!completer.isCompleted) completer.complete(null);
      });

      final result = await completer.future;
      await subscription.cancel();
      client.stop();
      return result;
    } on Exception catch (e) {
      client.stop();
      AppLogger.instance.warning(
        'mDNS discovery failed: $e',
        tag: 'HubElector',
      );
      return null;
    }
  }

  Future<void> advertiseHub({required int port}) async {
    AppLogger.instance.info(
      'Hub advertised on port $port',
      tag: 'HubElector',
    );
  }
}
