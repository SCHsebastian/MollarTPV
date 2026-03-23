import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Contract for all Use Cases in the application.
///
/// Every interaction between Presentation and Domain MUST go through a
/// Use Case, even if it only delegates to the repository. This ensures
/// architectural consistency and a single place to add business logic later.
///
/// - [Output]: the success return type (Right side of Either).
/// - [Params]: the input parameters (use [NoParams] when none are needed).
// ignore: one_member_abstracts
abstract class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Use when a Use Case requires no input parameters.
class NoParams {
  const NoParams();
}
