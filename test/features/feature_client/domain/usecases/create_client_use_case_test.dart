import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/create_client_use_case.dart';

class MockClientRepository extends Mock implements ClientRepository {}

void main() {
  late MockClientRepository mockRepository;
  late CreateClientUseCase useCase;

  setUp(() {
    mockRepository = MockClientRepository();
    useCase = CreateClientUseCase(mockRepository);

    // Register fallback value for Client (used in captureAny)
    registerFallbackValue(
      Client(
        id: '',
        nif: SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Exception()),
        name: '',
      ),
    );
  });

  group('CreateClientUseCase', () {
    test('returns ValidationFailure when name is empty', () async {
      final result = await useCase(
        const CreateClientParams(
          nif: '12345678Z',
          name: '',
        ),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when name is only whitespace', () async {
      final result = await useCase(
        const CreateClientParams(
          nif: '12345678Z',
          name: '   ',
        ),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when NIF is invalid', () async {
      final result = await useCase(
        const CreateClientParams(
          nif: 'INVALID',
          name: 'Test Client',
        ),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when NIF format is invalid', () async {
      final result = await useCase(
        const CreateClientParams(
          nif: 'BAD',
          name: 'Test Client',
        ),
      );
      expect(result.isLeft(), isTrue);
    });

    test('trims name before passing to repository', () async {
      final testClient = Client(
        id: 'test-id',
        nif:
            SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Exception()),
        name: 'Test Client',
      );
      when(() => mockRepository.createClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        const CreateClientParams(
          nif: '12345678Z',
          name: '  Test Client  ',
        ),
      );

      final captured =
          verify(() => mockRepository.createClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.name, 'Test Client');
    });

    test('delegates to repository with valid params', () async {
      final testClient = Client(
        id: 'test-id',
        nif:
            SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Exception()),
        name: 'Test Client',
        city: 'Palma',
      );
      when(() => mockRepository.createClient(any()))
          .thenAnswer((_) async => Right(testClient));

      final result = await useCase(
        const CreateClientParams(
          nif: '12345678Z',
          name: 'Test Client',
          city: 'Palma',
        ),
      );

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.createClient(any())).called(1);
    });

    test('includes optional fields (street, postalCode, province) when provided',
        () async {
      final testClient = Client(
        id: 'test-id',
        nif:
            SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Exception()),
        name: 'Test Client',
        street: 'Calle Principal 123',
        postalCode: '07001',
        city: 'Palma',
        province: 'Islas Baleares',
      );
      when(() => mockRepository.createClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        const CreateClientParams(
          nif: '12345678Z',
          name: 'Test Client',
          street: '  Calle Principal 123  ',
          postalCode: '07001',
          city: 'Palma',
          province: 'Islas Baleares',
        ),
      );

      final captured =
          verify(() => mockRepository.createClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.street, 'Calle Principal 123');
      expect(captured.postalCode, '07001');
      expect(captured.city, 'Palma');
      expect(captured.province, 'Islas Baleares');
    });
  });
}
