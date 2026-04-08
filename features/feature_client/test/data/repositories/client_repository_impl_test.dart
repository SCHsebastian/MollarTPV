import 'package:drift/native.dart';
import 'package:feature_client/src/data/datasources/client_dao.dart';
import 'package:feature_client/src/data/datasources/client_database.dart';
import 'package:feature_client/src/data/repositories/client_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  late ClientDatabase db;
  late ClientDao dao;
  late ClientRepositoryImpl repository;

  final testNif = SpanishTaxId.parse('12345678Z').getOrElse(
    (_) => throw StateError('invalid test NIF'),
  );
  final testName = ClientName.fromTrusted('Ana Pérez');

  final testClient = Client(
    id: 'client-1',
    nif: testNif,
    name: testName,
    street: 'Calle Mayor 1',
    postalCode: '28001',
    city: 'Madrid',
    province: Province.fromCode('28'),
  );

  setUp(() {
    db = ClientDatabase(NativeDatabase.memory());
    dao = ClientDao(db);
    repository = ClientRepositoryImpl(clientDao: dao);
  });

  tearDown(() async {
    await db.close();
  });

  // ---------------------------------------------------------------------------
  // getClients
  // ---------------------------------------------------------------------------
  group('getClients', () {
    test('returns Right([]) when database is empty', () async {
      final result = await repository.getClients();
      result.fold(
        (f) => fail('Expected Right but got Left: $f'),
        (clients) => expect(clients, isEmpty),
      );
    });

    test('returns all inserted clients', () async {
      await repository.createClient(testClient);
      final result = await repository.getClients();
      result.fold(
        (f) => fail('Expected Right: $f'),
        (clients) {
          expect(clients.length, 1);
          expect(clients.first.id, testClient.id);
          expect(clients.first.nif.value, testNif.value);
        },
      );
    });
  });

  // ---------------------------------------------------------------------------
  // createClient
  // ---------------------------------------------------------------------------
  group('createClient', () {
    test('returns Right(client) and persists the record', () async {
      final result = await repository.createClient(testClient);
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c.id, testClient.id),
      );

      final all = await repository.getClients();
      expect(all.getOrElse((_) => []).length, 1);
    });

    test('returns Left(CacheFailure) on duplicate id', () async {
      await repository.createClient(testClient);
      final result = await repository.createClient(testClient);
      result.fold(
        (f) => expect(f, isA<CacheFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // getClientById
  // ---------------------------------------------------------------------------
  group('getClientById', () {
    test('returns Right(client) when found', () async {
      await repository.createClient(testClient);
      final result = await repository.getClientById('client-1');
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c.name.value, testName.value),
      );
    });

    test('returns Left(CacheFailure) when not found', () async {
      final result = await repository.getClientById('unknown');
      result.fold(
        (f) => expect(f, isA<CacheFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // getClientByNif
  // ---------------------------------------------------------------------------
  group('getClientByNif', () {
    test('returns Right(client) when NIF matches', () async {
      await repository.createClient(testClient);
      final result = await repository.getClientByNif(testNif.value);
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c?.id, testClient.id),
      );
    });

    test('returns Right(null) when NIF not found', () async {
      final result = await repository.getClientByNif('00000000T');
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c, isNull),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // searchClients
  // ---------------------------------------------------------------------------
  group('searchClients', () {
    test('returns matching clients by name', () async {
      await repository.createClient(testClient);
      final result = await repository.searchClients('Ana');
      result.fold(
        (f) => fail('Expected Right: $f'),
        (clients) => expect(clients.length, 1),
      );
    });

    test('returns empty list when no match', () async {
      await repository.createClient(testClient);
      final result = await repository.searchClients('xyz_no_match');
      result.fold(
        (f) => fail('Expected Right: $f'),
        (clients) => expect(clients, isEmpty),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // updateClient
  // ---------------------------------------------------------------------------
  group('updateClient', () {
    test('returns Right and updates the record', () async {
      await repository.createClient(testClient);

      final updatedName = ClientName.fromTrusted('Ana Martínez');
      final updated = Client(
        id: testClient.id,
        nif: testNif,
        name: updatedName,
      );

      final result = await repository.updateClient(updated);
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c.name.value, 'Ana Martínez'),
      );

      final fetched = await repository.getClientById('client-1');
      expect(
        fetched.getOrElse((_) => throw StateError('')).name.value,
        'Ana Martínez',
      );
    });
  });

  // ---------------------------------------------------------------------------
  // deleteClient
  // ---------------------------------------------------------------------------
  group('deleteClient', () {
    test('returns Right(unit) and removes the record', () async {
      await repository.createClient(testClient);

      final result = await repository.deleteClient('client-1');
      result.fold(
        (f) => fail('Expected Right: $f'),
        (_) {},
      );

      final all = await repository.getClients();
      expect(all.getOrElse((_) => [throw StateError('')]), isEmpty);
    });
  });
}
