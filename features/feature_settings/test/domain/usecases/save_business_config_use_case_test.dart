import 'package:feature_settings/src/domain/usecases/save_business_config_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

class MockEventBus extends Mock implements EventBus {}

class FakeDomainEvent extends Fake implements DomainEvent {}

void main() {
  late MockBusinessConfigRepository mockRepository;
  late MockEventBus mockEventBus;
  late SaveBusinessConfigUseCase sut;

  setUp(() {
    mockRepository = MockBusinessConfigRepository();
    mockEventBus = MockEventBus();
    sut = SaveBusinessConfigUseCase(
      mockRepository,
      eventBus: mockEventBus,
    );

    registerFallbackValue(
      BusinessConfig(
        nif: SpanishTaxId.parse('12345678Z').getOrElse(
          (_) => throw Exception('Invalid NIF'),
        ),
        nombreRazon: 'fallback',
        street: 'street',
        postalCode: '00000',
        city: 'city',
        province: Province.fromCode('08')!,
        invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
        installationNumber: '001',
        softwareId: 'SW',
        softwareVersion: '1.0.0',
      ),
    );
    registerFallbackValue(FakeDomainEvent());
  });

  final validParams = SaveBusinessConfigParams(
    nif: '12345678Z',
    nombreRazon: 'Test Business',
    street: 'Calle Test 1',
    postalCode: '08001',
    city: 'Barcelona',
    province: Province.fromCode('08')!,
    invoiceSeriesPrefix: 'T',
    installationNumber: '001',
  );

  group('SaveBusinessConfigUseCase', () {
    test(
      'parses NIF and InvoiceSeries, constructs BusinessConfig, '
      'and delegates to repository',
      () async {
        when(() => mockRepository.getConfig())
            .thenAnswer((_) async => const Right(null));
        when(() => mockRepository.saveConfig(any())).thenAnswer((inv) async {
          final config = inv.positionalArguments.first as BusinessConfig;
          return Right(config);
        });
        when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

        final result = await sut(validParams);

        expect(result.isRight(), isTrue);
        final config = result.getOrElse((_) => throw Error());
        expect(config.nif.value, '12345678Z');
        expect(config.invoiceSeriesPrefix, InvoiceSeries.fromTrusted('T'));
        expect(config.nombreRazon, 'Test Business');
        expect(config.softwareId, 'MOLLAR-TPV-001');
        expect(config.softwareVersion, '1.0.0');
        verify(() => mockRepository.saveConfig(any())).called(1);
      },
    );

    test('returns Left(ValidationFailure) when NIF is invalid', () async {
      final params = SaveBusinessConfigParams(
        nif: 'INVALID',
        nombreRazon: 'Test',
        street: 'Street',
        postalCode: '00000',
        city: 'City',
        province: Province.fromCode('08')!,
        invoiceSeriesPrefix: 'A',
        installationNumber: '001',
      );

      final result = await sut(params);

      expect(result.isLeft(), isTrue);
      expect(
        result.getLeft().toNullable(),
        isA<ValidationFailure>(),
      );
      verifyNever(() => mockRepository.saveConfig(any()));
      verifyNever(() => mockEventBus.publish(any()));
    });

    test('returns Left(ValidationFailure) when InvoiceSeries is invalid',
        () async {
      final params = SaveBusinessConfigParams(
        nif: '12345678Z',
        nombreRazon: 'Test',
        street: 'Street',
        postalCode: '00000',
        city: 'City',
        province: Province.fromCode('08')!,
        invoiceSeriesPrefix: 'a-b',
        installationNumber: '001',
      );

      final result = await sut(params);

      expect(result.isLeft(), isTrue);
      expect(
        result.getLeft().toNullable(),
        isA<ValidationFailure>(),
      );
      verifyNever(() => mockRepository.saveConfig(any()));
      verifyNever(() => mockEventBus.publish(any()));
    });

    test('publishes BusinessConfigured when no previous config exists',
        () async {
      when(() => mockRepository.getConfig())
          .thenAnswer((_) async => const Right(null));
      when(() => mockRepository.saveConfig(any())).thenAnswer((inv) async {
        final config = inv.positionalArguments.first as BusinessConfig;
        return Right(config);
      });
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

      await sut(validParams);

      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured;
      expect(captured.single, isA<BusinessConfigured>());
      final event = captured.single as BusinessConfigured;
      expect(event.nif, '12345678Z');
      expect(event.nombreRazon, 'Test Business');
    });

    test('publishes BusinessConfigUpdated when previous config exists',
        () async {
      final existingConfig = BusinessConfig(
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Error()),
        nombreRazon: 'Old Business',
        street: 'Old Street',
        postalCode: '08001',
        city: 'Barcelona',
        province: Province.fromCode('08')!,
        invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV-001',
        softwareVersion: '1.0.0',
      );
      when(() => mockRepository.getConfig())
          .thenAnswer((_) async => Right(existingConfig));
      when(() => mockRepository.saveConfig(any())).thenAnswer((inv) async {
        final config = inv.positionalArguments.first as BusinessConfig;
        return Right(config);
      });
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

      await sut(validParams);

      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured;
      expect(captured.single, isA<BusinessConfigUpdated>());
      final event = captured.single as BusinessConfigUpdated;
      expect(event.nif, '12345678Z');
    });

    test('does not publish event when repository save fails', () async {
      when(() => mockRepository.getConfig())
          .thenAnswer((_) async => const Right(null));
      when(() => mockRepository.saveConfig(any()))
          .thenAnswer((_) async => const Left(CacheFailure('save failed')));

      await sut(validParams);

      verifyNever(() => mockEventBus.publish(any()));
    });
  });
}
