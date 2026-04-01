import 'package:bloc_test/bloc_test.dart';
import 'package:feature_client/src/domain/usecases/delete_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/get_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/search_clients_use_case.dart';
import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:feature_client/src/presentation/bloc/client_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockGetClients extends Mock implements GetClientsUseCase {}

class MockSearchClients extends Mock implements SearchClientsUseCase {}

class MockDeleteClient extends Mock implements DeleteClientUseCase {}

void main() {
  late MockGetClients mockGet;
  late MockSearchClients mockSearch;
  late MockDeleteClient mockDelete;

  final testNif = SpanishTaxId.parse('12345678Z').getOrElse(
    (_) => throw StateError('Test NIF is invalid'),
  );
  final testName = ClientName.fromTrusted('Test Client');

  final testClient = Client(
    id: 'test-id-1',
    nif: testNif,
    name: testName,
    street: 'Calle Mayor 1',
    postalCode: '28001',
    city: 'Madrid',
    province: Province.fromCode('28'),
  );

  final testClients = [testClient];

  setUp(() {
    mockGet = MockGetClients();
    mockSearch = MockSearchClients();
    mockDelete = MockDeleteClient();

    registerFallbackValue(const NoParams());
    registerFallbackValue('');
  });

  ClientBloc buildBloc() => ClientBloc(
        getClientsUseCase: mockGet,
        searchClientsUseCase: mockSearch,
        deleteClientUseCase: mockDelete,
      );

  // ---------------------------------------------------------------------------
  // ClientsLoadRequested
  // ---------------------------------------------------------------------------
  group('ClientsLoadRequested', () {
    blocTest<ClientBloc, ClientState>(
      'emits [loading, success] when getClients succeeds',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => Right(testClients));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.loadRequested()),
      expect: () => [
        const ClientState(status: ClientStatus.loading),
        ClientState(status: ClientStatus.success, clients: testClients),
      ],
      verify: (_) {
        verify(() => mockGet(const NoParams())).called(1);
        verifyZeroInteractions(mockSearch);
      },
    );

    blocTest<ClientBloc, ClientState>(
      'emits [loading, failure] when getClients fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.loadRequested()),
      expect: () => [
        const ClientState(status: ClientStatus.loading),
        const ClientState(
          status: ClientStatus.failure,
          failure: CacheFailure('db error'),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // ClientsSearchRequested
  // ---------------------------------------------------------------------------
  group('ClientsSearchRequested', () {
    blocTest<ClientBloc, ClientState>(
      'emits [loading, success] calling searchClients when query is non-empty',
      setUp: () {
        when(() => mockSearch(any()))
            .thenAnswer((_) async => Right(testClients));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const ClientEvent.searchRequested(query: 'Test')),
      expect: () => [
        const ClientState(status: ClientStatus.loading),
        ClientState(status: ClientStatus.success, clients: testClients),
      ],
      verify: (_) {
        verify(() => mockSearch('Test')).called(1);
        verifyZeroInteractions(mockGet);
      },
    );

    blocTest<ClientBloc, ClientState>(
      'emits [loading, success] calling getClients when query is empty',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => Right(testClients));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const ClientEvent.searchRequested(query: '')),
      expect: () => [
        const ClientState(status: ClientStatus.loading),
        ClientState(status: ClientStatus.success, clients: testClients),
      ],
      verify: (_) {
        verify(() => mockGet(const NoParams())).called(1);
        verifyZeroInteractions(mockSearch);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // ClientDeleteRequested
  // ---------------------------------------------------------------------------
  group('ClientDeleteRequested', () {
    blocTest<ClientBloc, ClientState>(
      'emits [loading, success] and refreshes list on successful delete',
      setUp: () {
        when(() => mockDelete(any()))
            .thenAnswer((_) async => const Right(unit));
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Right([]));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const ClientEvent.deleteRequested(id: 'test-id-1')),
      expect: () => [
        const ClientState(status: ClientStatus.loading),
        const ClientState(
          status: ClientStatus.success,
          lastAction: ClientAction.deleted,
        ),
      ],
      verify: (_) {
        verify(() => mockDelete('test-id-1')).called(1);
        verify(() => mockGet(const NoParams())).called(1);
      },
    );
  });
}
