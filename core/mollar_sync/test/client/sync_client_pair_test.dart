import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/src/client/sync_client.dart';

void main() {
  test('pair() returns assigned deviceId on success', () async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/sync/pair') {
        return http.Response(
          jsonEncode({
            'deviceId': 'D02',
            'role': 'terminal',
            'deviceName': 'Samsung',
            'platform': 'android',
            'appVersion': '1.0.0',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('not found', 404);
    });

    final client = SyncClient(
      hubHost: 'localhost',
      hubPort: 8642,
      deviceId: 'unassigned',
      httpClient: mockClient,
    );

    final result = await client.pair(
      pairingCode: '123456',
      deviceName: 'Samsung Caja',
      platform: 'android',
      appVersion: '1.0.0',
    );

    expect(result.deviceId, 'D02');
    expect(result.role, DeviceRole.terminal);
    client.dispose();
  });

  test('pair() throws SyncPermissionException on invalid code', () async {
    final mockClient = MockClient((request) async {
      return http.Response('{"error": "invalid code"}', 403);
    });

    final client = SyncClient(
      hubHost: 'localhost',
      hubPort: 8642,
      deviceId: 'unassigned',
      httpClient: mockClient,
    );

    expect(
      () => client.pair(
        pairingCode: '000000',
        deviceName: 'Samsung',
        platform: 'android',
        appVersion: '1.0.0',
      ),
      throwsA(isA<SyncPermissionException>()),
    );
    client.dispose();
  });
}
