import 'package:feature_settings/src/domain/usecases/save_business_config_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

void main() {
  late MockBusinessConfigRepository mockRepository;
  late SaveBusinessConfigUseCase sut;

  setUp(() {
    mockRepository = MockBusinessConfigRepository();
    sut = SaveBusinessConfigUseCase(mockRepository);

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
        when(() => mockRepository.saveConfig(any())).thenAnswer((inv) async {
          final config = inv.positionalArguments.first as BusinessConfig;
          return Right(config);
        });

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
        invoiceSeriesPrefix: 'a-b', // invalid: contains non-alphanumeric
        installationNumber: '001',
      );

      final result = await sut(params);

      expect(result.isLeft(), isTrue);
      expect(
        result.getLeft().toNullable(),
        isA<ValidationFailure>(),
      );
      verifyNever(() => mockRepository.saveConfig(any()));
    });
  });
}
