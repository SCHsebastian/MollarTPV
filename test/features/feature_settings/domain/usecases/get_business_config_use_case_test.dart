import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/get_business_config_use_case.dart';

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
  late GetBusinessConfigUseCase sut;

  setUp(() {
    mockRepository = MockBusinessConfigRepository();
    sut = GetBusinessConfigUseCase(mockRepository);
  });

  group('GetBusinessConfigUseCase', () {
    test(
      'delegates to repository.getConfig() and returns the result',
      () async {
        final config = _makeConfig();
        when(() => mockRepository.getConfig())
            .thenAnswer((_) async => Right(config));

        final result = await sut(const NoParams());

        expect(result, Right<Failure, BusinessConfig?>(config));
        verify(() => mockRepository.getConfig()).called(1);
      },
    );
  });
}
