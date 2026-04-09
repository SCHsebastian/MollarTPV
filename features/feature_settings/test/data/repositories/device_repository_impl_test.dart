import 'package:drift/native.dart';
import 'package:feature_settings/src/data/daos/device_dao.dart';
import 'package:feature_settings/src/data/datasources/settings_database.dart';
import 'package:feature_settings/src/data/repositories/device_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  late SettingsDatabase db;
  late DeviceDao dao;
  late DeviceRepositoryImpl repository;

  setUp(() {
    db = SettingsDatabase(NativeDatabase.memory());
    dao = DeviceDao(db);
    repository = DeviceRepositoryImpl(dao: dao);
  });

  tearDown(() => db.close());

  test('getDevices returns empty list initially', () async {
    final result = await repository.getDevices();
    result.fold(
      (f) => fail('Expected Right, got Left: $f'),
      (devices) => expect(devices, isEmpty),
    );
  });

  test('registerDevice creates device with assigned role', () async {
    final result = await repository.registerDevice(
      deviceId: 'D02',
      deviceName: 'Samsung Caja',
      role: DeviceRole.terminal,
      platform: 'android',
      appVersion: '1.0.0',
    );
    expect(result.isRight(), isTrue);

    final all = await repository.getDevices();
    all.fold(
      (f) => fail(f.toString()),
      (devices) {
        expect(devices.length, 1);
        expect(devices.first.deviceId.value, 'D02');
        expect(devices.first.role, DeviceRole.terminal);
      },
    );
  });

  test('registerDevice twice preserves original registeredAt', () async {
    await repository.registerDevice(
      deviceId: 'D02',
      deviceName: 'Samsung Caja',
      role: DeviceRole.terminal,
      platform: 'android',
      appVersion: '1.0.0',
    );

    // Read the original registeredAt.
    final first = await repository.getDeviceById('D02');
    final originalRegisteredAt = first.fold(
      (f) => throw Exception('Expected Right: $f'),
      (d) => d!.registeredAt,
    );

    // Wait a moment to ensure DateTime.now() would differ.
    await Future<void>.delayed(const Duration(milliseconds: 10));

    // Register again with the same ID (e.g. app restart / re-registration).
    await repository.registerDevice(
      deviceId: 'D02',
      deviceName: 'Samsung Caja v2',
      role: DeviceRole.manager,
      platform: 'android',
      appVersion: '1.0.1',
    );

    final second = await repository.getDeviceById('D02');
    second.fold(
      (f) => fail(f.toString()),
      (d) {
        expect(d, isNotNull);
        // registeredAt must not have changed.
        expect(d!.registeredAt, originalRegisteredAt);
        // Other fields are updated.
        expect(d.deviceName.value, 'Samsung Caja v2');
        expect(d.role, DeviceRole.manager);
      },
    );
  });

  test('updateDeviceRole changes role', () async {
    await repository.registerDevice(
      deviceId: 'D02',
      deviceName: 'Samsung',
      role: DeviceRole.terminal,
      platform: 'android',
      appVersion: '1.0.0',
    );
    await repository.updateDeviceRole(
      deviceId: 'D02',
      role: DeviceRole.manager,
    );
    final all = await repository.getDevices();
    all.fold(
      (f) => fail(f.toString()),
      (devices) => expect(devices.first.role, DeviceRole.manager),
    );
  });

  test('revokeDevice removes device', () async {
    await repository.registerDevice(
      deviceId: 'D02',
      deviceName: 'Samsung',
      role: DeviceRole.terminal,
      platform: 'android',
      appVersion: '1.0.0',
    );
    await repository.revokeDevice('D02');
    final all = await repository.getDevices();
    all.fold(
      (f) => fail(f.toString()),
      (devices) => expect(devices, isEmpty),
    );
  });
}
