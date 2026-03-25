import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/src/failures/failure.dart';
import 'package:mollar_core/src/logger/app_logger.dart';

/// Contract for all Use Cases in the application.
///
/// Every interaction between Presentation and Domain MUST go through a
/// Use Case, even if it only delegates to the repository. This ensures
/// architectural consistency and a single place to add business logic later.
///
/// Automatically logs each execution via [AppLogger] — the use case name
/// and params are logged at `info` level on entry, and at `debug` level
/// on completion (success/failure). Override [tag] to customize the label.
///
/// - [Output]: the success return type (Right side of Either).
/// - [Params]: the input parameters (use [NoParams] when none are needed).
abstract class UseCase<Output, Params> {
  /// The log tag for this use case. Defaults to the runtime type name.
  String get tag => runtimeType.toString();

  /// Subclasses implement their logic here.
  Future<Either<Failure, Output>> execute(Params params);

  /// Calls the use case, logging entry and completion automatically.
  Future<Either<Failure, Output>> call(Params params) async {
    final logger = AppLogger.instance;
    logger.info('$tag called', tag: 'UseCase');

    final stopwatch = Stopwatch()..start();
    final result = await execute(params);
    stopwatch.stop();

    result.fold(
      (failure) => logger.warning(
        '$tag failed (${stopwatch.elapsedMilliseconds}ms): ${failure.message}',
        tag: 'UseCase',
      ),
      (_) => logger.debug(
        '$tag succeeded (${stopwatch.elapsedMilliseconds}ms)',
        tag: 'UseCase',
      ),
    );

    return result;
  }
}

/// Use when a Use Case requires no input parameters.
class NoParams {
  const NoParams();
}
