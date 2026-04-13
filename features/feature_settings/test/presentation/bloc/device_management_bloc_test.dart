import 'package:bloc_test/bloc_test.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_event.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';

class _MockDeviceRepository extends Mock implements DeviceRepository {}

class _MockDeviceRegistry extends Mock implements DeviceRegistry {}

final _device = Device(
  deviceId: DeviceId.fromTrusted('D02'),
  deviceName: DeviceName.fromTrusted('Samsung Caja'),
  role: DeviceRole.terminal,
  platform: 'android',
  appVersion: '1.0.0',
  lastSeenAt: DateTime(2026, 4, 9),
  registeredAt: DateTime(2026, 4, 9),
);

void main() {
  late _MockDeviceRepository repository;
  late _MockDeviceRegistry registry;

  setUpAll(() {
    registerFallbackValue(DeviceRole.terminal);
  });

  setUp(() {
    repository = _MockDeviceRepository();
    registry = _MockDeviceRegistry();
    when(() => repository.getDevices())
        .thenAnswer((_) async => Right([_device]));
    when(() => registry.generatePairingCode()).thenReturn('123456');
  });

  blocTest<DeviceManagementBloc, DeviceManagementState>(
    'DevicesLoadRequested emits loaded state with devices + pairing code',
    build: () => DeviceManagementBloc(
      deviceRepository: repository,
      deviceRegistry: registry,
    ),
    act: (bloc) => bloc.add(const DevicesLoadRequested()),
    expect: () => [
      predicate<DeviceManagementState>((s) => s.isLoading),
      predicate<DeviceManagementState>(
        (s) =>
            s.isLoaded &&
            s.devices.length == 1 &&
            s.pairingCode == '123456',
      ),
    ],
  );

  blocTest<DeviceManagementBloc, DeviceManagementState>(
    'DeviceRoleChanged calls repository.updateDeviceRole',
    build: () {
      when(
        () => repository.updateDeviceRole(
          deviceId: any(named: 'deviceId'),
          role: any(named: 'role'),
        ),
      ).thenAnswer((_) async => const Right(null));
      return DeviceManagementBloc(
        deviceRepository: repository,
        deviceRegistry: registry,
      );
    },
    seed: () => DeviceManagementState(
      status: DeviceManagementStatus.loaded,
      devices: [_device],
      pairingCode: '123456',
    ),
    act: (bloc) => bloc.add(
      const DeviceRoleChanged(deviceId: 'D02', role: DeviceRole.manager),
    ),
    verify: (_) {
      verify(
        () => repository.updateDeviceRole(
          deviceId: 'D02',
          role: DeviceRole.manager,
        ),
      ).called(1);
    },
  );
}
