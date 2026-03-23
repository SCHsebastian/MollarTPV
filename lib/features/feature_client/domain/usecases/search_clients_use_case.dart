import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class SearchClientsUseCase extends UseCase<List<Client>, String> {
  SearchClientsUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, List<Client>>> call(String params) {
    return _repository.searchClients(params);
  }
}
