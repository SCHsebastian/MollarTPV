import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

class CreateClientUseCase extends UseCase<Client, CreateClientParams> {
  CreateClientUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final ClientRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Client>> execute(
    CreateClientParams params,
  ) async {
    final client = Client(
      id: _uuid.v4(),
      nif: params.nif,
      name: params.name,
      email: params.email,
      phone: params.phone,
      street: params.street?.trim(),
      postalCode: params.postalCode?.trim(),
      city: params.city?.trim(),
      province: params.province,
    );
    return _repository.createClient(client);
  }
}

class CreateClientParams {
  const CreateClientParams({
    required this.nif,
    required this.name,
    this.email,
    this.phone,
    this.street,
    this.postalCode,
    this.city,
    this.province,
  });
  final SpanishTaxId nif;
  final ClientName name;
  final Email? email;
  final PhoneNumber? phone;
  final String? street;
  final String? postalCode;
  final String? city;
  final Province? province;
}
