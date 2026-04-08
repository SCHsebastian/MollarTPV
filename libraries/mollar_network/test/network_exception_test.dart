import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_network/mollar_network.dart';

DioException _dioException({
  DioExceptionType type = DioExceptionType.unknown,
  Response<dynamic>? response,
  String? message,
}) => DioException(
      requestOptions: RequestOptions(),
      type: type,
      response: response,
      message: message,
    );

void main() {
  group('NetworkException.fromDioException', () {
    test('connectionTimeout maps to timeout type', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.connectionTimeout),
      );
      expect(ex.type, NetworkExceptionType.timeout);
    });

    test('sendTimeout maps to timeout type', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.sendTimeout),
      );
      expect(ex.type, NetworkExceptionType.timeout);
    });

    test('receiveTimeout maps to timeout type', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.receiveTimeout),
      );
      expect(ex.type, NetworkExceptionType.timeout);
    });

    test('connectionError maps to noConnection type', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.connectionError),
      );
      expect(ex.type, NetworkExceptionType.noConnection);
    });

    test('badResponse maps to serverError type', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.badResponse),
      );
      expect(ex.type, NetworkExceptionType.serverError);
    });

    test('cancel maps to cancelled type', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.cancel),
      );
      expect(ex.type, NetworkExceptionType.cancelled);
    });

    test('unknown type maps to unknown', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.unknown),
      );
      expect(ex.type, NetworkExceptionType.unknown);
    });

    test('preserves message from DioException', () {
      final ex = NetworkException.fromDioException(
        _dioException(
          type: DioExceptionType.connectionError,
          message: 'Connection refused',
        ),
      );
      expect(ex.message, 'Connection refused');
    });

    test('uses fallback message when DioException message is null', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.connectionError),
      );
      expect(ex.message, isNotEmpty);
    });

    test('captures HTTP status code from response', () {
      final response = Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 503,
      );
      final ex = NetworkException.fromDioException(
        _dioException(
          type: DioExceptionType.badResponse,
          response: response,
        ),
      );
      expect(ex.statusCode, 503);
    });

    test('statusCode is null when no response attached', () {
      final ex = NetworkException.fromDioException(
        _dioException(type: DioExceptionType.connectionError),
      );
      expect(ex.statusCode, isNull);
    });
  });

  group('NetworkException.toString', () {
    test('includes type and message', () {
      const ex = NetworkException(
        message: 'timeout reached',
        type: NetworkExceptionType.timeout,
      );
      final str = ex.toString();
      expect(str, contains('timeout'));
      expect(str, contains('timeout reached'));
    });
  });

  group('EnvironmentConfig.fromEnvironment', () {
    test('dev: logging enabled, localhost submission URL', () {
      final config = EnvironmentConfig.fromEnvironment(AppEnvironment.dev);
      expect(config.environment, AppEnvironment.dev);
      expect(config.enableLogging, isTrue);
      expect(config.aeatSubmissionUrl, contains('localhost'));
    });

    test('stage: logging enabled, pre-production submission URL', () {
      final config = EnvironmentConfig.fromEnvironment(AppEnvironment.stage);
      expect(config.environment, AppEnvironment.stage);
      expect(config.enableLogging, isTrue);
      expect(config.aeatSubmissionUrl, contains('prewww2'));
    });

    test('pre: logging enabled', () {
      final config = EnvironmentConfig.fromEnvironment(AppEnvironment.pre);
      expect(config.environment, AppEnvironment.pre);
      expect(config.enableLogging, isTrue);
    });

    test('pro: logging disabled, isProduction is true', () {
      final config = EnvironmentConfig.fromEnvironment(AppEnvironment.pro);
      expect(config.environment, AppEnvironment.pro);
      expect(config.enableLogging, isFalse);
      expect(config.isProduction, isTrue);
    });

    test('all environments have a QR base URL', () {
      for (final env in AppEnvironment.values) {
        final config = EnvironmentConfig.fromEnvironment(env);
        expect(config.aeatQrBaseUrl, isNotEmpty);
      }
    });

    test('non-pro environments are not isProduction', () {
      for (final env in [AppEnvironment.dev, AppEnvironment.stage, AppEnvironment.pre]) {
        expect(EnvironmentConfig.fromEnvironment(env).isProduction, isFalse);
      }
    });
  });
}
