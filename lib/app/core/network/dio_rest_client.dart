import 'package:dio/dio.dart';

import '../logger/app_logger.dart';
import 'interceptors/logging_interceptor.dart';

class DioRestClient {
  late final Dio _dio;
  final String baseUrl;
  final AppLogger logger;

  DioRestClient({
    required this.baseUrl,
    required this.logger,
    Duration connectTimeout = const Duration(seconds: 30),
    Duration receiveTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 30),
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  Dio get client => _dio;

  void _setupInterceptors() {
    _dio.interceptors.addAll([LoggingInterceptor(logger: logger)]);
  }

  void addHeader(String key, String value) {
    _dio.options.headers[key] = value;
  }

  void removeHeader(String key) {
    _dio.options.headers.remove(key);
  }

  void setAuthToken(String token) {
    addHeader('Authorization', 'Bearer $token');
  }

  void clearAuthToken() {
    removeHeader('Authorization');
  }
}
