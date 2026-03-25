import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class GetBusinessConfigUseCase extends UseCase<BusinessConfig?, NoParams> {
  GetBusinessConfigUseCase(this._repository);

  final BusinessConfigRepository _repository;

  @override
  Future<Either<Failure, BusinessConfig?>> execute(NoParams params) {
    return _repository.getConfig();
  }
}
