import 'package:feature_settings/src/domain/usecases/save_business_config_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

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
    province: Province.fromCode('08')!,
    invoiceSeriesPrefix: 'T',
    installationNumber: '001',
    softwareId: 'SW001',
    softwareVersion: '1.0.0',
  );
}

void main() {
  late MockBusinessConfigRepository mockRepository;
  late SaveBusinessConfigUseCase sut;

  setUp(() {
    mockRepository = MockBusinessConfigRepository();
    sut = SaveBusinessConfigUseCase(mockRepository);
  });

  group('SaveBusinessConfigUseCase', () {
    test(
      'delegates to repository.saveConfig() and returns the result',
      () async {
        final config = _makeConfig();
        when(() => mockRepository.saveConfig(config))
            .thenAnswer((_) async => Right(config));

        final result = await sut(config);

        expect(result, Right<Failure, BusinessConfig>(config));
        verify(() => mockRepository.saveConfig(config)).called(1);
      },
    );
  });
}
