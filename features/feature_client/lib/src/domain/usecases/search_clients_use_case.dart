import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class SearchClientsUseCase extends UseCase<List<Client>, String> {
  SearchClientsUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, List<Client>>> execute(String params) {
    return _repository.searchClients(params);
  }
}
