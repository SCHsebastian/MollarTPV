import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class GetClientsUseCase extends UseCase<List<Client>, NoParams> {
  GetClientsUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, List<Client>>> call(NoParams params) {
    return _repository.getClients();
  }
}
