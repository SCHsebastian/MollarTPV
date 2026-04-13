import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  final now = DateTime(2024, 6, 1);

  Device _device({
    String id = 'device-1',
    String name = 'iPad Register',
    DeviceRole role = DeviceRole.terminal,
  }) => Device(
        deviceId: DeviceId.fromTrusted(id),
        deviceName: DeviceName.fromTrusted(name),
        role: role,
        platform: 'iOS',
        appVersion: '1.0.0',
        lastSeenAt: now,
        registeredAt: now,
      );

  group('DeviceRole', () {
    test('has the expected values', () {
      expect(DeviceRole.values, [
        DeviceRole.owner,
        DeviceRole.manager,
        DeviceRole.terminal,
      ]);
    });
  });

  group('Device', () {
    test('two devices with the same fields are equal', () {
      expect(_device(), equals(_device()));
    });

    test('two devices with different ids are not equal', () {
      expect(_device(id: 'a'), isNot(equals(_device(id: 'b'))));
    });

    test('copyWith returns new instance with updated fields', () {
      final original = _device();
      final updated = original.copyWith(deviceName: DeviceName.fromTrusted('New Name'));

      expect(updated.deviceName, DeviceName.fromTrusted('New Name'));
      expect(updated.deviceId, original.deviceId);
      expect(updated.role, original.role);
      expect(updated, isNot(same(original)));
    });

    test('copyWith does not modify other fields', () {
      final original = _device();
      final updated = original.copyWith(role: DeviceRole.manager);

      expect(updated.deviceName, original.deviceName);
      expect(updated.platform, original.platform);
      expect(updated.appVersion, original.appVersion);
    });

    test('role owner can be set', () {
      final device = _device(role: DeviceRole.owner);
      expect(device.role, DeviceRole.owner);
    });

    test('role manager can be set', () {
      final device = _device(role: DeviceRole.manager);
      expect(device.role, DeviceRole.manager);
    });

    test('stores timestamps correctly', () {
      final device = _device();
      expect(device.lastSeenAt, now);
      expect(device.registeredAt, now);
    });
  });
}
