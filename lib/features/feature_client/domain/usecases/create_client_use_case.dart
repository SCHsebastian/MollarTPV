import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:uuid/uuid.dart';

class CreateClientUseCase extends UseCase<Client, CreateClientParams> {
  CreateClientUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final ClientRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Client>> call(
    CreateClientParams params,
  ) async {
    if (params.name.trim().isEmpty) {
      return const Left(
        ValidationFailure('El nombre del cliente es obligatorio'),
      );
    }
    final nifResult = SpanishTaxId.parse(params.nif);
    return nifResult.fold(
      (failure) => Left(failure),
      (nif) {
        final client = Client(
          id: _uuid.v4(),
          nif: nif,
          name: params.name.trim(),
          street: params.street?.trim(),
          postalCode: params.postalCode?.trim(),
          city: params.city?.trim(),
          province: params.province?.trim(),
        );
        return _repository.createClient(client);
      },
    );
  }
}

class CreateClientParams {
  const CreateClientParams({
    required this.nif,
    required this.name,
    this.street,
    this.postalCode,
    this.city,
    this.province,
  });
  final String nif;
  final String name;
  final String? street;
  final String? postalCode;
  final String? city;
  final String? province;
}
