import 'package:dio/dio.dart';

import '../../../domain/repositories/auth_storage.dart';

/// Injeta o Bearer token em cada requisição via storage.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.storage});

  final AuthStorage storage;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
