import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mollar_sync/src/models/device_info.dart';
import 'package:mollar_sync/src/models/sync_delta.dart';

class SyncClient {
  SyncClient({
    required String hubHost,
    required int hubPort,
    required String deviceId,
    http.Client? httpClient,
  })  : _baseUrl = 'http://$hubHost:$hubPort',
        _deviceId = deviceId,
        _httpClient = httpClient ?? http.Client();

  final String _baseUrl;
  final String _deviceId;
  final http.Client _httpClient;

  Future<SyncDelta> pullDelta(DateTime since) async {
    final uri = Uri.parse(
      '$_baseUrl/sync/delta'
      '?since=${since.millisecondsSinceEpoch}'
      '&deviceId=$_deviceId',
    );
    final response = await _httpClient.get(uri);
    if (response.statusCode != 200) {
      throw SyncException('Pull failed: ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return SyncDelta.fromJson(json);
  }

  Future<int> pushDelta(SyncDelta delta) async {
    final uri = Uri.parse('$_baseUrl/sync/push');
    final body = jsonEncode({
      'deviceId': _deviceId,
      'tables': delta.toJson(),
    });
    final response = await _httpClient.post(
      uri,
      headers: {'content-type': 'application/json'},
      body: body,
    );
    if (response.statusCode == 403) {
      throw const SyncPermissionException('Push rejected: unauthorized device');
    }
    if (response.statusCode != 200) {
      throw SyncException('Push failed: ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['accepted'] as int;
  }

  /// Registers this device with the hub using a 6-digit [pairingCode].
  ///
  /// Returns the [DeviceInfo] assigned by the hub on success.
  /// Throws [SyncPermissionException] if the code is invalid or expired.
  Future<DeviceInfo> pair({
    required String pairingCode,
    required String deviceName,
    required String platform,
    required String appVersion,
  }) async {
    final uri = Uri.parse('$_baseUrl/sync/pair');
    final body = jsonEncode({
      'code': pairingCode,
      'deviceName': deviceName,
      'platform': platform,
      'appVersion': appVersion,
    });
    final response = await _httpClient.post(
      uri,
      headers: {'content-type': 'application/json'},
      body: body,
    );
    if (response.statusCode == 403) {
      throw const SyncPermissionException('Invalid or expired pairing code');
    }
    if (response.statusCode != 200) {
      throw SyncException('Pairing failed: ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return DeviceInfo.fromJson(json);
  }

  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('$_baseUrl/sync/health');
      final response = await _httpClient
          .get(uri)
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } on Exception {
      return false;
    }
  }

  void dispose() {
    _httpClient.close();
  }
}

class SyncException implements Exception {
  const SyncException(this.message);
  final String message;
  @override
  String toString() => 'SyncException: $message';
}

class SyncPermissionException extends SyncException {
  const SyncPermissionException(super.message);
}
