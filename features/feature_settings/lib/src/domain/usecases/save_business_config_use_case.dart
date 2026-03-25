import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class SaveBusinessConfigUseCase
    extends UseCase<BusinessConfig, BusinessConfig> {
  SaveBusinessConfigUseCase(this._repository);

  final BusinessConfigRepository _repository;

  @override
  Future<Either<Failure, BusinessConfig>> execute(BusinessConfig params) {
    return _repository.saveConfig(params);
  }
}
