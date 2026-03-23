import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class SaveBusinessConfigUseCase
    extends UseCase<BusinessConfig, BusinessConfig> {
  SaveBusinessConfigUseCase(this._repository);

  final BusinessConfigRepository _repository;

  @override
  Future<Either<Failure, BusinessConfig>> call(BusinessConfig params) {
    return _repository.saveConfig(params);
  }
}
