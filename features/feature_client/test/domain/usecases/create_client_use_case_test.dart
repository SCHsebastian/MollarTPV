import 'package:feature_client/src/domain/usecases/create_client_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockClientRepository extends Mock implements ClientRepository {}

void main() {
  late MockClientRepository mockRepository;
  late CreateClientUseCase useCase;

  final testNif =
      SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
  final testName = ClientName.fromTrusted('Test Client');

  setUp(() {
    mockRepository = MockClientRepository();
    useCase = CreateClientUseCase(mockRepository);

    registerFallbackValue(
      Client(
        id: '',
        nif: testNif,
        name: testName,
      ),
    );
  });

  group('CreateClientUseCase', () {
    test('delegates to repository with valid VO params', () async {
      final testClient = Client(
        id: 'test-id',
        nif: testNif,
        name: testName,
        city: 'Palma',
      );
      when(() => mockRepository.createClient(any()))
          .thenAnswer((_) async => Right(testClient));

      final result = await useCase(
        CreateClientParams(
          nif: testNif,
          name: testName,
          city: 'Palma',
        ),
      );

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.createClient(any())).called(1);
    });

    test('trims optional string fields before passing to repository', () async {
      final testClient = Client(
        id: 'test-id',
        nif: testNif,
        name: testName,
      );
      when(() => mockRepository.createClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        CreateClientParams(
          nif: testNif,
          name: testName,
          street: '  Calle Principal 123  ',
          postalCode: '07001',
          city: 'Palma',
          province: Province.fromCode('07'),
        ),
      );

      final captured =
          verify(() => mockRepository.createClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.street, 'Calle Principal 123');
      expect(captured.postalCode, '07001');
      expect(captured.city, 'Palma');
      expect(captured.province, Province.fromCode('07'));
    });

    test('includes email and phone when provided', () async {
      final email = Email.fromTrusted('juan@gmail.com');
      final phone = PhoneNumber.fromTrusted('612345678');
      final testClient = Client(
        id: 'test-id',
        nif: testNif,
        name: testName,
        email: email,
        phone: phone,
      );
      when(() => mockRepository.createClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        CreateClientParams(
          nif: testNif,
          name: testName,
          email: email,
          phone: phone,
        ),
      );

      final captured =
          verify(() => mockRepository.createClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.email, email);
      expect(captured.phone, phone);
    });
  });
}
