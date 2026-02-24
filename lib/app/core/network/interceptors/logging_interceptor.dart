import 'package:dio/dio.dart';

import '../../logger/app_logger.dart';

class LoggingInterceptor extends Interceptor {
  final AppLogger logger;

  LoggingInterceptor({required this.logger});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.debug('🌐 REQUEST[${options.method}] => PATH: ${options.path}');
    logger.debug('Headers: ${options.headers}');

    if (options.data != null) {
      logger.debug('Body: ${options.data}');
    }

    if (options.queryParameters.isNotEmpty) {
      logger.debug('Query: ${options.queryParameters}');
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final hasAuth =
        response.requestOptions.headers.containsKey('Authorization');
    logger.debug(
      '✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}'
      ' | auth: $hasAuth',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.error(
      '❌ ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}',
      error: err,
      stackTrace: err.stackTrace,
    );

    handler.next(err);
  }
}
