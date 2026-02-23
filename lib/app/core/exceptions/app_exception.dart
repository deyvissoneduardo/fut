abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  final int? statusCode;

  const NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
    this.statusCode,
  });

  factory NetworkException.fromStatusCode(int statusCode, {String? message}) {
    final defaultMessage = _getMessageForStatusCode(statusCode);
    return NetworkException(
      message: message ?? defaultMessage,
      code: 'HTTP_$statusCode',
      statusCode: statusCode,
    );
  }

  static String _getMessageForStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Requisição inválida';
      case 401:
        return 'Não autorizado';
      case 403:
        return 'Acesso negado';
      case 404:
        return 'Recurso não encontrado';
      case 500:
        return 'Erro interno do servidor';
      case 502:
        return 'Bad Gateway';
      case 503:
        return 'Serviço indisponível';
      default:
        return 'Erro de rede ($statusCode)';
    }
  }

  @override
  String toString() => 'NetworkException: $message (status: $statusCode)';
}

class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code = 'CACHE_ERROR',
    super.originalError,
    super.stackTrace,
  });
}

class ValidationException extends AppException {
  final Map<String, List<String>>? fieldErrors;

  const ValidationException({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    super.originalError,
    super.stackTrace,
    this.fieldErrors,
  });
}

class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code = 'AUTH_ERROR',
    super.originalError,
    super.stackTrace,
  });

  factory AuthException.sessionExpired() => const AuthException(
    message: 'Sua sessão expirou. Faça login novamente.',
    code: 'SESSION_EXPIRED',
  );

  factory AuthException.invalidCredentials() => const AuthException(
    message: 'Usuário ou senha inválidos.',
    code: 'INVALID_CREDENTIALS',
  );
}
