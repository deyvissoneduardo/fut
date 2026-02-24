import 'package:dio/dio.dart';

import '../../core/exceptions/repository_exception.dart';
import '../../core/network/dio_rest_client.dart';
import '../../core/types/either.dart';
import '../../domain/models/auth/login_request.dart';
import '../../domain/models/auth/login_response.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final DioRestClient _restClient;

  AuthRepositoryImpl({required DioRestClient restClient})
    : _restClient = restClient;

  @override
  Future<Either<RepositoryException, LoginResponse>> login(
    LoginRequest request,
  ) async {
    try {
      final result = await _restClient.client.post(
        '/auth/login',
        data: request.toMap(),
      );
      return Success(LoginResponse.fromMap(result.data));
    } on DioException catch (e) {
      _restClient.logger.error('Falha na requisição de login');
      final msg = _extractMessage(e, 'Erro na requisição');
      return Failure(RepositoryException(msg));
    }
  }

  String _extractMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'] as String;
    }
    if (data is String) return data;
    return e.message ?? fallback;
  }
}
