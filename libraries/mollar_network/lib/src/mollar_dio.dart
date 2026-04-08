import 'package:dio/dio.dart';
import 'package:mollar_network/src/environment_config.dart';
import 'package:mollar_network/src/network_exception.dart';
import 'package:mollar_network/src/retry_interceptor.dart';

/// Pre-configured Dio instance for the Mollar TPV app.
///
/// Use this instead of creating raw Dio instances. It includes:
/// - Retry interceptor (exponential backoff for transient errors)
/// - Error mapping interceptor (DioException → [NetworkException])
/// - Logging interceptor (in non-production environments)
/// - Timeouts
class MollarDio {
  MollarDio(this.config) : dio = Dio() {
    dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30);

    dio.interceptors.add(RetryInterceptor(dio: dio));

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) => handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            response: error.response,
            type: error.type,
            error: NetworkException.fromDioException(error),
          ),
        ),
      ),
    );

    if (config.enableLogging) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
    }
  }

  /// The environment configuration driving this client.
  final EnvironmentConfig config;

  /// The configured Dio instance. Use this for HTTP calls.
  final Dio dio;
}
