import 'package:drift/drift.dart';
import 'package:feature_client/src/data/converters/spanish_tax_id_converter.dart';
import 'package:feature_client/src/data/datasources/client_dao.dart';
import 'package:feature_client/src/data/datasources/client_database.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class ClientRepositoryImpl implements ClientRepository {
  ClientRepositoryImpl({required ClientDao clientDao}) : _dao = clientDao;

  final ClientDao _dao;
  static const _nifConverter = SpanishTaxIdConverter();

  @override
  Future<Either<Failure, List<Client>>> getClients() async {
    try {
      final records = await _dao.getClients();
      return Right(records.map<Client>(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get clients: $e'));
    }
  }

  @override
  Future<Either<Failure, Client>> getClientById(String id) async {
    try {
      final record = await _dao.getClientById(id);
      if (record == null) {
        return const Left(CacheFailure('Client not found'));
      }
      return Right(_toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get client: $e'));
    }
  }

  @override
  Future<Either<Failure, Client?>> getClientByNif(String nif) async {
    try {
      final record = await _dao.getClientByNif(nif);
      return Right(record == null ? null : _toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get client by NIF: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Client>>> searchClients(String query) async {
    try {
      final records = await _dao.searchClients(query);
      return Right(records.map<Client>(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to search clients: $e'));
    }
  }

  @override
  Future<Either<Failure, Client>> createClient(Client client) async {
    try {
      await _dao.insertClient(
        ClientsCompanion.insert(
          id: client.id,
          nif: _nifConverter.toSql(client.nif),
          name: client.name.value,
          email: Value(client.email?.value),
          phone: Value(client.phone?.value),
          street: Value(client.street),
          postalCode: Value(client.postalCode),
          city: Value(client.city),
          province: Value(client.province?.code),
        ),
      );
      return Right(client);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to create client: $e'));
    }
  }

  @override
  Future<Either<Failure, Client>> updateClient(Client client) async {
    try {
      await _dao.updateClient(
        ClientsCompanion(
          id: Value(client.id),
          nif: Value(_nifConverter.toSql(client.nif)),
          name: Value(client.name.value),
          email: Value(client.email?.value),
          phone: Value(client.phone?.value),
          street: Value(client.street),
          postalCode: Value(client.postalCode),
          city: Value(client.city),
          province: Value(client.province?.code),
        ),
      );
      return Right(client);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to update client: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteClient(String id) async {
    try {
      await _dao.deleteClientById(id);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to delete client: $e'));
    }
  }

  Client _toDomain(ClientRecord record) {
    return Client(
      id: record.id,
      nif: _nifConverter.fromSql(record.nif),
      name: ClientName.fromTrusted(record.name),
      email: record.email != null ? Email.fromTrusted(record.email!) : null,
      phone:
          record.phone != null ? PhoneNumber.fromTrusted(record.phone!) : null,
      street: record.street,
      postalCode: record.postalCode,
      city: record.city,
      province: record.province != null
          ? Province.fromCode(record.province!) ??
              Province.fromName(record.province!)
          : null,
    );
  }
}
