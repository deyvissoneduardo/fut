sealed class Failure {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});
}

class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({required super.message, super.code, this.statusCode});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

class ValidationFailure extends Failure {
  final Map<String, List<String>>? fieldErrors;

  const ValidationFailure({
    required super.message,
    super.code,
    this.fieldErrors,
  });
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

class UnknownFailure extends Failure {
  final Object? error;
  final StackTrace? stackTrace;

  const UnknownFailure({
    required super.message,
    super.code,
    this.error,
    this.stackTrace,
  });
}
