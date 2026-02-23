import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../core/network/dio_rest_client.dart';
import '../../domain/models/auth/login_response.dart';
import '../../domain/repositories/auth_storage.dart';

/// Mantém o estado de autenticação global e aplica o token no Dio.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._storage, this._restClient);

  final AuthStorage _storage;
  final DioRestClient _restClient;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Carrega token persistido e aplica no Dio se existir.
  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await _storage.getToken();
      if (token != null && token.isNotEmpty) {
        _restClient.setAuthToken(token);
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
      }
    } catch (e, st) {
      developer.log('Erro ao carregar auth', error: e, stackTrace: st);
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Chamado após login bem-sucedido. Persiste e aplica o token.
  Future<void> loginSuccess(LoginResponse response) async {
    await _storage.saveToken(response.token);
    await _storage.saveUserId(response.user.uuid);
    _restClient.setAuthToken(response.token);
    _isAuthenticated = true;
    _errorMessage = null;
    notifyListeners();
  }

  /// Limpa autenticação (logout).
  Future<void> logout() async {
    await _storage.clear();
    _restClient.clearAuthToken();
    _isAuthenticated = false;
    _errorMessage = null;
    notifyListeners();
  }
}
