import 'package:bloc_test/bloc_test.dart';
import 'package:feature_client/src/domain/usecases/create_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/delete_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/get_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/search_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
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

class MockCreateClient extends Mock implements CreateClientUseCase {}

class MockUpdateClient extends Mock implements UpdateClientUseCase {}

class MockDeleteClient extends Mock implements DeleteClientUseCase {}

void main() {
  late MockGetClients mockGet;
  late MockSearchClients mockSearch;
  late MockCreateClient mockCreate;
  late MockUpdateClient mockUpdate;
  late MockDeleteClient mockDelete;

  // A valid NIF for test fixtures (12345678Z passes the mod-23 check).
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
    mockCreate = MockCreateClient();
    mockUpdate = MockUpdateClient();
    mockDelete = MockDeleteClient();

    registerFallbackValue(const NoParams());
    registerFallbackValue(
      CreateClientParams(
        nif: testNif,
        name: testName,
      ),
    );
    registerFallbackValue(
      UpdateClientParams(
        id: '',
        nif: testNif,
        name: testName,
      ),
    );
    registerFallbackValue('');
  });

  ClientBloc buildBloc() => ClientBloc(
        getClientsUseCase: mockGet,
        searchClientsUseCase: mockSearch,
        createClientUseCase: mockCreate,
        updateClientUseCase: mockUpdate,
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
        const ClientLoading(),
        ClientSuccess(clients: testClients),
      ],
      verify: (_) {
        verify(() => mockGet(const NoParams())).called(1);
        verifyZeroInteractions(mockSearch);
      },
    );

    blocTest<ClientBloc, ClientState>(
      'emits [loading, error] when getClients fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.loadRequested()),
      expect: () => [
        const ClientLoading(),
        const ClientError(failure: CacheFailure('db error')),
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
        const ClientLoading(),
        ClientSuccess(clients: testClients),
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
      act: (bloc) => bloc.add(const ClientEvent.searchRequested(query: '')),
      expect: () => [
        const ClientLoading(),
        ClientSuccess(clients: testClients),
      ],
      verify: (_) {
        verify(() => mockGet(const NoParams())).called(1);
        verifyZeroInteractions(mockSearch);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // ClientCreateRequested
  // ---------------------------------------------------------------------------
  group('ClientCreateRequested', () {
    blocTest<ClientBloc, ClientState>(
      'emits [loading, success] and refreshes list on successful create',
      setUp: () {
        when(() => mockCreate(any()))
            .thenAnswer((_) async => Right(testClient));
        when(() => mockGet(any()))
            .thenAnswer((_) async => Right(testClients));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(ClientEvent.createRequested(
        nif: '12345678Z',
        name: 'Test Client',
        street: 'Calle Mayor 1',
        postalCode: '28001',
        city: 'Madrid',
        province: Province.fromCode('28'),
      )),
      expect: () => [
        const ClientLoading(),
        ClientSuccess(clients: testClients),
      ],
      verify: (_) {
        verify(() => mockCreate(any())).called(1);
        verify(() => mockGet(const NoParams())).called(1);
      },
    );

    blocTest<ClientBloc, ClientState>(
      'emits [loading, error] when name validation fails',
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.createRequested(
        nif: '12345678Z',
        name: '',
      )),
      expect: () => [
        const ClientLoading(),
        isA<ClientError>(),
      ],
      verify: (_) {
        verifyNever(() => mockCreate(any()));
        verifyNever(() => mockGet(any()));
      },
    );

    blocTest<ClientBloc, ClientState>(
      'emits [loading, error] when NIF validation fails',
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.createRequested(
        nif: 'INVALID',
        name: 'Test Client',
      )),
      expect: () => [
        const ClientLoading(),
        isA<ClientError>(),
      ],
      verify: (_) {
        verifyNever(() => mockCreate(any()));
      },
    );

    blocTest<ClientBloc, ClientState>(
      'emits [loading, error] when create use case fails',
      setUp: () {
        when(() => mockCreate(any())).thenAnswer(
          (_) async => const Left(CacheFailure('db error')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.createRequested(
        nif: '12345678Z',
        name: 'Test Client',
      )),
      expect: () => [
        const ClientLoading(),
        const ClientError(failure: CacheFailure('db error')),
      ],
      verify: (_) {
        verifyNever(() => mockGet(any()));
      },
    );
  });

  // ---------------------------------------------------------------------------
  // ClientUpdateRequested
  // ---------------------------------------------------------------------------
  group('ClientUpdateRequested', () {
    blocTest<ClientBloc, ClientState>(
      'emits [loading, success] and refreshes list on successful update',
      setUp: () {
        when(() => mockUpdate(any()))
            .thenAnswer((_) async => Right(testClient));
        when(() => mockGet(any()))
            .thenAnswer((_) async => Right(testClients));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ClientEvent.updateRequested(
        id: 'test-id-1',
        nif: '12345678Z',
        name: 'Test Client Updated',
      )),
      expect: () => [
        const ClientLoading(),
        ClientSuccess(clients: testClients),
      ],
      verify: (_) {
        verify(() => mockUpdate(any())).called(1);
        verify(() => mockGet(const NoParams())).called(1);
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
        const ClientLoading(),
        const ClientSuccess(clients: []),
      ],
      verify: (_) {
        verify(() => mockDelete('test-id-1')).called(1);
        verify(() => mockGet(const NoParams())).called(1);
      },
    );
  });
}
