import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/features/feature_client/data/tables/client_tables.dart';

part 'client_dao.g.dart';

/// DAO for client persistence operations.
@DriftAccessor(tables: [Clients])
class ClientDao extends DatabaseAccessor<AppDatabase> with _$ClientDaoMixin {
  ClientDao(super.attachedDatabase);

  Future<List<ClientRecord>> getClients() {
    return select(clients).get();
  }

  Future<ClientRecord?> getClientById(String id) {
    return (select(clients)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<ClientRecord?> getClientByNif(String nif) {
    return (select(clients)..where((t) => t.nif.equals(nif))).getSingleOrNull();
  }

  Future<List<ClientRecord>> searchClients(String query) {
    final pattern = '%$query%';
    return (select(clients)
          ..where(
            (t) => t.name.like(pattern) | t.nif.like(pattern),
          ))
        .get();
  }

  Future<void> insertClient(ClientsCompanion client) {
    return into(clients).insert(client);
  }

  Future<void> updateClient(ClientsCompanion client) {
    return (update(clients)..where((t) => t.id.equals(client.id.value)))
        .write(client);
  }

  Future<void> deleteClientById(String id) {
    return (delete(clients)..where((t) => t.id.equals(id))).go();
  }
}
