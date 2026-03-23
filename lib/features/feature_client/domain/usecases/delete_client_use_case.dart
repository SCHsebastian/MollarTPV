import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class DeleteClientUseCase extends UseCase<Unit, String> {
  DeleteClientUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) {
    return _repository.deleteClient(params);
  }
}
