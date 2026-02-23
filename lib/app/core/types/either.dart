sealed class Either<E extends Exception, S> {
  const Either();

  bool get isSuccess => this is Success<E, S>;
  bool get isFailure => this is Failure<E, S>;

  S? get getOrNull => switch (this) {
    Success(:final value) => value,
    Failure() => null,
  };

  E? get exceptionOrNull => switch (this) {
    Success() => null,
    Failure(:final exception) => exception,
  };

  T fold<T>({
    required T Function(E exception) onFailure,
    required T Function(S value) onSuccess,
  }) {
    return switch (this) {
      Success(:final value) => onSuccess(value),
      Failure(:final exception) => onFailure(exception),
    };
  }

  void when({
    required void Function(S value) onSuccess,
    required void Function(E exception) onFailure,
  }) {
    switch (this) {
      case Success(:final value):
        onSuccess(value);
      case Failure(:final exception):
        onFailure(exception);
    }
  }

  Either<E, T> map<T>(T Function(S value) mapper) {
    return switch (this) {
      Success(:final value) => Success(mapper(value)),
      Failure(:final exception) => Failure(exception),
    };
  }

  Future<Either<E, T>> flatMap<T>(
    Future<Either<E, T>> Function(S value) mapper,
  ) async {
    return switch (this) {
      Success(:final value) => await mapper(value),
      Failure(:final exception) => Failure(exception),
    };
  }
}

final class Success<E extends Exception, S> extends Either<E, S> {
  final S value;
  const Success(this.value);

  @override
  String toString() => 'Success($value)';
}

final class Failure<E extends Exception, S> extends Either<E, S> {
  final E exception;
  const Failure(this.exception);

  @override
  String toString() => 'Failure($exception)';
}
