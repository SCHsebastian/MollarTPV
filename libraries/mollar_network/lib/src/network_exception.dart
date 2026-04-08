import 'package:dio/dio.dart';

/// Structured exception thrown by `MollarDio`'s error interceptor.
///
/// Repositories should catch this and map to the appropriate `Failure`
/// subtype (e.g., `ServerFailure`).
class NetworkException implements Exception {
  const NetworkException({
    required this.message,
    this.statusCode,
    this.type = NetworkExceptionType.unknown,
  });

  /// Creates a [NetworkException] from a [DioException].
  factory NetworkException.fromDioException(DioException e) {
    final type = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        NetworkExceptionType.timeout,
      DioExceptionType.connectionError => NetworkExceptionType.noConnection,
      DioExceptionType.badResponse => NetworkExceptionType.serverError,
      DioExceptionType.cancel => NetworkExceptionType.cancelled,
      _ => NetworkExceptionType.unknown,
    };

    return NetworkException(
      message: e.message ?? 'An unexpected network error occurred',
      statusCode: e.response?.statusCode,
      type: type,
    );
  }

  final String message;
  final int? statusCode;
  final NetworkExceptionType type;

  @override
  String toString() => 'NetworkException($type, $statusCode): $message';
}

/// Categorizes the kind of network failure for easier handling upstream.
enum NetworkExceptionType {
  timeout,
  noConnection,
  serverError,
  cancelled,
  unknown,
}
