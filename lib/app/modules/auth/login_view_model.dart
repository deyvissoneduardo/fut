import 'package:flutter/material.dart';

import '../../core/types/either.dart';
import '../../domain/models/auth/login_request.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_notifier.dart';
import 'login_state.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._authRepo, this._authNotifier);

  final AuthRepository _authRepo;
  final AuthNotifier _authNotifier;

  LoginState _state = LoginState.initial;
  LoginState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final TextEditingController emailController = TextEditingController(
    text: 'dudu@futebol.com',
  );
  final TextEditingController passwordController = TextEditingController(
    text: 'dudu123',
  );

  bool get isLoading => _state == LoginState.loading;

  static final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _state = LoginState.error;
      _errorMessage = 'Preencha e-mail e senha';
      notifyListeners();
      return;
    }
    if (!_emailRegex.hasMatch(email)) {
      _state = LoginState.error;
      _errorMessage = 'E-mail inválido';
      notifyListeners();
      return;
    }

    _state = LoginState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _authRepo.login(
      LoginRequest(email: email, password: password),
    );

    switch (result) {
      case Success(value: final response):
        await _authNotifier.loginSuccess(response);
        _state = LoginState.success;
        _errorMessage = null;
        notifyListeners();
        break;
      case Failure(exception: final exception):
        _state = LoginState.error;
        _errorMessage = exception.message;
        notifyListeners();
        break;
    }
  }

  void clearError() {
    if (_state == LoginState.error) {
      _state = LoginState.initial;
      _errorMessage = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
