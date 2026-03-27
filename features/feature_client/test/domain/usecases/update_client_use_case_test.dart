import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockClientRepository extends Mock implements ClientRepository {}

class MockEventBus extends Mock implements EventBus {}

void main() {
  late MockClientRepository mockRepository;
  late MockEventBus mockEventBus;
  late UpdateClientUseCase useCase;

  final testNif =
      SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
  final testName = ClientName.fromTrusted('Updated Client');

  setUp(() {
    mockRepository = MockClientRepository();
    mockEventBus = MockEventBus();
    useCase = UpdateClientUseCase(mockRepository, eventBus: mockEventBus);

    registerFallbackValue(
      Client(
        id: '',
        nif: testNif,
        name: testName,
      ),
    );
    registerFallbackValue(
      ClientUpdated(clientId: '', clientName: ''),
    );

    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
  });

  group('UpdateClientUseCase', () {
    test('delegates to repository with valid VO params', () async {
      final testClient = Client(
        id: '123',
        nif: testNif,
        name: testName,
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      final result = await useCase(
        UpdateClientParams(
          id: '123',
          nif: testNif,
          name: testName,
        ),
      );

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.updateClient(any())).called(1);
      verify(() => mockEventBus.publish(any())).called(1);
    });

    test('publishes ClientUpdated event on success', () async {
      final testClient = Client(
        id: '123',
        nif: testNif,
        name: testName,
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        UpdateClientParams(id: '123', nif: testNif, name: testName),
      );

      verify(() => mockEventBus.publish(any())).called(1);
    });

    test('does not publish event on repository failure', () async {
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => const Left(CacheFailure('DB error')));

      await useCase(
        UpdateClientParams(id: '123', nif: testNif, name: testName),
      );

      verifyNever(() => mockEventBus.publish(any()));
    });

    test('preserves the provided ID when updating', () async {
      final testClient = Client(
        id: 'client-uuid-123',
        nif: testNif,
        name: testName,
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        UpdateClientParams(
          id: 'client-uuid-123',
          nif: testNif,
          name: testName,
        ),
      );

      final captured =
          verify(() => mockRepository.updateClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.id, 'client-uuid-123');
    });

    test('trims optional string fields', () async {
      final testClient = Client(
        id: '123',
        nif: testNif,
        name: testName,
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
          nif: testNif,
          name: testName,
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

    test('includes email and phone when provided', () async {
      final email = Email.fromTrusted('juan@gmail.com');
      final phone = PhoneNumber.fromTrusted('612345678');
      final testClient = Client(
        id: '123',
        nif: testNif,
        name: testName,
        email: email,
        phone: phone,
      );
      when(() => mockRepository.updateClient(any()))
          .thenAnswer((_) async => Right(testClient));

      await useCase(
        UpdateClientParams(
          id: '123',
          nif: testNif,
          name: testName,
          email: email,
          phone: phone,
        ),
      );

      final captured =
          verify(() => mockRepository.updateClient(captureAny()))
              .captured
              .single as Client;
      expect(captured.email, email);
      expect(captured.phone, phone);
    });
  });
}
