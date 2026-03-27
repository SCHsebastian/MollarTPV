import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class DeleteClientUseCase extends UseCase<Unit, String> {
  DeleteClientUseCase(this._repository, {required EventBus eventBus})
      : _eventBus = eventBus;
  final ClientRepository _repository;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, Unit>> execute(String params) async {
    final result = await _repository.deleteClient(params);
    await result.fold(
      (_) async {},
      (_) async => _eventBus.publish(ClientDeleted(clientId: params)),
    );
    return result;
  }
}
