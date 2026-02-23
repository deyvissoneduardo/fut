import '../../core/exceptions/repository_exception.dart';
import '../../core/types/types.dart';
import '../models/auth/login_request.dart';
import '../models/auth/login_response.dart';

abstract interface class AuthRepository {
  Future<Either<RepositoryException, LoginResponse>> login(
    LoginRequest request,
  );
}
