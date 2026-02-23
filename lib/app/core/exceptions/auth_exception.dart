import 'repository_exception.dart';

class AuthException extends RepositoryException {
  AuthException(super.message, {super.code, super.originalError});
}

class InvalidCredentialsException extends AuthException {
  InvalidCredentialsException() : super('Credenciais inválidas');
}

class UserNotFoundException extends AuthException {
  UserNotFoundException() : super('Usuário não encontrado');
}

class SessionExpiredException extends AuthException {
  SessionExpiredException() : super('Sessão expirada');
}

class NotAuthenticatedException extends AuthException {
  NotAuthenticatedException() : super('Usuário não autenticado');
}
