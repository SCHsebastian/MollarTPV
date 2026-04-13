import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart' show DeviceInfo;
import 'package:mollar_tpv/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class MockDeviceIdService extends Mock implements DeviceIdService {}

class MockEventBus extends Mock implements EventBus {}

const _validInfo = DeviceInfo(
  deviceId: 'D02',
  deviceName: 'Caja 2',
  role: DeviceRole.terminal,
  platform: 'android',
  appVersion: '1.0.0',
);

void main() {
  late MockDeviceIdService mockIdService;
  late MockEventBus mockEventBus;
  late EnrollAsTerminalUseCase sut;

  setUp(() {
    mockIdService = MockDeviceIdService();
    mockEventBus = MockEventBus();
    sut = EnrollAsTerminalUseCase(
      deviceIdService: mockIdService,
      eventBus: mockEventBus,
    );
  });

  setUpAll(() {
    registerFallbackValue(TerminalPaired(
      deviceId: DeviceId.fromTrusted('D02'),
      deviceName: DeviceName.fromTrusted('Caja 2'),
    ));
  });

  test('saves assigned deviceId to DeviceIdService', () async {
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(_validInfo);

    verify(() => mockIdService.save('D02')).called(1);
  });

  test('publishes TerminalPaired event', () async {
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(_validInfo);

    verify(() => mockEventBus.publish(any<TerminalPaired>())).called(1);
  });

  test('returns Right(DeviceId) on success', () async {
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    final result = await sut(_validInfo);

    expect(result.isRight(), isTrue);
    expect(result.getOrElse((_) => throw Exception()).value, 'D02');
  });

  test('returns Left for empty deviceId', () async {
    const badInfo = DeviceInfo(
      deviceId: '',
      deviceName: 'Caja',
      role: DeviceRole.terminal,
      platform: 'android',
      appVersion: '1.0.0',
    );

    final result = await sut(badInfo);

    expect(result.isLeft(), isTrue);
    verifyNever(() => mockIdService.save(any()));
  });
}
