import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class GetClientsUseCase extends UseCase<List<Client>, NoParams> {
  GetClientsUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, List<Client>>> execute(NoParams params) {
    return _repository.getClients();
  }
}
