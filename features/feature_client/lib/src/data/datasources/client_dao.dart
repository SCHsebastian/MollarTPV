import 'package:drift/drift.dart';
import 'package:feature_client/src/data/datasources/client_database.dart';

/// DAO for client persistence operations.
class ClientDao {
  ClientDao(this._db);

  final GeneratedDatabase _db;

  late final $ClientsTable clients = $ClientsTable(_db);

  Future<List<ClientRecord>> getClients() {
    return _db.select(clients).get();
  }

  Future<ClientRecord?> getClientById(String id) {
    return (_db.select(clients)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<ClientRecord?> getClientByNif(String nif) {
    return (_db.select(clients)..where((t) => t.nif.equals(nif)))
        .getSingleOrNull();
  }

  Future<List<ClientRecord>> searchClients(String query) {
    final pattern = '%$query%';
    return (_db.select(clients)
          ..where(
            (t) => t.name.like(pattern) | t.nif.like(pattern),
          ))
        .get();
  }

  Future<void> insertClient(ClientsCompanion client) {
    return _db.into(clients).insert(client);
  }

  Future<void> updateClient(ClientsCompanion client) {
    return (_db.update(clients)..where((t) => t.id.equals(client.id.value)))
        .write(client);
  }

  Future<void> deleteClientById(String id) {
    return (_db.delete(clients)..where((t) => t.id.equals(id))).go();
  }
}
