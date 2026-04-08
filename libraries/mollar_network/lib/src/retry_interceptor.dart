import 'dart:async';

import 'package:dio/dio.dart';

/// Retries failed requests for transient errors (5xx, timeouts).
///
/// Implements exponential backoff: 1s, 2s, 4s between retries.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio, this.maxRetries = 3});

  final Dio dio;
  final int maxRetries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (_shouldRetry(err)) {
      final attempt = _getAttempt(err.requestOptions);
      if (attempt < maxRetries) {
        final delay = Duration(seconds: 1 << attempt); // 1s, 2s, 4s
        await Future<void>.delayed(delay);

        final options = err.requestOptions;
        options.extra['_retryAttempt'] = attempt + 1;

        try {
          final response = await dio.fetch<dynamic>(options);
          return handler.resolve(response);
        } on DioException catch (e) {
          return handler.next(e);
        }
      }
    }
    return handler.next(err);
  }

  int _getAttempt(RequestOptions options) =>
      (options.extra['_retryAttempt'] as int?) ?? 0;

  bool _shouldRetry(DioException err) {
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        true,
      DioExceptionType.badResponse =>
        err.response != null && err.response!.statusCode! >= 500,
      _ => false,
    };
  }
}
