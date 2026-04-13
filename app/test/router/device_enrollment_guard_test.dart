import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class MockDeviceIdService extends Mock implements DeviceIdService {}

void main() {
  late MockDeviceIdService mockIdService;
  late DeviceEnrollmentGuard sut;

  setUp(() {
    mockIdService = MockDeviceIdService();
    sut = DeviceEnrollmentGuard(deviceIdService: mockIdService);
  });

  group('DeviceEnrollmentGuard', () {
    test('initial state: isEnrolled=false, hasChecked=false', () {
      expect(sut.isEnrolled, isFalse);
      expect(sut.hasChecked, isFalse);
    });

    test('check() with stored id sets isEnrolled=true, hasChecked=true', () async {
      when(() => mockIdService.load()).thenAnswer((_) async => 'D01');
      await sut.check();
      expect(sut.isEnrolled, isTrue);
      expect(sut.hasChecked, isTrue);
    });

    test('check() with null id sets isEnrolled=false, hasChecked=true', () async {
      when(() => mockIdService.load()).thenAnswer((_) async => null);
      await sut.check();
      expect(sut.isEnrolled, isFalse);
      expect(sut.hasChecked, isTrue);
    });

    test('markEnrolled() sets isEnrolled=true', () {
      sut.markEnrolled();
      expect(sut.isEnrolled, isTrue);
    });

    test('markEnrolled() notifies listeners', () {
      var notified = false;
      sut
        ..addListener(() => notified = true)
        ..markEnrolled();
      expect(notified, isTrue);
    });

    test('check() notifies listeners', () async {
      when(() => mockIdService.load()).thenAnswer((_) async => null);
      var notified = false;
      sut.addListener(() => notified = true);
      await sut.check();
      expect(notified, isTrue);
    });
  });
}
