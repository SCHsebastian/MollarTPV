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
        expect(devices.first.deviceId, 'D02');
        expect(devices.first.role, DeviceRole.terminal);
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
