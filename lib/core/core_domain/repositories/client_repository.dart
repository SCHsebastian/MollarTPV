import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Domain contract for client persistence.
///
/// Shared in core because multiple features (client management, invoicing)
/// need access to client data for Veri*factu compliance.
abstract class ClientRepository {
  Future<Either<Failure, List<Client>>> getClients();
  Future<Either<Failure, Client>> getClientById(String id);
  Future<Either<Failure, Client?>> getClientByNif(String nif);
  Future<Either<Failure, List<Client>>> searchClients(String query);
  Future<Either<Failure, Client>> createClient(Client client);
  Future<Either<Failure, Client>> updateClient(Client client);
  Future<Either<Failure, Unit>> deleteClient(String id);
}
