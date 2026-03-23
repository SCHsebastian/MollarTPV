import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class GetBusinessConfigUseCase extends UseCase<BusinessConfig?, NoParams> {
  GetBusinessConfigUseCase(this._repository);

  final BusinessConfigRepository _repository;

  @override
  Future<Either<Failure, BusinessConfig?>> call(NoParams params) {
    return _repository.getConfig();
  }
}