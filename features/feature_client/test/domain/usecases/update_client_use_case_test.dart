import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockClientRepository extends Mock implements ClientRepository {}

void main() {
  late MockClientRepository mockRepository;
  late UpdateClientUseCase useCase;

  setUp(() {
    mockRepository = MockClientRepository();
    useCase = UpdateClientUseCase(mockRepository);

    // Register fallback value for Client (used in captureAny)
    registerFallbackValue(
      Client(
        id: '',
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Exception()),
        name: '',
      ),
    );
  });

  group('UpdateClientUseCase', () {
    test('returns ValidationFailure when name is empty', () async {
      final result = await useCase(
        const UpdateClientParams(
          id: '123',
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
        const UpdateClientParams(
          id: '123',
          nif: '12345678Z',
          name: '  ',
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
        const UpdateClientParams(
          id: '123',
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
        const UpdateClientParams(
          id: '123',
          nif: 'BAD',
          name: 'Test Client',
        ),
      );
      expect(result.isLeft(), isTrue);
    });

    test('trims name before passing to repository', () async {
      final testClient = Client(
        id: '123',
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Exception()),
        name: 'Updated Client',
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        const UpdateClientParams(
          id: '123',
          nif: '12345678Z',
          name: '  Updated Client  ',
        ),
      );

      final captured =
          verify(() => mockRepository.updateClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.name, 'Updated Client');
    });

    test('delegates to repository with valid params', () async {
      final testClient = Client(
        id: '123',
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Exception()),
        name: 'Updated Client',
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      final result = await useCase(
        const UpdateClientParams(
          id: '123',
          nif: '12345678Z',
          name: 'Updated Client',
        ),
      );

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.updateClient(any())).called(1);
    });

    test('preserves the provided ID when updating', () async {
      final testClient = Client(
        id: 'client-uuid-123',
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Exception()),
        name: 'Updated Client',
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        const UpdateClientParams(
          id: 'client-uuid-123',
          nif: '12345678Z',
          name: 'Updated Client',
        ),
      );

      final captured =
          verify(() => mockRepository.updateClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.id, 'client-uuid-123');
    });

    test(
        'includes optional fields (street, postalCode, province) '
        'when provided', () async {
      final testClient = Client(
        id: '123',
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Exception()),
        name: 'Updated Client',
        street: 'Calle Nueva 456',
        postalCode: '07002',
        city: 'Palma',
        province: Province.fromCode('07'),
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        UpdateClientParams(
          id: '123',
          nif: '12345678Z',
          name: 'Updated Client',
          street: '  Calle Nueva 456  ',
          postalCode: '07002',
          city: 'Palma',
          province: Province.fromCode('07'),
        ),
      );

      final captured =
          verify(() => mockRepository.updateClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.street, 'Calle Nueva 456');
      expect(captured.postalCode, '07002');
      expect(captured.city, 'Palma');
      expect(captured.province, Province.fromCode('07'));
    });
  });
}
