import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  final id = DeviceId.fromTrusted('D01');
  final name = DeviceName.fromTrusted('Principal');

  group('HubRegistered', () {
    test('eventType is HubRegistered', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      expect(event.eventType, 'HubRegistered');
    });

    test('aggregateId is the deviceId value', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      expect(event.aggregateId, 'D01');
    });

    test('aggregateType is Device', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      expect(event.aggregateType, 'Device');
    });

    test('toPayload contains deviceId and deviceName', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      final payload = event.toPayload();
      expect(payload['deviceId'], 'D01');
      expect(payload['deviceName'], 'Principal');
    });

    test('reconstruct round-trips correctly', () {
      final original = HubRegistered(deviceId: id, deviceName: name);
      final reconstructed = HubRegistered.reconstruct(
        eventId: original.eventId,
        aggregateId: original.aggregateId,
        aggregateType: original.aggregateType,
        occurredAt: original.occurredAt,
        rawDeviceId: 'D01',
        rawDeviceName: 'Principal',
      );
      expect(reconstructed.eventId, original.eventId);
      expect(reconstructed.deviceId.value, 'D01');
    });
  });

  group('TerminalPaired', () {
    final terminalId = DeviceId.fromTrusted('D02');
    final terminalName = DeviceName.fromTrusted('Caja 2');

    test('eventType is TerminalPaired', () {
      final event = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      expect(event.eventType, 'TerminalPaired');
    });

    test('aggregateId is the deviceId value', () {
      final event = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      expect(event.aggregateId, 'D02');
    });

    test('toPayload contains deviceId and deviceName', () {
      final event = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      final payload = event.toPayload();
      expect(payload['deviceId'], 'D02');
      expect(payload['deviceName'], 'Caja 2');
    });

    test('reconstruct round-trips correctly', () {
      final original = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      final reconstructed = TerminalPaired.reconstruct(
        eventId: original.eventId,
        aggregateId: original.aggregateId,
        aggregateType: original.aggregateType,
        occurredAt: original.occurredAt,
        rawDeviceId: 'D02',
        rawDeviceName: 'Caja 2',
      );
      expect(reconstructed.eventId, original.eventId);
      expect(reconstructed.deviceId.value, 'D02');
    });
  });
}
