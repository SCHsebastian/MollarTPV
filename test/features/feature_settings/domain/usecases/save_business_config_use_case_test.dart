import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/save_business_config_use_case.dart';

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
