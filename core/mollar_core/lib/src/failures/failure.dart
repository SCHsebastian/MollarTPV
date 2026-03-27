/// Base failure class for domain-level error representation.
///
/// All specific failures must extend this class. Used as the Left type
/// in `Either<Failure, T>` from fpdart for explicit error handling.
sealed class Failure {
  const Failure([this._message = '']);
  final String _message;
  String get message => _message;
}

/// A failure originating from a remote server or API.
final class ServerFailure extends Failure {
  const ServerFailure([String message = 'An unexpected server error occurred'])
      : super(message);
}

/// A failure originating from local cache or storage.
final class CacheFailure extends Failure {
  const CacheFailure([String message = 'A cache error occurred'])
      : super(message);
}

/// A failure caused by invalid input or business rule violations.
///
/// [code] is a per-VO enum value that identifies the exact error.
/// [message] resolves to `code.name` for debug logging.
final class ValidationFailure extends Failure {
  const ValidationFailure(this.code);
  final Enum code;

  @override
  String get message => code.name;
}
