import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/app/router/onboarding_guard.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

BusinessConfig _makeConfig() {
  final nif = SpanishTaxId.parse('12345678Z').getOrElse(
    (_) => throw Exception('Invalid NIF'),
  );
  return BusinessConfig(
    nif: nif,
    nombreRazon: 'Test Business',
    street: 'Calle Test 1',
    postalCode: '08001',
    city: 'Barcelona',
    province: 'Barcelona',
    invoiceSeriesPrefix: 'T',
    installationNumber: '001',
    softwareId: 'SW001',
    softwareVersion: '1.0.0',
  );
}

void main() {
  late MockBusinessConfigRepository mockRepository;
  late OnboardingGuard sut;

  setUp(() {
    mockRepository = MockBusinessConfigRepository();
    sut = OnboardingGuard(repository: mockRepository);
  });

  group('OnboardingGuard', () {
    test('initial state: isConfigured=false, hasChecked=false', () {
      expect(sut.isConfigured, isFalse);
      expect(sut.hasChecked, isFalse);
    });

    test(
      'check() with existing config sets isConfigured=true, hasChecked=true',
      () async {
        final config = _makeConfig();
        when(() => mockRepository.getConfig())
            .thenAnswer((_) async => Right(config));

        await sut.check();

        expect(sut.isConfigured, isTrue);
        expect(sut.hasChecked, isTrue);
      },
    );

    test(
      'check() with null config sets isConfigured=false, hasChecked=true',
      () async {
        when(() => mockRepository.getConfig())
            .thenAnswer((_) async => const Right(null));

        await sut.check();

        expect(sut.isConfigured, isFalse);
        expect(sut.hasChecked, isTrue);
      },
    );

    test(
      'check() with failure sets isConfigured=false, hasChecked=true',
      () async {
        when(() => mockRepository.getConfig()).thenAnswer(
          (_) async => const Left(CacheFailure('DB error')),
        );

        await sut.check();

        expect(sut.isConfigured, isFalse);
        expect(sut.hasChecked, isTrue);
      },
    );

    test('markConfigured() sets isConfigured=true', () {
      sut.markConfigured();

      expect(sut.isConfigured, isTrue);
    });

    test('markConfigured() notifies listeners', () {
      var notified = false;
      sut
        ..addListener(() => notified = true)
        ..markConfigured();

      expect(notified, isTrue);
    });

    test('check() notifies listeners', () async {
      when(() => mockRepository.getConfig())
          .thenAnswer((_) async => const Right(null));

      var notified = false;
      sut.addListener(() => notified = true);

      await sut.check();

      expect(notified, isTrue);
    });
  });
}
