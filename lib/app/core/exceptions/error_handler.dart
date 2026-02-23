import 'package:dio/dio.dart';

import '../logger/app_logger.dart';
import 'app_exception.dart';
import 'failure.dart';

class ErrorHandler {
  final AppLogger? logger;

  ErrorHandler({this.logger});

  Failure handle(Object error, [StackTrace? stackTrace]) {
    logger?.error(
      'Error handled: ${error.runtimeType}',
      error: error,
      stackTrace: stackTrace,
    );

    if (error is AppException) {
      return _handleAppException(error);
    }

    if (error is DioException) {
      return _handleDioException(error);
    }

    return UnknownFailure(
      message: 'Ocorreu um erro inesperado. Tente novamente.',
      error: error,
      stackTrace: stackTrace,
    );
  }

  Failure _handleAppException(AppException exception) {
    if (exception is NetworkException) {
      return ServerFailure(
        message: exception.message,
        code: exception.code,
        statusCode: exception.statusCode,
      );
    }

    if (exception is CacheException) {
      return CacheFailure(message: exception.message, code: exception.code);
    }

    if (exception is ValidationException) {
      return ValidationFailure(
        message: exception.message,
        code: exception.code,
        fieldErrors: exception.fieldErrors,
      );
    }

    if (exception is AuthException) {
      return AuthFailure(message: exception.message, code: exception.code);
    }

    return UnknownFailure(
      message: exception.message,
      error: exception.originalError,
      stackTrace: exception.stackTrace,
    );
  }

  Failure _handleDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ServerFailure(
          message: 'Tempo de conexão esgotado. Verifique sua internet.',
          code: 'TIMEOUT',
        );

      case DioExceptionType.connectionError:
        return const ServerFailure(
          message: 'Sem conexão com a internet.',
          code: 'NO_CONNECTION',
        );

      case DioExceptionType.badResponse:
        final statusCode = exception.response?.statusCode;
        return ServerFailure(
          message: _getMessageForStatusCode(statusCode),
          code: 'HTTP_$statusCode',
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return const ServerFailure(
          message: 'Requisição cancelada.',
          code: 'CANCELLED',
        );

      default:
        return const ServerFailure(
          message: 'Erro de comunicação com o servidor.',
          code: 'UNKNOWN_DIO_ERROR',
        );
    }
  }

  String _getMessageForStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Dados inválidos. Verifique as informações.';
      case 401:
        return 'Sessão expirada. Faça login novamente.';
      case 403:
        return 'Você não tem permissão para esta ação.';
      case 404:
        return 'Informação não encontrada.';
      case 422:
        return 'Dados inválidos. Verifique os campos.';
      case 500:
        return 'Erro no servidor. Tente novamente mais tarde.';
      case 502:
      case 503:
        return 'Serviço temporariamente indisponível.';
      default:
        return 'Erro de comunicação ($statusCode).';
    }
  }
}
