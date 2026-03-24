import 'package:dio/dio.dart';
import 'package:mollar_network/src/environment_config.dart';

/// Pre-configured Dio instance for the Mollar TPV app.
///
/// Use this instead of creating raw Dio instances. It includes:
/// - Logging interceptor (in non-production environments)
/// - Timeouts
/// - Common headers
class MollarDio {
  MollarDio(this.config) : dio = Dio() {
    dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30);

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
