/// Base failure class for domain-level error representation.
///
/// All specific failures must extend this class. Used as the Left type
/// in `Either<Failure, T>` from fpdart for explicit error handling.
sealed class Failure {
  const Failure(this.message);
  final String message;
}

/// A failure originating from a remote server or API.
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'An unexpected server error occurred']);
}

/// A failure originating from local cache or storage.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'A cache error occurred']);
}

/// A failure caused by invalid input or business rule violations.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
