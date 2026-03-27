import 'package:feature_client/src/domain/usecases/delete_client_use_case.dart';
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
  late DeleteClientUseCase useCase;

  setUp(() {
    mockRepository = MockClientRepository();
    mockEventBus = MockEventBus();
    useCase = DeleteClientUseCase(mockRepository, eventBus: mockEventBus);

    registerFallbackValue(ClientDeleted(clientId: ''));

    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
  });

  group('DeleteClientUseCase', () {
    test('delegates to repository with the provided client ID', () async {
      when(() => mockRepository.deleteClient(any()))
          .thenAnswer((_) async => const Right(unit));

      final result = await useCase('client-uuid-123');

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.deleteClient('client-uuid-123')).called(1);
    });

    test('publishes ClientDeleted event on success', () async {
      when(() => mockRepository.deleteClient(any()))
          .thenAnswer((_) async => const Right(unit));

      await useCase('client-uuid-123');

      verify(() => mockEventBus.publish(any())).called(1);
    });

    test('does not publish event on repository failure', () async {
      when(() => mockRepository.deleteClient(any()))
          .thenAnswer((_) async => const Left(CacheFailure('DB error')));

      await useCase('client-uuid-123');

      verifyNever(() => mockEventBus.publish(any()));
    });
  });
}
