import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/register_hub_use_case.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class MockDeviceRepository extends Mock implements DeviceRepository {}

class MockDeviceIdService extends Mock implements DeviceIdService {}

class MockEventBus extends Mock implements EventBus {}

void main() {
  late MockDeviceRepository mockDeviceRepo;
  late MockDeviceIdService mockIdService;
  late MockEventBus mockEventBus;
  late RegisterHubUseCase sut;

  setUp(() {
    mockDeviceRepo = MockDeviceRepository();
    mockIdService = MockDeviceIdService();
    mockEventBus = MockEventBus();
    sut = RegisterHubUseCase(
      deviceRepository: mockDeviceRepo,
      deviceIdService: mockIdService,
      eventBus: mockEventBus,
    );
  });

  setUpAll(() {
    registerFallbackValue(HubRegistered(
      deviceId: DeviceId.fromTrusted('D01'),
      deviceName: DeviceName.fromTrusted('Principal'),
    ));
    registerFallbackValue(DeviceRole.owner);
  });

  const params = RegisterHubParams(platform: 'macos', appVersion: '1.0.0');

  test('registers D01/owner in DeviceRepository', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(params);

    verify(() => mockDeviceRepo.registerDevice(
          deviceId: 'D01',
          deviceName: 'Principal',
          role: DeviceRole.owner,
          platform: 'macos',
          appVersion: '1.0.0',
        )).called(1);
  });

  test('saves D01 to DeviceIdService on success', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(params);

    verify(() => mockIdService.save('D01')).called(1);
  });

  test('publishes HubRegistered event on success', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(params);

    verify(() => mockEventBus.publish(any<HubRegistered>())).called(1);
  });

  test('returns Right(DeviceId D01) on success', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    final result = await sut(params);

    expect(result.isRight(), isTrue);
    expect(result.getOrElse((_) => throw Exception()).value, 'D01');
  });

  test('returns Left when DeviceRepository fails', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Left(CacheFailure('DB error')));

    final result = await sut(params);

    expect(result.isLeft(), isTrue);
    verifyNever(() => mockIdService.save(any()));
    verifyNever(() => mockEventBus.publish(any()));
  });
}
