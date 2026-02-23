class RepositoryException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  RepositoryException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'RepositoryException: $message';
}
