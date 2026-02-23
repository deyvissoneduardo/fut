import 'package:flutter_test/flutter_test.dart';

import 'package:appfut/app/core/exceptions/repository_exception.dart';
import 'package:appfut/app/core/types/either.dart';
import 'package:appfut/app/domain/models/auth/login_response.dart';
import 'package:appfut/app/domain/models/user/user_response.dart';
import 'package:appfut/app/modules/auth/login_state.dart';
import 'package:appfut/app/modules/auth/login_view_model.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_auth_notifier.dart';

void main() {
  group('LoginViewModel', () {
    late FakeAuthRepository fakeAuthRepo;
    late FakeAuthNotifier fakeAuthNotifier;
    late LoginViewModel viewModel;

    setUp(() {
      fakeAuthRepo = FakeAuthRepository();
      fakeAuthNotifier = FakeAuthNotifier();
      viewModel = LoginViewModel(fakeAuthRepo, fakeAuthNotifier);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('estado inicial é initial', () {
      expect(viewModel.state, LoginState.initial);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isLoading, isFalse);
    });

    test('login com campos vazios retorna erro', () async {
      await viewModel.login();

      expect(viewModel.state, LoginState.error);
      expect(viewModel.errorMessage, 'Preencha e-mail e senha');
    });

    test('login com e-mail inválido retorna erro', () async {
      viewModel.emailController.text = 'email-invalido';
      viewModel.passwordController.text = 'senha123';

      await viewModel.login();

      expect(viewModel.state, LoginState.error);
      expect(viewModel.errorMessage, 'E-mail inválido');
    });

    test('login com sucesso chama authNotifier e muda estado', () async {
      final response = LoginResponse(
        token: 'token123',
        user: UserResponse(
          uuid: 'uuid-1',
          fullName: 'Test User',
          email: 'test@test.com',
          profile: 'USER',
        ),
      );
      fakeAuthRepo.result = Success(response);

      viewModel.emailController.text = 'test@test.com';
      viewModel.passwordController.text = 'senha123';

      await viewModel.login();

      expect(viewModel.state, LoginState.success);
      expect(fakeAuthNotifier.loginSuccessCalled, isTrue);
      expect(fakeAuthNotifier.lastResponse, response);
    });

    test('login com falha da API mantém estado error', () async {
      fakeAuthRepo.result = Failure(
        RepositoryException('Credenciais inválidas'),
      );

      viewModel.emailController.text = 'test@test.com';
      viewModel.passwordController.text = 'senhaerrada';

      await viewModel.login();

      expect(viewModel.state, LoginState.error);
      expect(viewModel.errorMessage, 'Credenciais inválidas');
      expect(fakeAuthNotifier.loginSuccessCalled, isFalse);
    });

    test('clearError reseta estado para initial', () async {
      viewModel.emailController.text = 'a';
      await viewModel.login();
      expect(viewModel.state, LoginState.error);

      viewModel.clearError();
      expect(viewModel.state, LoginState.initial);
      expect(viewModel.errorMessage, isNull);
    });
  });
}
