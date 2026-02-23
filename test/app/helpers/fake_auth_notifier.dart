import 'package:flutter/material.dart';

import 'package:appfut/app/domain/models/auth/login_response.dart';
import 'package:appfut/app/modules/auth/auth_notifier.dart';

class FakeAuthNotifier extends ChangeNotifier implements AuthNotifier {
  bool loginSuccessCalled = false;
  LoginResponse? lastResponse;

  @override
  bool get isAuthenticated => false;

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<void> load() async {}

  @override
  Future<void> loginSuccess(LoginResponse response) async {
    loginSuccessCalled = true;
    lastResponse = response;
  }

  @override
  Future<void> logout() async {}
}
