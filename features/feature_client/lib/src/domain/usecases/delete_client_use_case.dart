import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class DeleteClientUseCase extends UseCase<Unit, String> {
  DeleteClientUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) {
    return _repository.deleteClient(params);
  }
}
