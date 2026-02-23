import 'package:appfut/app/core/exceptions/repository_exception.dart';
import 'package:appfut/app/core/types/either.dart';
import 'package:appfut/app/domain/models/auth/login_request.dart';
import 'package:appfut/app/domain/models/auth/login_response.dart';
import 'package:appfut/app/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  Either<RepositoryException, LoginResponse> result =
      Failure(RepositoryException('Erro'));

  @override
  Future<Either<RepositoryException, LoginResponse>> login(
    LoginRequest request,
  ) async =>
      result;
}
