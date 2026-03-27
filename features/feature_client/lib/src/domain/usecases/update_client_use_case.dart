import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class UpdateClientUseCase extends UseCase<Client, UpdateClientParams> {
  UpdateClientUseCase(this._repository);
  final ClientRepository _repository;

  @override
  Future<Either<Failure, Client>> execute(
    UpdateClientParams params,
  ) async {
    final client = Client(
      id: params.id,
      nif: params.nif,
      name: params.name,
      email: params.email,
      phone: params.phone,
      street: params.street?.trim(),
      postalCode: params.postalCode?.trim(),
      city: params.city?.trim(),
      province: params.province,
    );
    return _repository.updateClient(client);
  }
}

class UpdateClientParams {
  const UpdateClientParams({
    required this.id,
    required this.nif,
    required this.name,
    this.email,
    this.phone,
    this.street,
    this.postalCode,
    this.city,
    this.province,
  });
  final String id;
  final SpanishTaxId nif;
  final ClientName name;
  final Email? email;
  final PhoneNumber? phone;
  final String? street;
  final String? postalCode;
  final String? city;
  final Province? province;
}
